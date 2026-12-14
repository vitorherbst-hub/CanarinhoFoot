# Distribuição somente pelo GitHub

Substitui o plano Cloudflare. A branch main do projeto privado permanece intacta.

- Desenvolvimento privado: vitorherbst-hub/CanarinhoFoot.
- Distribuição pública: vitorherbst-hub/CanarinhoFoot-Updates, inicializada com README na branch main.
- O workflow publica somente APK assinado e manifesto assinado; não copia fontes nem HTML separado. O APK, como qualquer APK WebView, contém os arquivos executáveis do jogo e pode ser inspecionado por terceiros.
- O cliente consulta https://raw.githubusercontent.com/vitorherbst-hub/CanarinhoFoot-Updates/main/updates.json e exibe aviso quando existe APK mais recente. A instalação requer confirmação Android. O jogo local funciona sem internet.

## Ativação única

1. Criar o repositório público CanarinhoFoot-Updates com README. O repositório privado NÃO deve ser tornado público.
2. Gerar um fine-grained personal access token limitado ao repositório público e Contents: Read and write. Guardar em Actions secrets do repositório privado com o nome CANARINHO_DISTRIBUTION_TOKEN.
3. Gerar uma keystore permanente PKCS12 (alias canarinho, RSA, senha forte) e uma chave RSA separada para manifestos. Manter cópias privadas e seguras fora do Git. Inserir como Actions secrets no repositório privado: CANARINHO_ANDROID_KEYSTORE_B64 (arquivo PKCS12 codificado em Base64), CANARINHO_ANDROID_KEYSTORE_PASSWORD e CANARINHO_UPDATE_PRIVATE_KEY (PEM). Não enviar credenciais pelo chat.
4. No workflow Compilar APK, Run workflow, selecionar feature/atualizador-3.4 e marcar publish. Publicar primeiro apenas para validar em aparelho de teste; os arquivos do repositório de distribuição são públicos. Não encaminhar o APK aos amigos até testar preservação da carreira.
5. A versão debug anterior usa outro certificado potencialmente incompatível. Exportar e validar a carreira antes de eventual desinstalação. Instalar o APK assinado e importar o backup se necessário.
6. Para futuras versões aumentar versionCode e versionName e executar publicação após teste. O workflow rejeita versões repetidas ou inferiores, compara o certificado do APK anterior, verifica a assinatura do manifesto anterior e compara arquivos públicos após o push.

A primeira etapa usa aviso de APK; atualização de HTML sem reinstalação permanece implementada no cliente, mas não é publicada neste fluxo, para evitar disponibilizar HTML separado sem decisão explícita. A assinatura não garante compatibilidade de saves; validar em aparelho real. Não exigir atualização obrigatória para as versões estáveis antes da validação.
