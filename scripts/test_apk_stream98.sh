#!/usr/bin/env bash
set -euo pipefail
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
cat > "$DIR/ApkStream98Test.java" <<'JAVA'
package br.com.canarinho.footmanager;
import java.io.*;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.HexFormat;
public class ApkStream98Test {
 static String sha(byte[] b) throws Exception {return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(b));}
 static void check(boolean ok){if(!ok)throw new AssertionError();}
 interface Work {void run() throws Exception;}
 static void rejected(Class<? extends Exception> cls,Work w)throws Exception {try{w.run();throw new AssertionError("accepted invalid content");}catch(Exception e){if(!cls.isInstance(e))throw e;}}
 public static void main(String[] args)throws Exception {
  byte[] payload=new byte[32769];new java.util.Random(98).nextBytes(payload);String hash=sha(payload);
  ByteArrayOutputStream out=new ByteArrayOutputStream();check(ApkStream98.copyVerified(new ByteArrayInputStream(payload),out,payload.length,hash.toUpperCase())==payload.length);check(Arrays.equals(payload,out.toByteArray()));
  rejected(IOException.class,()->ApkStream98.copyVerified(new ByteArrayInputStream(payload),new ByteArrayOutputStream(),payload.length-1,hash));
  rejected(SecurityException.class,()->ApkStream98.copyVerified(new ByteArrayInputStream(payload),new ByteArrayOutputStream(),payload.length,"0".repeat(64)));
  rejected(SecurityException.class,()->ApkStream98.copyVerified(new ByteArrayInputStream(new byte[0]),new ByteArrayOutputStream(),10,sha(new byte[0])));
  rejected(SecurityException.class,()->ApkStream98.copyVerified(new ByteArrayInputStream(payload),new ByteArrayOutputStream(),payload.length,"invalid"));
  rejected(IOException.class,()->ApkStream98.copyVerified(new InputStream(){public int read()throws IOException{throw new IOException("interrupted");}},new ByteArrayOutputStream(),payload.length,hash));
  System.out.println("PASS: exact limit, hash, byte integrity, oversize, empty, invalid hash and interrupted read");
 }
}
JAVA
javac -d "$DIR" app/src/main/java/br/com/canarinho/footmanager/ApkStream98.java "$DIR/ApkStream98Test.java"
java -cp "$DIR" br.com.canarinho.footmanager.ApkStream98Test
