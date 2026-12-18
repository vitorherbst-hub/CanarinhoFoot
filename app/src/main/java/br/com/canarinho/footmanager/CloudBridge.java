package br.com.canarinho.footmanager;

import android.app.Activity;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;
import org.json.JSONObject;
import org.json.JSONArray;
import java.io.*;
import java.net.URL;
import javax.net.ssl.HttpsURLConnection;
import java.nio.charset.StandardCharsets;
import java.util.Properties;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public final class CloudBridge {
 private final Activity activity;
 private final WebView web;
 private final ExecutorService worker=Executors.newSingleThreadExecutor();
 private String base="",key="",access="",refresh="",email="",userId="";
 private long expires=0;
 private boolean sessionLoaded=false;
 private static final String SESSION_ALIAS="canarinho.cloud.session.v1";
 private static final int MAX=4*1024*1024;
 CloudBridge(Activity activity,WebView web){
  this.activity=activity;this.web=web;
  try(InputStream in=activity.getAssets().open("cloud.properties")){
   Properties p=new Properties();p.load(in);
   String b=p.getProperty("project_url","").trim(), k=p.getProperty("publishable_key","").trim();
   if(b.matches("https://[a-z0-9]+\\.supabase\\.co")&&k.matches("sb_publishable_[A-Za-z0-9_-]+")){base=b;key=k;}
  }catch(Exception ignored){}
 }
 @JavascriptInterface public boolean configured(){return !base.isEmpty();}
 @JavascriptInterface public void request(String id,String operation,String payload){
  if(id==null||!id.matches("[0-9]{1,12}")||operation==null||payload==null||payload.length()>MAX)return;
  worker.execute(()->{
   JSONObject result;
   try{
    result=execute(operation,new JSONObject(payload));
   }catch(ApiException e){
    result=error("otp_expired".equals(e.code)?"Código inválido ou expirado. Solicite outro.":"weak_password".equals(e.code)?"Escolha uma senha mais forte.":"email_not_confirmed".equals(e.code)?"Confirme seu e-mail antes de entrar.":e.status==429?"Muitas tentativas. Tente novamente mais tarde.":"invalid_credentials".equals(e.code)||e.status==401||e.status==403?"Sessão ou credenciais inválidas. Entre novamente.":"Não foi possível concluir a operação online.");
    try{result.put("code",e.code);}catch(Exception ignored){}
    if(access.isEmpty()&&!operation.equals("signup")&&!operation.equals("login"))try{result.put("signedIn",false);}catch(Exception ignored){}
   }catch(Exception e){result=error("Sem conexão ou operação indisponível. Sua carreira local foi mantida.");}
   final String js="window.CanarinhoCloudResult&&window.CanarinhoCloudResult("+JSONObject.quote(id)+","+JSONObject.quote(result.toString())+")";
   activity.runOnUiThread(()->{if(!activity.isDestroyed()&&("https://canarinho.invalid/index.html".equals(web.getUrl())||"file:///android_asset/index.html".equals(web.getUrl())))web.evaluateJavascript(js,null);});
  });
 }
 private JSONObject error(String message){JSONObject r=new JSONObject();try{r.put("ok",false).put("message",message);}catch(Exception ignored){}return r;}
 private JSONObject ok()throws Exception{return new JSONObject().put("ok",true);}
 private JSONObject state()throws Exception{return ok().put("email",email).put("userId",userId).put("signedIn",!access.isEmpty()&&!userId.isEmpty());}
 private static boolean validId(String id){return id!=null&&id.matches("[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}");}
 private File careerDir(){return new File(activity.getNoBackupFilesDir(),"careers-v52");}
 private android.util.AtomicFile careerFile(String id){if(!validId(id))throw new IllegalArgumentException("id");return new android.util.AtomicFile(new File(careerDir(),id+".json"));}
 @JavascriptInterface public synchronized boolean archiveCareer(String id,String raw){
  FileOutputStream out=null;android.util.AtomicFile file=null;
  try{
   if(!validId(id)||raw==null||raw.length()>MAX)return false;
   byte[] bytes=raw.getBytes(StandardCharsets.UTF_8);if(bytes.length>MAX-1024)return false;
   JSONObject career=new JSONObject(raw);if(!id.equals(career.getString("_career52")))return false;
   File dir=careerDir();if(!dir.isDirectory()&&!dir.mkdirs())return false;
   file=careerFile(id);
   if(!file.getBaseFile().exists()&&new JSONArray(archiveIds()).length()>=50)return false;
   out=file.startWrite();out.write(bytes);file.finishWrite(out);return true;
  }catch(Exception e){if(file!=null&&out!=null)file.failWrite(out);return false;}
 }
 @JavascriptInterface public synchronized String archiveIds(){
  JSONArray result=new JSONArray();java.util.TreeSet<String> ids=new java.util.TreeSet<>();
  String[] names=careerDir().list();if(names!=null)for(String name:names){String id=name.replaceFirst("\\.json(?:\\.bak)?$","");if(validId(id))ids.add(id);}
  for(String id:ids)result.put(id);return result.toString();
 }
 @JavascriptInterface public synchronized String readCareer(String id){
  try{if(!validId(id))return "";byte[] raw=careerFile(id).readFully();if(raw.length>MAX)return "";String text=new String(raw,StandardCharsets.UTF_8);return id.equals(new JSONObject(text).optString("_career52"))?text:"";}catch(Exception e){return "";}
 }

 // Immutable original career snapshot, separate from active archives and sync.
 private File legacyDir112(){return new File(activity.getNoBackupFilesDir(),"careers-v112-original");}
 @JavascriptInterface public synchronized boolean archiveLegacy112(String id,String raw){
  FileOutputStream out=null;android.util.AtomicFile file=null;
  try{
   if(!validId(id)||raw==null||raw.length()>MAX)return false;
   byte[] bytes=raw.getBytes(StandardCharsets.UTF_8);if(bytes.length>MAX-1024||!id.equals(new JSONObject(raw).optString("_career52")))return false;
   File dir=legacyDir112();if(!dir.isDirectory()&&!dir.mkdirs())return false;
   File base=new File(dir,id+".json");if(base.exists()||new File(dir,id+".json.bak").exists())return false;
   file=new android.util.AtomicFile(base);out=file.startWrite();out.write(bytes);file.finishWrite(out);return true;
  }catch(Exception e){if(file!=null&&out!=null)file.failWrite(out);return false;}
 }
 @JavascriptInterface public synchronized String readLegacy112(String id){
  try{if(!validId(id))return "";byte[] raw=new android.util.AtomicFile(new File(legacyDir112(),id+".json")).readFully();if(raw.length>MAX)return "";String text=new String(raw,StandardCharsets.UTF_8);return id.equals(new JSONObject(text).optString("_career52"))?text:"";}catch(Exception e){return "";}
 }
 private android.util.AtomicFile sessionFile(){return new android.util.AtomicFile(new File(activity.getNoBackupFilesDir(),"cloud-session-v1"));}
 private javax.crypto.SecretKey sessionKey(boolean create)throws Exception{
  java.security.KeyStore ks=java.security.KeyStore.getInstance("AndroidKeyStore");ks.load(null);
  java.security.Key existing=ks.getKey(SESSION_ALIAS,null);
  if(existing instanceof javax.crypto.SecretKey)return (javax.crypto.SecretKey)existing;
  if(!create)throw new IOException("key unavailable");
  javax.crypto.KeyGenerator gen=javax.crypto.KeyGenerator.getInstance("AES","AndroidKeyStore");
  gen.init(new android.security.keystore.KeyGenParameterSpec.Builder(SESSION_ALIAS,android.security.keystore.KeyProperties.PURPOSE_ENCRYPT|android.security.keystore.KeyProperties.PURPOSE_DECRYPT).setBlockModes("GCM").setEncryptionPaddings("NoPadding").setKeySize(256).build());
  return gen.generateKey();
 }
 private void loadSession(){
  if(sessionLoaded)return;sessionLoaded=true;
  if(!sessionFile().getBaseFile().exists())return;
  try{
   byte[] raw=sessionFile().readFully();if(raw.length<29||raw.length>65536)throw new IOException("session size");
   javax.crypto.Cipher cipher=javax.crypto.Cipher.getInstance("AES/GCM/NoPadding");
   cipher.init(javax.crypto.Cipher.DECRYPT_MODE,sessionKey(false),new javax.crypto.spec.GCMParameterSpec(128,raw,0,12));
   JSONObject saved=new JSONObject(new String(cipher.doFinal(raw,12,raw.length-12),StandardCharsets.UTF_8));
   if(!base.equals(saved.getString("project")))throw new IOException("project mismatch");
   access=saved.getString("access");refresh=saved.getString("refresh");email=saved.getString("email");expires=saved.getLong("expires");
   userId=saved.optString("userId","");
   if(!validId(userId)){String[] parts=access.split("\\.");if(parts.length!=3)throw new IOException("session");userId=new JSONObject(new String(android.util.Base64.decode(parts[1],android.util.Base64.URL_SAFE|android.util.Base64.NO_WRAP|android.util.Base64.NO_PADDING),StandardCharsets.UTF_8)).getString("sub");}
   if(!validId(userId))throw new IOException("session user");
   if(access.isEmpty()||refresh.isEmpty())throw new IOException("invalid session");
  }catch(Exception e){clear();}
 }
 private void persistSession(){
  FileOutputStream out=null;android.util.AtomicFile file=sessionFile();
  try{
   byte[] data=new JSONObject().put("project",base).put("access",access).put("refresh",refresh).put("email",email).put("userId",userId).put("expires",expires).toString().getBytes(StandardCharsets.UTF_8);
   javax.crypto.Cipher cipher=javax.crypto.Cipher.getInstance("AES/GCM/NoPadding");cipher.init(javax.crypto.Cipher.ENCRYPT_MODE,sessionKey(true));
   byte[] iv=cipher.getIV();if(iv.length!=12)throw new IOException("iv");byte[] encrypted=cipher.doFinal(data);
   out=file.startWrite();out.write(iv);out.write(encrypted);file.finishWrite(out);
  }catch(Exception e){if(out!=null)file.failWrite(out);android.util.Log.w("CanarinhoCloud","Sessão não persistida; arquivo anterior preservado");}
 }
 private void clear(){access="";refresh="";email="";userId="";expires=0;sessionFile().delete();}
 private void acceptSession(JSONObject o)throws Exception{
  String token=o.getString("access_token"), next=o.getString("refresh_token");
  if(token.isEmpty()||next.isEmpty())throw new IOException("session");
  JSONObject user=o.getJSONObject("user");String id=user.getString("id"),nextEmail=user.getString("email");if(!validId(id))throw new IOException("user");userId=id;email=nextEmail;access=token;refresh=next;
  expires=System.currentTimeMillis()+Math.max(0,o.optLong("expires_in",3600)-60)*1000;
  persistSession();
 }
 private void ensureSession()throws Exception{
  if(access.isEmpty())throw new ApiException(401);
  if(System.currentTimeMillis()>=expires){
   try{acceptSession(new JSONObject(http("POST","/auth/v1/token?grant_type=refresh_token",new JSONObject().put("refresh_token",refresh),false)));}
   catch(ApiException e){if(e.status==400||e.status==401||e.status==403)clear();throw e;}
  }
 }
 private JSONObject execute(String op,JSONObject p)throws Exception{
  if(!configured())return error("Servidor de contas ainda não configurado. Continue offline.");
  loadSession();
  if("status".equals(op)){
   if(!access.isEmpty()&&System.currentTimeMillis()>=expires){
    try{ensureSession();}catch(Exception e){if(!access.isEmpty())return state().put("offline",true).put("message","Conta lembrada neste aparelho. Conecte-se para acessar a nuvem.");}
   }
   return state();
  }
  if("logout".equals(op)){try{if(!access.isEmpty())http("POST","/auth/v1/logout?scope=local",new JSONObject(),true);}catch(Exception ignored){}finally{clear();}return state();}
  if("resend_signup".equals(op)||"recover_start".equals(op)||"verify_signup".equals(op)||"recover_finish".equals(op)){
   if(!access.isEmpty())return error("Saia da conta antes de recuperar outro cadastro.");
   String address=p.optString("email","").trim();
   if(address.length()>254||!address.contains("@"))return error("Informe um e-mail válido.");
   JSONObject body=new JSONObject().put("email",address);
   if("resend_signup".equals(op)){
    http("POST","/auth/v1/resend",body.put("type","signup"),false);
    return ok().put("message","Confira seu e-mail e o spam. Aguarde antes de solicitar novamente.");
   }
   if("recover_start".equals(op)){
    http("POST","/auth/v1/recover",body,false);
    return ok().put("message","Se o e-mail estiver cadastrado, você receberá instruções de recuperação.");
   }
   String token=p.optString("token","").trim();
   if(!token.matches("[0-9]{6,10}"))return error("Digite o código numérico recebido no e-mail.");
   boolean recovery="recover_finish".equals(op);
   String password=p.optString("password","");
   if(recovery&&(password.length()<8||password.length()>128))return error("A nova senha deve ter entre 8 e 128 caracteres.");
   JSONObject result=new JSONObject(http("POST","/auth/v1/verify",body.put("token",token).put("type",recovery?"recovery":"signup"),false));
   if(!recovery){acceptSession(result);return state();}
   try{
    access=result.getString("access_token");
    http("PUT","/auth/v1/user",new JSONObject().put("password",password),true);
   }finally{clear();}
   return state().put("message","Senha alterada. Entre com sua nova senha.");
  }
  if("login".equals(op)||"signup".equals(op)){
   String address=p.getString("email").trim(), password=p.getString("password");
   if(address.length()>254||!address.contains("@")||password.length()<8||password.length()>128)return error("Informe e-mail e senha de 8 a 128 caracteres.");
   if(!access.isEmpty())return error("Saia da conta atual antes de entrar em outra.");
   JSONObject body=new JSONObject().put("email",address).put("password",password);
   JSONObject o=new JSONObject(http("POST","login".equals(op)?"/auth/v1/token?grant_type=password":"/auth/v1/signup",body,false));
   if(o.has("access_token")&&!o.isNull("access_token")){acceptSession(o);return state();}
   return ok().put("signedIn",false).put("message","Confira seu e-mail para confirmar o cadastro e depois entre.");
  }
  ensureSession();
  if("multiplayer".equals(op)){
   if(!userId.equals(p.optString("owner","")))return error("Conta alterada. Entre novamente.");
   String action=p.getString("action");
   if(!java.util.Arrays.asList("profile","list","ranking","create","join","view","leave","start","tactic","advance","beta_list","beta_create","beta_join","beta_view","beta_leave","beta_start","beta_tactic","beta_train","beta_pause","beta_resume","beta_stadium","beta_ticket","beta_offer","beta_offer_reply","beta_notifications","beta_notification_read","beta_notifications_read","beta_finance_history","beta_transfer_history","beta_report_bug","beta_admin_log","beta_daily_summary","beta_sponsor_view","beta_sponsor_sign","beta_heartbeat","beta_admin_activity","beta_calendar87","beta_buy_legend90","beta_retire90","beta_medical_upgrade92","beta_cancel_train87","beta_collective97").contains(action))return error("Operação inválida.");
   JSONObject data=p.getJSONObject("data");
   JSONObject body=new JSONObject().put("p_action",action).put("p_data",data);
   return new JSONObject(http("POST","/rest/v1/rpc/canarinho_multiplayer",body,true));
  }
  if(op.startsWith("slot_")){
   if(!userId.equals(p.optString("owner","")))return error("Conta alterada. Consulte novamente.");
   if("slot_list".equals(op)){
    JSONArray rows=new JSONArray(http("GET","/rest/v1/canarinho_careers?select=career_id,checkpoint,revision,updated_at,club,season,round,cursor,career_name,career_status&order=updated_at.desc&limit=100",null,true));
    return ok().put("slots",rows);
   }
   String id=p.getString("id");if(!validId(id))return error("Carreira inválida.");
   if("slot_get".equals(op)){
    JSONArray rows=new JSONArray(http("GET","/rest/v1/canarinho_careers?career_id=eq."+id+"&select=career_id,checkpoint,revision,updated_at,career&limit=1",null,true));
    return ok().put("save",rows.length()==0?JSONObject.NULL:rows.getJSONObject(0));
   }
   if("slot_put".equals(op)){
    JSONObject career=p.getJSONObject("career");String checkpoint=career.getString("_checkpoint52");int revision=p.getInt("revision");
    if(!id.equals(career.optString("_career52"))||!userId.equals(career.optString("_owner52"))||!validId(checkpoint)||revision<0)return error("Carreira inválida.");
    JSONObject body=new JSONObject().put("p_id",id).put("p_checkpoint",checkpoint).put("p_career",career).put("p_expected",revision);
    JSONArray rows=new JSONArray(http("POST","/rest/v1/rpc/canarinho_save_career",body,true));
    if(rows.length()!=1)return error("Há outra versão desta carreira na nuvem. As duas cópias foram mantidas.").put("conflict",true);
    return ok().put("revision",rows.getJSONObject(0).getInt("revision")).put("checkpoint",rows.getJSONObject(0).getString("checkpoint")).put("updated_at",rows.getJSONObject(0).getString("updated_at"));
   }
  }
  if("get".equals(op)){
   JSONArray rows=new JSONArray(http("GET","/rest/v1/canarinho_saves?select=revision,updated_at,career&limit=1",null,true));
   return ok().put("save",rows.length()==0?JSONObject.NULL:rows.getJSONObject(0));
  }
  if("put".equals(op)){
   JSONObject career=p.getJSONObject("career");
   int revision=p.getInt("revision");
   if(revision<0||career.toString().getBytes(StandardCharsets.UTF_8).length>MAX-1024)return error("Carreira inválida ou muito grande.");
   JSONObject body=new JSONObject().put("p_career",career).put("p_expected",revision);
   JSONArray rows=new JSONArray(http("POST","/rest/v1/rpc/canarinho_save",body,true));
   if(rows.length()!=1)return error("A carreira na nuvem mudou. Consulte novamente antes de salvar.");
   return ok().put("revision",rows.getJSONObject(0).getInt("revision")).put("updated_at",rows.getJSONObject(0).getString("updated_at"));
  }
  return error("Operação não reconhecida.");
 }
 private static final class ApiException extends IOException{final int status;final String code;ApiException(int status){this(status,"");}ApiException(int status,String code){this.status=status;this.code=code;}}
 private String http(String method,String path,JSONObject body,boolean authenticated)throws Exception{
  HttpsURLConnection c=(HttpsURLConnection)new URL(base+path).openConnection();
  c.setInstanceFollowRedirects(false);c.setConnectTimeout(10000);c.setReadTimeout(15000);c.setUseCaches(false);
  c.setRequestMethod(method);c.setRequestProperty("apikey",key);c.setRequestProperty("Accept","application/json");
  if(authenticated)c.setRequestProperty("Authorization","Bearer "+access);
  try{
   if(body!=null){byte[] bytes=body.toString().getBytes(StandardCharsets.UTF_8);if(bytes.length>MAX)throw new IOException("size");c.setDoOutput(true);c.setRequestProperty("Content-Type","application/json");c.setFixedLengthStreamingMode(bytes.length);try(OutputStream out=c.getOutputStream()){out.write(bytes);}}
   int status=c.getResponseCode();
   if(status<200||status>=300){
    String code="";
    try(InputStream err=c.getErrorStream()){
     if(err!=null){ByteArrayOutputStream buf=new ByteArrayOutputStream();byte[] chunk=new byte[1024];int n;while((n=err.read(chunk))!=-1){if(buf.size()+n>8192)break;buf.write(chunk,0,n);}JSONObject bodyError=new JSONObject(new String(buf.toByteArray(),StandardCharsets.UTF_8));code=bodyError.optString("error_code",bodyError.optString("code",""));}
    }catch(Exception ignored){}
    throw new ApiException(status,code);
   }
   try(InputStream in=c.getInputStream();ByteArrayOutputStream out=new ByteArrayOutputStream()){
    byte[] b=new byte[8192];int n;while((n=in.read(b))!=-1){if(out.size()+n>MAX)throw new IOException("size");out.write(b,0,n);}
    return new String(out.toByteArray(),StandardCharsets.UTF_8);
   }
  }finally{c.disconnect();}
 }
}
