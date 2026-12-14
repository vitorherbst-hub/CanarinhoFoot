# Canal de atualizações — Canarinho 3.4 beta

O código e a compilação permanecem privados. A versão beta não ativa a rede até que as variáveis do canal sejam configuradas.

## Distribuição
- Escolher hospedagem HTTPS estática acessível aos testadores, sem login e sem publicar o repositório privado. Servir o manifesto sem redirecionamento, com cache curto; publicar os arquivos versionados primeiro e o manifesto por último.
- Criar e guardar fora do Git uma chave RSA de publicação de conteúdo (separada da assinatura APK). Gerar a chave pública DER em Base64:
  `openssl pkey -in update-private.pem -pubout -outform DER | openssl base64 -A`.
- Configurar as variáveis Actions CANARINHO_FEED_URL e CANARINHO_UPDATE_PUBLIC_KEY. Nunca enviar a chave privada para o aplicativo ou para o repositório.
- Configurar um certificado Android permanente e guardar a keystore e senhas em armazenamento seguro. A compilação beta existente é debug e não deve ser usada como distribuição permanente.
- Caso o certificado antigo seja diferente, exportar a carreira antes de desinstalar a versão antiga e importar na versão assinada. Não apagar dados antes de verificar o backup.

## Publicação
Gerar o manifesto com `python3 scripts/create_update_feed.py`; consultar `--help`. Para conteúdo, passar --html, --revision, --content-url, --content-min-apk. Publicar o HTML exato cujo SHA-256 está no manifesto. O APK precisa de versionCode maior e da mesma assinatura permanente para atualizar no Android. A chave privada RSA assina o manifesto, não substitui o certificado APK.

O HTML baixado é carregado localmente, no próximo início, sem interromper a partida. O WebView usa origem virtual HTTPS fixa para as futuras versões. A migração copia cfm13/cfm12 quando a origem nova estiver vazia, mantendo a antiga intacta. Se a migração reportar falha, o jogo carrega a origem antiga. Não se deve elevar o APK mínimo até validar os backups. O manifesto obrigatório só é considerado quando há consulta online válida.

## Antes da distribuição
- Compilar a beta; testar instalação limpa e atualização sobre versão assinada com o mesmo certificado.
- Verificar migração em Android físico com carreira, estádio e troféus.
- Simular ausência de internet, HTTP indisponível, assinatura inválida, hash inválido, atualização opcional e obrigatória.
- Testar atualização HTML sem reinstalação e sem perda de save.
- Manter backups e compatibilidade dos formatos de save; nunca reutilizar revisão de conteúdo, inclusive para correções/rollback.
- Validar os efeitos de jogos interrompidos e troca de orientação.
- Somente então ativar publicação automática no canal de distribuição.
