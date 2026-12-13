package br.com.canarinho.footmanager;
import android.app.Activity;
import android.os.Bundle;
import android.content.Intent;
import android.net.Uri;
import android.webkit.*;
import android.view.View;
import android.widget.Toast;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;

public class MainActivity extends Activity {
 private WebView web;
 private ValueCallback<Uri[]> chooser;
 private String pendingBackup;
 @Override public void onCreate(Bundle state) {
  super.onCreate(state);
  web = new WebView(this);
  setContentView(web);
  WebSettings s = web.getSettings();
  s.setJavaScriptEnabled(true); s.setDomStorageEnabled(true);
  s.setAllowFileAccess(false); s.setAllowContentAccess(true);
  web.addJavascriptInterface(new BackupBridge(), "CanarinhoAndroid");
  web.setWebViewClient(new WebViewClient() {
   @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) { return !r.getUrl().toString().startsWith("file:///android_asset/"); }
   @Override public void onPageFinished(WebView v,String url) {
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
  web.loadUrl("file:///android_asset/index.html");
 }
 public class BackupBridge {
  @JavascriptInterface public void saveBackup(String content,String name){
   runOnUiThread(()->{pendingBackup=content;Intent i=new Intent(Intent.ACTION_CREATE_DOCUMENT);i.setType("application/json");i.addCategory(Intent.CATEGORY_OPENABLE);i.putExtra(Intent.EXTRA_TITLE,name);startActivityForResult(i,11);});
  }
 }
 @Override protected void onActivityResult(int req,int result,Intent data){
  super.onActivityResult(req,result,data);
  if(req==10&&chooser!=null){chooser.onReceiveValue(result==RESULT_OK&&data!=null?new Uri[]{data.getData()}:null);chooser=null;}
  if(req==11&&result==RESULT_OK&&data!=null&&pendingBackup!=null){
   try(OutputStream o=getContentResolver().openOutputStream(data.getData())){o.write(pendingBackup.getBytes(StandardCharsets.UTF_8));Toast.makeText(this,"Backup salvo",Toast.LENGTH_SHORT).show();}
   catch(Exception e){Toast.makeText(this,"Falha ao salvar backup",Toast.LENGTH_LONG).show();}
   pendingBackup=null;
  }
 }
}
