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
 private String base="",key="",access="",refresh="",email="";
 private long expires=0;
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
    result=error(e.status==429?"Muitas tentativas. Tente novamente mais tarde.":e.status==401||e.status==403?"Sessão ou credenciais inválidas. Entre novamente.":"Não foi possível concluir a operação online.");
   }catch(Exception e){result=error("Sem conexão ou operação indisponível. Sua carreira local foi mantida.");}
   final String js="window.CanarinhoCloudResult&&window.CanarinhoCloudResult("+JSONObject.quote(id)+","+JSONObject.quote(result.toString())+")";
   activity.runOnUiThread(()->{if(!activity.isDestroyed()&&("https://canarinho.invalid/index.html".equals(web.getUrl())||"file:///android_asset/index.html".equals(web.getUrl())))web.evaluateJavascript(js,null);});
  });
 }
 private JSONObject error(String message){JSONObject r=new JSONObject();try{r.put("ok",false).put("message",message);}catch(Exception ignored){}return r;}
 private JSONObject ok()throws Exception{return new JSONObject().put("ok",true);}
 private JSONObject state()throws Exception{return ok().put("email",email).put("signedIn",!access.isEmpty());}
 private void clear(){access="";refresh="";email="";expires=0;}
 private void acceptSession(JSONObject o)throws Exception{
  String token=o.getString("access_token"), next=o.getString("refresh_token");
  if(token.isEmpty()||next.isEmpty())throw new IOException("session");
  email=o.getJSONObject("user").getString("email");access=token;refresh=next;
  expires=System.currentTimeMillis()+Math.max(0,o.optLong("expires_in",3600)-60)*1000;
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
  if("status".equals(op))return state();
  if("logout".equals(op)){try{if(!access.isEmpty())http("POST","/auth/v1/logout?scope=local",new JSONObject(),true);}catch(Exception ignored){}finally{clear();}return state();}
  if("login".equals(op)||"signup".equals(op)){
   String address=p.getString("email").trim(), password=p.getString("password");
   if(address.length()>254||!address.contains("@")||password.length()<8||password.length()>128)return error("Informe e-mail e senha de 8 a 128 caracteres.");
   clear();
   JSONObject body=new JSONObject().put("email",address).put("password",password);
   JSONObject o=new JSONObject(http("POST","login".equals(op)?"/auth/v1/token?grant_type=password":"/auth/v1/signup",body,false));
   if(o.has("access_token")&&!o.isNull("access_token")){acceptSession(o);return state();}
   return ok().put("signedIn",false).put("message","Confira seu e-mail para confirmar o cadastro e depois entre.");
  }
  ensureSession();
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
 private static final class ApiException extends IOException{final int status;ApiException(int status){this.status=status;}}
 private String http(String method,String path,JSONObject body,boolean authenticated)throws Exception{
  HttpsURLConnection c=(HttpsURLConnection)new URL(base+path).openConnection();
  c.setInstanceFollowRedirects(false);c.setConnectTimeout(10000);c.setReadTimeout(15000);c.setUseCaches(false);
  c.setRequestMethod(method);c.setRequestProperty("apikey",key);c.setRequestProperty("Accept","application/json");
  if(authenticated)c.setRequestProperty("Authorization","Bearer "+access);
  try{
   if(body!=null){byte[] bytes=body.toString().getBytes(StandardCharsets.UTF_8);if(bytes.length>MAX)throw new IOException("size");c.setDoOutput(true);c.setRequestProperty("Content-Type","application/json");c.setFixedLengthStreamingMode(bytes.length);try(OutputStream out=c.getOutputStream()){out.write(bytes);}}
   int status=c.getResponseCode();
   if(status<200||status>=300)throw new ApiException(status);
   try(InputStream in=c.getInputStream();ByteArrayOutputStream out=new ByteArrayOutputStream()){
    byte[] b=new byte[8192];int n;while((n=in.read(b))!=-1){if(out.size()+n>MAX)throw new IOException("size");out.write(b,0,n);}
    return new String(out.toByteArray(),StandardCharsets.UTF_8);
   }
  }finally{c.disconnect();}
 }
}
