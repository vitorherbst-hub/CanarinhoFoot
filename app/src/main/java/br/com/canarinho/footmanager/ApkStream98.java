package br.com.canarinho.footmanager;

import java.io.InputStream;
import java.io.OutputStream;
import java.io.IOException;
import java.security.MessageDigest;

/** Bounded streaming transfer. Caller must use a private temporary file and delete it on failure. */
final class ApkStream98 {
 private ApkStream98() {}
 static long copyVerified(InputStream in, OutputStream out, long max, String expected) throws Exception {
  if(max<1 || expected==null || !expected.matches("[0-9a-fA-F]{64}"))throw new SecurityException("Hash inválido");
  MessageDigest digest=MessageDigest.getInstance("SHA-256");
  byte[] buffer=new byte[8192]; long count=0; int n;
  while((n=in.read(buffer))!=-1){
   if(n==0)throw new IOException("Leitura sem progresso");
   if(n>max-count)throw new IOException("Arquivo excede limite");
   digest.update(buffer,0,n);out.write(buffer,0,n);count+=n;
  }
  byte[] bytes=digest.digest(), expectedBytes=new byte[32];
  for(int i=0;i<32;i++)expectedBytes[i]=(byte)Integer.parseInt(expected.substring(i*2,i*2+2),16);
  if(count==0 || !MessageDigest.isEqual(bytes,expectedBytes))throw new SecurityException("Hash inválido");
  return count;
 }
}
