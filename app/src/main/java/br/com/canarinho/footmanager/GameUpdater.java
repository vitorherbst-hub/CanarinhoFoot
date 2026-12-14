package br.com.canarinho.footmanager;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.net.Uri;
import android.util.AtomicFile;
import android.util.Base64;
import android.util.Log;
import android.widget.Toast;
import org.json.JSONObject;
import java.io.*;
import java.net.URL;
import javax.net.ssl.HttpsURLConnection;
import java.nio.charset.StandardCharsets;
import java.security.*;
import java.security.spec.X509EncodedKeySpec;
import java.util.Properties;

final class GameUpdater {
 static final int APK_CODE = BuildConfig.VERSION_CODE, BUNDLED_REVISION = APK_CODE;
 static final int MAX_HTML = 8 * 1024 * 1024, MAX_FEED = 64 * 1024;
 private final Activity activity;
 private final AtomicFile cache;
 private final Properties config = new Properties();
 private PublicKey key;
 private URL endpoint;
 private volatile int activeRevision = BUNDLED_REVISION;

 GameUpdater(Activity a) {
  activity = a;
  cache = new AtomicFile(new File(a.getFilesDir(), "canarinho-content-v1"));
  try (InputStream in = a.getAssets().open("updates.properties")) {
   config.load(in);
   String url = config.getProperty("feed_url", "").trim();
   String pub = config.getProperty("public_key_der_base64", "").trim();
   if (!url.isEmpty() && !pub.isEmpty()) {
    endpoint = https(url);
    key = KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(Base64.decode(pub, Base64.DEFAULT)));
   }
  } catch (Exception e) { key = null; endpoint = null; Log.w("CanarinhoUpdate","Config indisponivel",e); }
 }
 private static URL https(String address) throws Exception {
  URL u = new URL(address);
  if (!"https".equalsIgnoreCase(u.getProtocol()) || u.getHost().isEmpty() || u.getUserInfo()!=null) throw new IOException("HTTPS obrigatorio");
  return u;
 }
 private static byte[] read(InputStream in,int max) throws IOException {
  ByteArrayOutputStream out = new ByteArrayOutputStream();
  byte[] buf = new byte[8192]; int n;
  while ((n=in.read(buf))!=-1) { if(out.size()+n>max) throw new IOException("Arquivo excede limite"); out.write(buf,0,n); }
  return out.toByteArray();
 }
 private static byte[] download(URL u,int max) throws Exception {
  for(int hop=0;hop<6;hop++){
   HttpsURLConnection c=(HttpsURLConnection)u.openConnection();
   c.setInstanceFollowRedirects(false); c.setConnectTimeout(8000); c.setReadTimeout(12000); c.setUseCaches(false);
   try {
    int status=c.getResponseCode();
    if(status==301||status==302||status==303||status==307||status==308){
     String location=c.getHeaderField("Location");
     if(location==null)throw new IOException("Redirecionamento sem destino");
     u=https(new URL(u,location).toString());
     String host=u.getHost().toLowerCase(java.util.Locale.ROOT);
     if(!host.equals("github.com")&&!host.equals("raw.githubusercontent.com")&&!host.endsWith(".githubusercontent.com"))throw new SecurityException("Destino de redirecionamento nao autorizado");
     continue;
    }
    if(status!=200)throw new IOException("HTTP "+status);
    try(InputStream in=c.getInputStream()){return read(in,max);}
   }finally{c.disconnect();}
  }
  throw new IOException("Excesso de redirecionamentos");
 }
 private JSONObject verified(byte[] envelope) throws Exception {
  JSONObject outer=new JSONObject(new String(envelope,StandardCharsets.UTF_8));
  byte[] body=Base64.decode(outer.getString("payload"),Base64.DEFAULT);
  Signature sig=Signature.getInstance("SHA256withRSA"); sig.initVerify(key); sig.update(body);
  if(!sig.verify(Base64.decode(outer.getString("signature"),Base64.DEFAULT))) throw new SecurityException("Assinatura invalida");
  JSONObject m=new JSONObject(new String(body,StandardCharsets.UTF_8));
  if(m.getInt("schema")!=1 || !"br.com.canarinho.footmanager".equals(m.getString("app_id"))) throw new SecurityException("Manifesto incorreto");
  return m;
 }
 private static void validateContent(JSONObject m, byte[] html) throws Exception {
  byte[] digest=MessageDigest.getInstance("SHA-256").digest(html);
  StringBuilder hex=new StringBuilder(); for(byte b:digest) hex.append(String.format(java.util.Locale.ROOT,"%02x",b&255));
  if(!hex.toString().equalsIgnoreCase(m.getString("content_sha256")) || html.length==0) throw new SecurityException("Conteudo invalido");
 }
 byte[] startupHtml() {
  if(key!=null) try(DataInputStream in=new DataInputStream(cache.openRead())){
   int n=in.readInt(); if(n<1||n>MAX_FEED) throw new IOException("Manifesto invalido");
   byte[] envelope=new byte[n]; in.readFully(envelope);
   JSONObject m=verified(envelope);
   int revision=m.getInt("content_revision");
   if(revision>BUNDLED_REVISION && m.getInt("content_min_apk")<=APK_CODE){
    byte[] html=read(in,MAX_HTML); validateContent(m,html); activeRevision=revision; return html;
   }
  }catch(Exception e){Log.d("CanarinhoUpdate","Usando versao integrada",e);}
  try(InputStream in=activity.getAssets().open("index.html")){return read(in,MAX_HTML);}
  catch(IOException e){throw new IllegalStateException("Jogo integrado indisponivel",e);}
 }
 private void stage(byte[] envelope,byte[] html) throws IOException {
  FileOutputStream raw=null;
  try {raw=cache.startWrite(); DataOutputStream out=new DataOutputStream(raw); out.writeInt(envelope.length);out.write(envelope);out.write(html);out.flush();cache.finishWrite(raw);}
  catch(IOException e){if(raw!=null)cache.failWrite(raw);throw e;}
 }
 void check() {
  if(key==null||endpoint==null) return;
  new Thread(()->{
   try {
    byte[] envelope=download(endpoint,MAX_FEED); JSONObject m=verified(envelope);
    int latest=m.getInt("latest_apk"), minimum=m.getInt("min_apk");
    if(minimum<1||latest<minimum)throw new SecurityException("Versoes invalidas");
    if(latest>APK_CODE){
     URL apk=https(m.getString("apk_url"));
     activity.runOnUiThread(()->notifyApk(apk,m.optString("notes",""),minimum>APK_CODE));
     if(minimum>APK_CODE)return;
    }
    int revision=m.optInt("content_revision",0);
    if(revision>activeRevision && m.getInt("content_min_apk")<=APK_CODE){
     byte[] html=download(https(m.getString("content_url")),MAX_HTML);validateContent(m,html);stage(envelope,html);
     activity.runOnUiThread(()->{if(!activity.isFinishing())Toast.makeText(activity,"Atualizacao do jogo pronta. Sera aplicada na proxima abertura.",Toast.LENGTH_LONG).show();});
    }
   }catch(Exception e){Log.i("CanarinhoUpdate","Sem atualizacao valida; jogo local mantido",e);}
  },"CanarinhoUpdate").start();
 }
 private void notifyApk(URL url,String notes,boolean required){
  if(activity.isFinishing()||activity.isDestroyed())return;
  AlertDialog.Builder b=new AlertDialog.Builder(activity)
   .setTitle(required?"Atualizacao necessaria":"Nova versao do Canarinho")
   .setMessage("Exporte sua carreira antes de instalar. O Android pedira a confirmacao da instalacao.\n\n"+notes)
   .setPositiveButton("Baixar",(d,w)->{
    try{activity.startActivity(new Intent(Intent.ACTION_VIEW,Uri.parse(url.toString())));if(required)activity.finish();}
    catch(Exception e){Toast.makeText(activity,"Nao foi possivel abrir o download.",Toast.LENGTH_LONG).show();if(required)notifyApk(url,notes,true);}
   });
  if(required)b.setCancelable(false).setNegativeButton("Sair",(d,w)->activity.finish());
  else b.setNegativeButton("Depois",null);
  b.show();
 }
}
