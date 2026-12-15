# v67 — Atualização obrigatória

Todas as releases assinadas usam min_apk igual ao versionCode publicado. O APK v67 verifica o manifesto antes de iniciar a carreira, ao retornar ao app e a cada 15 minutos em primeiro plano. Sem validação, o jogo fica bloqueado; em caso de falha, tentar novamente ou sair. Cancelar a instalação ou negar a permissão encerra o aplicativo. O armazenamento das carreiras não é apagado. Builds debug sem configuração permitem testes locais.

Limites: APKs anteriores que já estejam offline não podem ser bloqueados retroativamente. A validação do servidor das operações online é uma etapa separada. Validar instalação, recusa, falha de rede, retorno e preservação de save em aparelho antes da publicação assinada. A release só deve ser publicada após a compilação e verificações existentes.
