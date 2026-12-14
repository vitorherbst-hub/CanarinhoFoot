# Publicação privada GitHub → Cloudflare Pages

A compilação de teste continua automática na branch feature/atualizador-3.4. A publicação pública é manual e fica bloqueada até configurar os segredos. A branch main não foi alterada.

## Configuração única

1. Na conta Cloudflare, criar um projeto Pages do tipo Direct Upload (não Git integration), com produção na branch main. Anotar o nome e a URL HTTPS real pages.dev.
2. Criar um API token limitado à conta e à permissão Cloudflare Pages: Edit. Obter o Account ID.
3. Em GitHub Settings → Secrets and variables → Actions, criar secrets CLOUDFLARE_API_TOKEN, CLOUDFLARE_ACCOUNT_ID, CANARINHO_ANDROID_KEYSTORE_B64, CANARINHO_ANDROID_KEYSTORE_PASSWORD e CANARINHO_UPDATE_PRIVATE_KEY. Nunca enviar chaves para chat, commit ou log.
4. Gerar localmente uma keystore PKCS12 com alias canarinho e senha forte (keytool -genkeypair -storetype PKCS12 -alias canarinho -keyalg RSA -keysize 3072 -validity 10000 -keystore canarinho.p12). Usar Base64 sem quebras de linha do arquivo como valor do secret da keystore. Gerar uma chave RSA separada para assinar manifestos (openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out update-private.pem). Guardar cópias seguras das duas chaves e senha.
5. Criar as variables CANARINHO_PAGES_PROJECT (nome exato) e CANARINHO_PUBLIC_URL (URL HTTPS do projeto, sem barra final).
6. No workflow Compilar APK, Run workflow, selecionar feature/atualizador-3.4 e marcar publish somente quando pronto para disponibilizar o pacote aos testadores.

O job de publicação gera uma chave pública a partir da chave privada de manifesto, compila APK release, assina com keystore permanente, cria manifesto assinado, disponibiliza artefato e publica os arquivos estáticos. Verifica o manifesto no endereço público. O HTML de distribuição e APK ficam acessíveis aos testadores sem login; o código do repositório permanece privado.

Antes de enviar a terceiros: validar instalação, backup/restauração, migração de origem, assinatura e atualização online em aparelho real. O APK de teste anterior tem assinatura debug temporária. Exportar e conferir a carreira antes de eventual desinstalação. Não ativar atualizações obrigatórias antes de validar. A publicação de conteúdo sem novo APK é suportada pelo cliente, mas ainda exige um fluxo separado de publicação que mantenha o último APK compatível. Este workflow publica APK + HTML juntos, com versionCode crescente.
