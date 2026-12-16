#!/usr/bin/env bash
# Never enable xtrace. Keys are not artifacts or repository files.
set -euo pipefail
umask 077
encrypt() {
  printf '%s\n' "$MASTER" | gpg --batch --yes --no-symkey-cache --pinentry-mode loopback --passphrase-fd 0 --symmetric --cipher-algo AES256 --s2k-digest-algo SHA512 --s2k-mode 3 --s2k-count 65011712 --output "$2" "$1"
}
decrypt() {
  printf '%s\n' "$MASTER" | gpg --batch --yes --no-symkey-cache --pinentry-mode loopback --passphrase-fd 0 --output "$2" --decrypt "$1"
}
if [[ "${1:-}" == "--self-test" ]]; then
  T=$(mktemp -d)
  trap 'rm -rf "$T"' EXIT
  MASTER=$(openssl rand -hex 32)
  printf 'test-canary' > "$T/plain"
  encrypt "$T/plain" "$T/encrypted"
  decrypt "$T/encrypted" "$T/restored"
  cmp "$T/plain" "$T/restored"
  MASTER=$(openssl rand -hex 32)
  if decrypt "$T/encrypted" "$T/wrong" 2>/dev/null; then
    echo "Wrong password accepted" >&2; exit 1
  fi
  echo "Vault encryption/decryption self-test OK"
  exit 0
fi
: "${MASTER:?Configure CANARINHO_MASTER_KEY in GitHub Actions secrets}"
# Require a randomly generated 64-character hex key (256 bits).
[[ "$MASTER" =~ ^[0-9a-fA-F]{64}$ ]] || { echo "Use uma chave aleatoria de 64 caracteres hexadecimais." >&2; exit 1; }
: "${RUNNER_TEMP:?}" "${DIST_REPO:?}" "${GITHUB_ENV:?}" "${GITHUB_SHA:?}"
DIR="$RUNNER_TEMP/canarinho-signing"
ENC="$RUNNER_TEMP/canarinho-vault.tar.gpg"
TAG="canarinho-signing-vault"
mkdir -m 700 "$DIR"
trap 'rm -f "$DIR/vault.tar"' EXIT
# Read all release metadata; fail closed if API unavailable.
META=$(gh api --paginate "repos/$DIST_REPO/releases?per_page=100" | jq -s 'add // []')
COUNT=$(jq --arg tag "$TAG" '[.[] | select(.tag_name==$tag)] | length' <<< "$META")
if [[ "$COUNT" == 1 ]]; then
  [[ "$(jq -r --arg tag "$TAG" '.[] | select(.tag_name==$tag) | .draft' <<< "$META")" == true ]] || { echo "Cofre nao esta em rascunho. Interrompido." >&2; exit 1; }
  ASSET=$(jq -r --arg tag "$TAG" '.[] | select(.tag_name==$tag) | .assets[] | select(.name=="canarinho-vault.tar.gpg") | .id' <<< "$META")
  [[ "$ASSET" =~ ^[0-9]+$ ]]
  gh api "repos/$DIST_REPO/releases/assets/$ASSET" -H "Accept: application/octet-stream" > "$ENC"
  decrypt "$ENC" "$DIR/vault.tar"
  tar -xf "$DIR/vault.tar" -C "$DIR" --no-same-owner --no-same-permissions canarinho.p12 update.pem password
elif [[ "$COUNT" == 0 ]]; then
  [[ "${CANARINHO_VAULT_READ_ONLY:-0}" != 1 ]] || { echo "Cofre ausente; homologacao nao pode criar chaves." >&2; exit 1; }
  [[ "$(jq '[.[] | select(.draft==false)] | length' <<< "$META")" == 0 ]] || { echo "Ja ha uma release; nao gerar novas chaves." >&2; exit 1; }
  PASSWORD=$(openssl rand -hex 32)
  echo "::add-mask::$PASSWORD"
  printf '%s' "$PASSWORD" > "$DIR/password"
  export KEYSTORE_PASSWORD="$PASSWORD"
  keytool -genkeypair -noprompt -storetype PKCS12 -alias canarinho -keyalg RSA -keysize 3072 -validity 10000 -dname "CN=Canarinho Foot Manager" -keystore "$DIR/canarinho.p12" -storepass:env KEYSTORE_PASSWORD -keypass:env KEYSTORE_PASSWORD
  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out "$DIR/update.pem"
  tar -cf "$DIR/vault.tar" -C "$DIR" canarinho.p12 update.pem password
  encrypt "$DIR/vault.tar" "$ENC"
  # Prove the encrypted backup is readable before storing it.
  decrypt "$ENC" "$DIR/roundtrip.tar"
  cmp "$DIR/vault.tar" "$DIR/roundtrip.tar"
  rm -f "$DIR/roundtrip.tar"
  gh release create "$TAG" "$ENC" --repo "$DIST_REPO" --draft --target "$GITHUB_SHA" --title "Cofre de assinatura - NAO PUBLICAR" --notes "Backup criptografado. Manter como rascunho e nao apagar."
else
  echo "Cofres duplicados. Interrompido." >&2; exit 1
fi
for file in canarinho.p12 update.pem password; do test -s "$DIR/$file"; done
echo "::add-mask::$(cat "$DIR/password")"
printf 'CANARINHO_VAULT_DIR=%s\n' "$DIR" >> "$GITHUB_ENV"
echo "Cofre de assinatura preparado."
