package br.com.canarinho.footmanager;
import android.app.Activity;
import android.os.Bundle;
import android.content.Intent;
import android.net.Uri;
import android.webkit.*;
import android.view.View;
import android.widget.Toast;
import android.widget.FrameLayout;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Movie;
import android.os.SystemClock;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.ByteArrayInputStream;
import org.json.JSONObject;
import android.util.Log;
import java.nio.charset.StandardCharsets;

public class MainActivity extends Activity {
 private WebView web;
 private FrameLayout root;
 private View opening;
 private final Runnable endOpening=()->{if(root!=null&&opening!=null){root.removeView(opening);opening=null;}};
 private static final long OPENING_MS=3000L;
 private ValueCallback<Uri[]> chooser;
 private String pendingBackup;
 private GameUpdater updater;
 private byte[] gameHtml;
 private JSONObject legacySave;
 private int stage=0;
 private boolean gateOpen=false, started=false;
 private final android.os.Handler updateHandler=new android.os.Handler(android.os.Looper.getMainLooper());
 private final Runnable periodicCheck=new Runnable(){public void run(){if(updater!=null)updater.check();updateHandler.postDelayed(this,15*60*1000L);}};
 void setUpdateGate(boolean open){
  if(isFinishing()||isDestroyed())return;
  gateOpen=open;
  if(!open){web.setVisibility(View.INVISIBLE);web.onPause();return;}
  web.onResume();
  if(!started){started=true;startGame();}
  else if(stage==5||stage==-1)web.setVisibility(View.VISIBLE);
 }
 private static final String OLD="file:///android_asset/index.html", BOOT="https://canarinho.invalid/boot", GAME="https://canarinho.invalid/index.html";
 @Override public void onCreate(Bundle state) {
  super.onCreate(state);
  updater = new GameUpdater(this);
  gameHtml=updater.startupHtml();
  web = new WebView(this);
  root=new FrameLayout(this);
  root.addView(web,new FrameLayout.LayoutParams(-1,-1));
  setContentView(root);
  WebSettings s = web.getSettings();
  s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true);
  s.setCacheMode(WebSettings.LOAD_NO_CACHE);
  web.clearCache(true); // Resource cache only: never clear DOM storage or careers.
  s.setAllowFileAccess(false); s.setAllowContentAccess(true);
  s.setAllowFileAccessFromFileURLs(false); s.setAllowUniversalAccessFromFileURLs(false);
  web.addJavascriptInterface(new BackupBridge(), "CanarinhoAndroid");
  web.addJavascriptInterface(new CloudBridge(this,web), "CanarinhoCloud");
  web.setWebViewClient(new WebViewClient() {
   @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
    String u=r.getUrl().toString(); return !OLD.equals(u)&&!BOOT.equals(u)&&!GAME.equals(u);
   }
   @Override public WebResourceResponse shouldInterceptRequest(WebView v,WebResourceRequest r){
    String u=r.getUrl().toString();
    if(GAME.equals(u))return new WebResourceResponse("text/html","UTF-8",200,"OK",java.util.Collections.singletonMap("Cache-Control","no-store, no-cache"),new ByteArrayInputStream(gameHtml));
    if(BOOT.equals(u))return new WebResourceResponse("text/html","UTF-8",new ByteArrayInputStream("<!doctype html><html><body></body></html>".getBytes(StandardCharsets.UTF_8)));
    if(u.startsWith("file:///android_asset/")||u.startsWith("data:")||u.startsWith("blob:"))return null;
    return new WebResourceResponse("text/plain","UTF-8",403,"Blocked",java.util.Collections.emptyMap(),new ByteArrayInputStream(new byte[0]));
   }
   @Override public void onPageFinished(WebView v,String url) {
    if(stage==1&&OLD.equals(url)){
     stage=2;
     v.evaluateJavascript("(function(){try{return {ok:true,cfm13:localStorage.getItem('cfm13'),cfm12:localStorage.getItem('cfm12')}}catch(e){return {ok:false}}})()", value->{
      try {legacySave=new JSONObject(value);if(!legacySave.optBoolean("ok"))throw new Exception("localStorage");stage=3;v.loadUrl(BOOT);}
      catch(Exception e){fallback();}
     });return;
    }
    if(stage==3&&BOOT.equals(url)){
     stage=4;
     String js="(function(d){try{if(localStorage.getItem('cfm13')===null&&localStorage.getItem('cfm12')===null){for(var k of ['cfm13','cfm12'])if(typeof d[k]==='string')localStorage.setItem(k,d[k]);}return true;}catch(e){return false;}})("+legacySave.toString()+")";
     v.evaluateJavascript(js,value->{
      if("true".equals(value)){
       getSharedPreferences("canarinho-update",MODE_PRIVATE).edit().putBoolean("origin_migrated",true).commit();
       stage=5;v.loadUrl(GAME);
      }else fallback();
     });return;
    }
    if(!(stage==5&&GAME.equals(url))&&!(stage==-1&&OLD.equals(url)))return;
    v.setVisibility(gateOpen?View.VISIBLE:View.INVISIBLE);
    v.evaluateJavascript("if(typeof exportBackup==='function'){exportBackup=function(){CanarinhoAndroid.saveBackup(JSON.stringify(s),'Canarinho_'+s.year+'_carreira.json')}}",null);
   }
  });
  web.setWebChromeClient(new WebChromeClient(){
   @Override public boolean onShowFileChooser(WebView v, ValueCallback<Uri[]> c, FileChooserParams p){
    if(chooser!=null) chooser.onReceiveValue(null); chooser=c;
    Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.setType("*/*");i.addCategory(Intent.CATEGORY_OPENABLE);
    startActivityForResult(i,10);return true;
   }
  });
  web.setVisibility(View.INVISIBLE);
  if(state==null)showOpening();
  updater.check();
 }
 // The intro is a native overlay only; it never grants access through the update gate.
 private void showOpening(){
  try(InputStream in=getAssets().open("abertura-canarinho.gif")){
   final Movie movie=Movie.decodeStream(in);
   if(movie==null||movie.width()<=0||movie.height()<=0)return;
   opening=new View(this){
    private long firstFrame=-1L;
    @Override protected void onDraw(Canvas canvas){
     super.onDraw(canvas);
     if(firstFrame<0)firstFrame=SystemClock.uptimeMillis();
     long elapsed=SystemClock.uptimeMillis()-firstFrame;
     canvas.drawColor(Color.rgb(4,16,13));
     float scale=Math.min((float)getWidth()/movie.width(),(float)getHeight()/movie.height());
     if(scale<=0)return;
     int duration=movie.duration();
     movie.setTime((int)Math.min(elapsed,Math.max(0,duration-1)));
     canvas.save();
     canvas.translate((getWidth()-movie.width()*scale)/2f,(getHeight()-movie.height()*scale)/2f);
     canvas.scale(scale,scale);
     movie.draw(canvas,0,0);
     canvas.restore();
     if(elapsed<OPENING_MS)postInvalidateOnAnimation();
    }
   };
   opening.setLayerType(View.LAYER_TYPE_SOFTWARE,null);
   opening.setClickable(true);
   opening.setContentDescription("Abertura Canarinho Foot Manager");
   root.addView(opening,new FrameLayout.LayoutParams(-1,-1));
   updateHandler.postDelayed(endOpening,OPENING_MS);
  }catch(java.io.IOException|RuntimeException e){
   Log.w("CanarinhoOpening","Abertura indisponivel; seguindo com inicializacao normal",e);
   endOpening.run();
  }
 }
 private void startGame(){
  if(getSharedPreferences("canarinho-update",MODE_PRIVATE).getBoolean("origin_migrated",false)){stage=5;web.loadUrl(GAME);}
  else {stage=1;web.setVisibility(View.INVISIBLE);web.loadUrl(OLD);}
 }
 private void fallback(){
  Log.w("CanarinhoUpdate","Migracao indisponivel; origem antiga mantida");
  stage=-1;web.loadUrl(OLD);web.setVisibility(gateOpen?View.VISIBLE:View.INVISIBLE);
  Toast.makeText(this,"Carreira mantida na versao integrada.",Toast.LENGTH_LONG).show();
 }
 @Override protected void onResume(){super.onResume();if(updater!=null)updater.check();updateHandler.removeCallbacks(periodicCheck);updateHandler.postDelayed(periodicCheck,15*60*1000L);}
 @Override protected void onPause(){updateHandler.removeCallbacks(periodicCheck);super.onPause();}
 @Override protected void onDestroy(){updateHandler.removeCallbacks(periodicCheck);updateHandler.removeCallbacks(endOpening);endOpening.run();super.onDestroy();}
 public class BackupBridge {
  @JavascriptInterface public void shareInvite(String name,String code){
   if(code==null||!code.matches("[A-F0-9]{12}"))return;
   String title=name==null?"Canarinho":name.substring(0,Math.min(40,name.length()));
   runOnUiThread(()->{Intent send=new Intent(Intent.ACTION_SEND);send.setType("text/plain");send.putExtra(Intent.EXTRA_TEXT,"Venha jogar a liga "+title+" no Canarinho Foot Manager! Código: "+code+"\nAbra Multiplayer > Entrar.");startActivity(Intent.createChooser(send,"Compartilhar convite"));});
  }
  @JavascriptInterface public void checkUpdates(){runOnUiThread(()->{if((stage==5||stage==-1)&&updater!=null)updater.check(true);});}
  @JavascriptInterface public void saveBackup(String content,String name){
   runOnUiThread(()->{pendingBackup=content;Intent i=new Intent(Intent.ACTION_CREATE_DOCUMENT);i.setType("application/json");i.addCategory(Intent.CATEGORY_OPENABLE);i.putExtra(Intent.EXTRA_TITLE,name);startActivityForResult(i,11);});
  }
 }
 @Override protected void onActivityResult(int req,int result,Intent data){
  super.onActivityResult(req,result,data);
  if(updater!=null)updater.onActivityResult(req,result);
  if(req==10&&chooser!=null){chooser.onReceiveValue(result==RESULT_OK&&data!=null?new Uri[]{data.getData()}:null);chooser=null;}
  if(req==11&&result==RESULT_OK&&data!=null&&pendingBackup!=null){
   try(OutputStream o=getContentResolver().openOutputStream(data.getData())){o.write(pendingBackup.getBytes(StandardCharsets.UTF_8));Toast.makeText(this,"Backup salvo",Toast.LENGTH_SHORT).show();}
   catch(Exception e){Toast.makeText(this,"Falha ao salvar backup",Toast.LENGTH_LONG).show();}
   pendingBackup=null;
  }
 }
}
