# Publicação no CanarinhoFoot
O repositório público distribui APKs por GitHub Releases. Sem Cloudflare.

## Ativação única
Crie um Actions repository secret chamado CANARINHO_MASTER_KEY com uma chave aleatória criptograficamente forte de 64 caracteres hexadecimais (256 bits, exemplo de geração local: openssl rand -hex 32). Guarde a chave em gerenciador de senhas. Não use senha humana nem compartilhe pelo chat.
A primeira publicação gera duas chaves RSA independentes (APK e manifesto), armazena-as em um tar criptografado com GPG AES256 e mantém o arquivo como asset de release **rascunho** canarinho-signing-vault. O segredo mestre não fica no repositório. Nunca publicar ou apagar esse rascunho. Guardar backup do arquivo criptografado e da chave mestre separadamente. Não trocar o segredo sem procedimento de migração. Se o cofre sumir após uma release pública, a publicação bloqueia para evitar troca de assinatura.
O workflow publica somente por execução manual com publish marcado. Antes de enviar a amigos, testar instalação, atualização e backup/restauração em Android. Cada nova release precisa versionCode crescente; o verificador recusa assinatura diferente e manifesto inválido.
O código da versão anterior permanece na branch main até aprovação da mudança de branch. O jogo é offline; consulta online opcional de atualização. A instalação do APK exige confirmação Android. A primeira migração do APK debug pode precisar de desinstalação, somente após validar backup.

## Trava de homologação V95
O job publish também exige a variável de repositório CANARINHO_V97_RELEASE_APPROVED=true. Manter ausente ou false até resolver P0, aprovar escopo e homologar versão, conforme docs/v95-homologacao.md. Não configurar automaticamente durante o ciclo local.
