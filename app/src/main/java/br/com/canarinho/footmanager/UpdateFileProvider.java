package br.com.canarinho.footmanager;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.database.MatrixCursor;
import android.net.Uri;
import android.os.ParcelFileDescriptor;
import android.provider.OpenableColumns;
import java.io.File;
import java.io.FileNotFoundException;

/** Read-only, single APK in private cache. Access requires an explicit URI grant. */
public final class UpdateFileProvider extends ContentProvider {
 @Override public boolean onCreate(){return true;}
 private File file(Uri uri){
  if(!"content".equals(uri.getScheme())||!(getContext().getPackageName()+".update").equals(uri.getAuthority())||!"/canarinho-update.apk".equals(uri.getPath())||uri.getQuery()!=null||uri.getFragment()!=null)throw new SecurityException("URI inválida");
  return new File(getContext().getCacheDir(),"canarinho-update.apk");
 }
 @Override public String getType(Uri uri){file(uri);return "application/vnd.android.package-archive";}
 @Override public ParcelFileDescriptor openFile(Uri uri,String mode)throws FileNotFoundException{
  if(!"r".equals(mode))throw new FileNotFoundException("Somente leitura");
  return ParcelFileDescriptor.open(file(uri),ParcelFileDescriptor.MODE_READ_ONLY);
 }
 @Override public Cursor query(Uri uri,String[] projection,String selection,String[] args,String sort){
  File f=file(uri);
  String[] cols=projection==null?new String[]{OpenableColumns.DISPLAY_NAME,OpenableColumns.SIZE}:projection;
  MatrixCursor cursor=new MatrixCursor(cols);
  Object[] row=new Object[cols.length];
  for(int j=0;j<cols.length;j++){if(OpenableColumns.DISPLAY_NAME.equals(cols[j]))row[j]="Canarinho.apk";else if(OpenableColumns.SIZE.equals(cols[j]))row[j]=f.length();}
  if(f.isFile())cursor.addRow(row);
  return cursor;
 }
 @Override public Uri insert(Uri uri,ContentValues values){throw new UnsupportedOperationException();}
 @Override public int update(Uri uri,ContentValues values,String selection,String[] args){throw new UnsupportedOperationException();}
 @Override public int delete(Uri uri,String selection,String[] args){throw new UnsupportedOperationException();}
}
