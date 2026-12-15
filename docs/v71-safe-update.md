# v71 / 8.7 Smart Update Beta — Rev. 09

Base: v70 Rev. 08, commit 6ddb1ffcb52afa2891eb82ac423850910032effb.

## Comportamento
- A consulta de atualização continua na abertura, no retorno ao app, a cada 15 minutos em primeiro plano e sob demanda. O manifesto assinado, hash, certificado permanente e versão mínima permanecem obrigatórios.
- Uma atualização detectada (ou falha de validação de versão) fica pendente durante partida de carreira, intervalo, pausa, pênaltis, simulação instantânea, fechamento de rodada, Copa do Mundo e rodada online em acompanhamento. A rodada online é identificada pelo estado recebido e pela janela de 30 minutos do servidor. Uma operação online em andamento também adia o bloqueio.
- Em carreira, o resumo pós-jogo continua consultável. Ao sair para o menu, ou tentar começar outra partida, a atualização é exigida. O início da próxima partida, avanço rápido de calendário e virada de temporada são protegidos enquanto a atualização estiver pendente. No online, o aviso obrigatório pode aparecer quando a rodada terminar ou ao deixar a visualização da liga; a simulação do servidor continua independente do aparelho.
- No limite seguro, o JavaScript confirma o salvamento local da carreira e bloqueia novas ações antes de retornar ao Android. O instalador só é oferecido após essa confirmação. Falha de gravação mantém a atualização pendente, informa o jogador e permite nova tentativa/backup. Não é exigida confirmação de envio à nuvem, que permanece assíncrono. Em uma abertura fria, antes de carregar o jogo, a validação obrigatória ocorre normalmente.
- O Android aguarda o retorno da verificação no WebView e reavalia o estado pendente a cada segundo enquanto está em primeiro plano. O diálogo só aparece em primeiro plano, depois de um limite seguro. O usuário não pode dispensar a atualização para iniciar novo jogo.
- As versões até v70 não possuem esse mecanismo. A instalação da própria v71 ainda pode ser solicitada no meio de uma partida pela versão anterior. A proteção passa a valer nas consultas realizadas pela v71 e posteriores.

## Escopo e verificação
- Mudanças nos dois arquivos Java do atualizador e na camada JS de fronteira da partida. Nenhuma mudança de simulação, economia, layout pós-jogo, esquema/RPC Supabase, identidade de pacote, dados de carreira ou certificado.
- 17 scripts JS passaram localmente; a nova regressão exercita estados ativos, resumo, tentativa de avanço, falha de gravação, recuperação, online e o contrato Java por inspeção estática. HTML reconstruído e verificado byte a byte; sintaxe JS aprovada. Compilação Android e assinatura dependem da CI. Não houve teste físico de Android, troca de APK ou interrupção de rede real. Validar a próxima atualização v71 -> versão posterior no aparelho, inclusive pausa/intervalo e perda de conexão.
