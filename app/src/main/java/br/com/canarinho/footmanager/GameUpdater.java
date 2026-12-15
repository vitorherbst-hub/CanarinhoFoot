package br.com.canarinho.footmanager;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.content.ClipData;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.os.Build;
import android.provider.Settings;
import android.app.ProgressDialog;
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
 private boolean checking;
 private boolean downloading;
 private AlertDialog updateDialog;
 private boolean installPending;
 private int requiredVersion;
 private void defer(Runnable action){((MainActivity)activity).deferUpdateUntilSafe(action);}
 private void block(){((MainActivity)activity).setUpdateGate(false);}
 private void allow(){((MainActivity)activity).setUpdateGate(true);}
 private void exitGame(){activity.finishAndRemoveTask();}
 private void retryOrExit(String message, Runnable retry){
  if(!alive())return;
  block();
  updateDialog=new AlertDialog.Builder(activity).setTitle("Atualização obrigatória")
   .setMessage(message).setCancelable(false)
   .setPositiveButton("Tentar novamente",(d,w)->{d.dismiss();new android.os.Handler(android.os.Looper.getMainLooper()).post(retry);})
   .setNegativeButton("Sair do jogo",(d,w)->exitGame()).create();
  updateDialog.setOnDismissListener(d->{if(updateDialog==d)updateDialog=null;});
  updateDialog.show();
 }
 static final int INSTALL_PERMISSION_REQUEST=42, INSTALL_REQUEST=43;
 static final int MAX_APK=32*1024*1024;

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
   c.setRequestProperty("Cache-Control","no-cache"); c.setRequestProperty("User-Agent","CanarinhoFoot/"+APK_CODE);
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
 void check(){check(false);}
 private void status(String message){activity.runOnUiThread(()->{if(alive())Toast.makeText(activity,message,Toast.LENGTH_LONG).show();});}
 void check(boolean manual){
  if(!alive())return;
  if(((MainActivity)activity).hasPendingBoundary()){((MainActivity)activity).pumpUpdateBoundary();return;}
  if(key==null||endpoint==null){if(BuildConfig.DEBUG){allow();return;} if(updateDialog==null)defer(()->retryOrExit("Canal de atualizações indisponível. Não é possível validar a versão.",()->check(true)));return;}
  if(checking||downloading||installPending||(updateDialog!=null&&updateDialog.isShowing())){if(manual)status("Já existe uma atualização em andamento.");return;}
  checking=true;
  if(manual)status("Verificando atualizações…");
  new Thread(()->{
   try {
    URL fresh=https(endpoint.toString()+(endpoint.getQuery()==null?"?":"&")+"t="+System.currentTimeMillis());
    byte[] envelope=download(fresh,MAX_FEED);JSONObject m=verified(envelope);
    int latest=m.getInt("latest_apk"),minimum=m.getInt("min_apk");
    if(minimum<1||latest<minimum)throw new SecurityException("Versões inválidas");
    if(latest>APK_CODE){
     URL apk=https(m.getString("apk_url"));String hash=m.optString("apk_sha256","");
     activity.runOnUiThread(()->{requiredVersion=Math.max(requiredVersion,latest);defer(()->{block();notifyApk(apk,m.optString("notes",""),true,latest,hash);});});
     return;
    }
    if(requiredVersion>APK_CODE)throw new SecurityException("Manifesto anterior à atualização obrigatória");
    int revision=m.optInt("content_revision",0);
    if(revision>activeRevision&&m.getInt("content_min_apk")<=APK_CODE){
     byte[] html=download(https(m.getString("content_url")),MAX_HTML);validateContent(m,html);stage(envelope,html);
     status("Atualização pronta. Será aplicada na próxima abertura.");
    }else if(manual)status("Você já está na versão mais recente.");
    activity.runOnUiThread(()->{if(alive())allow();});
   }catch(Exception e){
    Log.i("CanarinhoUpdate","Falha ao consultar atualização",e);
    activity.runOnUiThread(()->{if(alive())defer(()->retryOrExit("Não foi possível validar a versão. Verifique a conexão para continuar.",()->check(true)));});
   }finally{activity.runOnUiThread(()->checking=false);}
  },"CanarinhoUpdate").start();
 }
 private boolean alive(){return !activity.isFinishing()&&!activity.isDestroyed();}
 private void notifyApk(URL url,String notes,boolean required,int latest,String hash){
  if(!alive()||downloading||installPending)return;
  AlertDialog.Builder b=new AlertDialog.Builder(activity)
   .setTitle("Atualização obrigatória")
   .setMessage("Uma nova versão está disponível. Atualize para continuar jogando. Suas carreiras serão mantidas. O Android pedirá a confirmação da instalação.\n\n"+notes)
   .setPositiveButton("Atualizar agora",(d,w)->downloadApk(url,latest,hash));
  b.setCancelable(false).setNegativeButton("Sair do jogo",(d,w)->exitGame());
  updateDialog=b.create();
  updateDialog.setOnDismissListener(d->{if(updateDialog==d)updateDialog=null;});
  updateDialog.show();
 }
 private void downloadApk(URL url,int latest,String hash){
  if(!alive()||downloading)return;
  if(!hash.matches("[0-9a-fA-F]{64}")){
   retryOrExit("Atualização sem verificação de integridade. Tente novamente mais tarde.",()->check(true));
   return;
  }
  downloading=true;
  ProgressDialog progress=new ProgressDialog(activity);
  progress.setTitle("Atualizando Canarinho");
  progress.setMessage("Baixando e verificando a nova versão…");
  progress.setIndeterminate(true);progress.setCancelable(false);progress.show();
  new Thread(()->{
   File target=new File(activity.getCacheDir(),"canarinho-update.apk");
   File temp=new File(activity.getCacheDir(),"canarinho-update.part");
   try{
    if(!"github.com".equalsIgnoreCase(url.getHost())||!url.getPath().startsWith("/vitorherbst-hub/CanarinhoFoot/releases/download/"))throw new SecurityException("Origem inválida");
    byte[] bytes=download(url,MAX_APK);
    byte[] digest=MessageDigest.getInstance("SHA-256").digest(bytes);
    StringBuilder hex=new StringBuilder();for(byte b:digest)hex.append(String.format(java.util.Locale.ROOT,"%02x",b&255));
    if(!hex.toString().equalsIgnoreCase(hash))throw new SecurityException("Hash inválido");
    try(FileOutputStream out=new FileOutputStream(temp)){out.write(bytes);out.getFD().sync();}
    if(target.exists()&&!target.delete())throw new IOException("Arquivo ocupado");
    if(!temp.renameTo(target))throw new IOException("Falha ao preparar arquivo");
    verifyApk(target,latest);
    activity.runOnUiThread(()->{
     downloading=false;
     if(!alive())return;
     progress.dismiss();
     installPending=true;
     requestInstall();
    });
   }catch(Exception e){
    temp.delete();target.delete();
    Log.w("CanarinhoUpdate","Falha no download ou verificação do APK",e);
    activity.runOnUiThread(()->{
     downloading=false;if(!alive())return;progress.dismiss();
     retryOrExit("Não foi possível atualizar. Sua carreira continua intacta. Verifique a conexão.",()->downloadApk(url,latest,hash));
    });
   }
  },"CanarinhoApkDownload").start();
 }
 private static android.content.pm.Signature[] signers(PackageInfo p){
  return Build.VERSION.SDK_INT>=28?(p.signingInfo==null?null:p.signingInfo.getApkContentsSigners()):p.signatures;
 }
 private void verifyApk(File apk,int latest)throws Exception{
  PackageManager pm=activity.getPackageManager();
  int flags=Build.VERSION.SDK_INT>=28?PackageManager.GET_SIGNING_CERTIFICATES:PackageManager.GET_SIGNATURES;
  PackageInfo candidate=pm.getPackageArchiveInfo(apk.getAbsolutePath(),flags);
  PackageInfo installed=pm.getPackageInfo(activity.getPackageName(),flags);
  if(candidate==null||!activity.getPackageName().equals(candidate.packageName))throw new SecurityException("Pacote incorreto");
  long version=Build.VERSION.SDK_INT>=28?candidate.getLongVersionCode():candidate.versionCode;
  if(version!=latest||version<=APK_CODE)throw new SecurityException("Versão incorreta");
  android.content.pm.Signature[] c=signers(candidate),a=signers(installed);
  if(c==null||a==null||c.length==0||!new java.util.HashSet<>(java.util.Arrays.asList(c)).equals(new java.util.HashSet<>(java.util.Arrays.asList(a))))throw new SecurityException("Certificado incompatível");
 }
 private void requestInstall(){
  if(!alive()||!installPending)return;
  try{
   if(Build.VERSION.SDK_INT>=26&&!activity.getPackageManager().canRequestPackageInstalls()){
    new AlertDialog.Builder(activity).setTitle("Permitir atualização").setCancelable(false)
     .setMessage("Na próxima tela, permita que o Canarinho instale atualizações. Você pode desativar essa autorização depois.")
     .setPositiveButton("Permitir",(d,w)->{
      try{activity.startActivityForResult(new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,Uri.parse("package:"+activity.getPackageName())),INSTALL_PERMISSION_REQUEST);}
      catch(Exception e){installPending=false;retryOrExit("Não foi possível abrir a autorização.",()->{installPending=true;requestInstall();});}
     }).setNegativeButton("Sair do jogo",(d,w)->{installPending=false;exitGame();}).show();
    return;
   }
   File apk=new File(activity.getCacheDir(),"canarinho-update.apk");
   if(!apk.isFile())throw new IOException("Arquivo indisponível");
   Uri uri=Uri.parse("content://"+activity.getPackageName()+".update/canarinho-update.apk");
   Intent intent=new Intent(Intent.ACTION_INSTALL_PACKAGE,uri);
   intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
   intent.setClipData(ClipData.newRawUri("Canarinho",uri));
   intent.putExtra(Intent.EXTRA_RETURN_RESULT,true);
   activity.startActivityForResult(intent,INSTALL_REQUEST);
  }catch(Exception e){installPending=false;Log.w("CanarinhoUpdate","Instalador indisponível",e);retryOrExit("Não foi possível abrir o instalador do Android.",()->{installPending=true;requestInstall();});}
 }
 void onActivityResult(int request,int result){
  if(request==INSTALL_PERMISSION_REQUEST){
   if(installPending&&Build.VERSION.SDK_INT>=26&&activity.getPackageManager().canRequestPackageInstalls())requestInstall();
   else {installPending=false;exitGame();}
  }else if(request==INSTALL_REQUEST){
   installPending=false;
   exitGame();
  }
 }
}
