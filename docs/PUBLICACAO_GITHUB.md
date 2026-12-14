# Publicação no próprio CanarinhoFoot

O fluxo usa GitHub Releases do repositório vitorherbst-hub/CanarinhoFoot, sem Cloudflare ou segundo repositório. Não há token extra de distribuição: o job usa o GITHUB_TOKEN do Actions, limitado a Contents: write.

**Atenção:** o repositório permanece privado até o proprietário decidir explicitamente mudar a visibilidade. Releases privados não são acessíveis a amigos anônimos. Tornar o repositório público expõe também código e histórico. Antes disso, revisar histórico, dados e licenças. Se não desejar expor o código, usar repositório de distribuição separado.

Ativação: configurar os três Actions secrets CANARINHO_ANDROID_KEYSTORE_B64 (PKCS12 alias canarinho), CANARINHO_ANDROID_KEYSTORE_PASSWORD e CANARINHO_UPDATE_PRIVATE_KEY (chave RSA PEM separada). Guardar backup seguro das chaves; nunca enviar segredos pelo chat ou Git. Configuração detalhada de geração em docs/PUBLICACAO_CLOUDFLARE.md, seção de chaves apenas; nenhuma conta Cloudflare necessária.

Após tornar o repositório público, selecionar a branch feature/atualizador-3.4 em Actions > Compilar APK > Run workflow e habilitar publish. O fluxo checa visibilidade, assina APK e manifesto, valida certificados anteriores e publica uma release com ambos. O app consulta o manifesto da última release, verifica assinatura e avisa sobre APK novo. O Android exige confirmação. Ele segue offline se a rede estiver indisponível.

O workflow publica por decisão explícita, não a cada commit de desenvolvimento. A cada nova versão, elevar versionCode/versionName. Testar a atualização real em Android e validar exportação/importação antes de enviar a amigos. O APK debug anterior pode exigir desinstalação por certificado diferente. Não desinstalar antes de confirmar o backup. A versão anterior permanece intacta na branch main.
