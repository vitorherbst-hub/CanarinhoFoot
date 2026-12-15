# v69 / 8.5 Performance Beta — preparação para homologação

Base: v68, commit 9d97e780a6a2e72e932434bdea6cdc5ac4856538. Sem mudanças de esquema, credenciais, Java, assinatura do APK ou regras do motor.

## Interface pós-jogo
- Resumo esportivo em primeiro plano: gols, cartões, substituições, lesões em ordem cronológica, melhor nota registrada, posse e finalizações quando disponíveis; escalações e notas consultáveis.
- Finanças da partida carregadas somente quando o usuário abre a consulta. A área Finanças mantém os mesmos cálculos e extrato. Não ocultar o público ou alterar os valores econômicos. Bilheteria da súmula histórica disponível em consulta.
- Painéis redundantes da transmissão ficam ocultos após o apito final; a narração, os placares e a classificação permanecem. No online, a última súmula disponível é solicitada ao servidor e mantida em memória por partida; falhas oferecem nova tentativa. Não inventar estatísticas.

## Otimização
- Transação síncrona de encerramento: adia apenas a persistência, preservando os preparos anteriores (economia, química, ofertas, avisos). Grava o estado consolidado uma vez após a conclusão; erro de gravação mantém a indicação de falha. Mesma estrutura e checkpoints da carreira. Uma serialização final é reutilizada para o armazenamento local e arquivo nativo.
- Indexação temporária dos elencos/posições para transferências, mercado, disciplina e treino de IA. Cache de escalação por equipe durante recuperação; mapa do calendário por rodada; painel final renderizado uma vez enquanto o DOM continua presente.
- O polling online conserva os 12 segundos e atualização dos dados, mas não reconstrói a tela Ao vivo se a assinatura relevante não mudou; a consulta da súmula é limitada à partida e conta atuais. Não alterar a sincronização do servidor sem medição, nem desativar regras de atualização.
- Telemetria local em memória: últimas 60 amostras de simulação, persistência e total (window.canarinhoPerformance69()). Não enviar informações pessoais ao servidor.

## Evidências locais
- Comparação reproduzível do motor completo em 24 eventos de calendário usando semente fixa, DOM e armazenamento simulados: média do encerramento v68 199,38 ms; v69 41,02 ms; pico 313,29 vs. 74,48 ms. 280 vs. 48 gravações no armazenamento simulado (duas cópias por persistência). Placares, classificação, caixa, habilidades, físico, lesões e tamanho dos elencos comparados foram idênticos nos 24 eventos. Não é medição de Android real, rede ou interface.
- 15 scripts de regressão JavaScript passaram, incluídos o teste da transação (3.800 operações) e o teste de 100 temporadas sintéticas do subsistema IA (38 rodadas/temporada, 702 jogadores). Marcos 10, 25, 50, 100: quantidade de atletas e IDs preservados, potencial respeitado, saldo/elenco humano intactos. O teste sintético não substitui a simulação integral das carreiras e não comprova balanceamento de longo prazo.
- Teste visual Chromium 390 × 844, armazenamento simulado: GIF inicial, partida encerrada, resumo primeiro, consulta financeira abre/fecha e cursor salvo. Sem erros JavaScript observados. Navegação direta por servidor local bloqueada pelo ambiente; teste DOM executado com o HTML integral em memória.
- Testes do manifesto e cofre aprovados. A v68 publicada permanece como versão obrigatória até aprovação do APK v69 e homologação no Android. O GitHub Actions compila o APK de teste após push; a release assinada exige disparo manual com publish=true.

## Pendências e critérios de aceite
- Medir no celular o tempo de simulação + gravação + renderização, abertura de menus e uso de memória em carreira antiga; testar aparelho de menor desempenho, perda de conexão, retomada e atualização assinada.
- Simular 10, 25, 50 e 100 temporadas completas (todas as competições, finanças, persistência, envelhecimento e transferências). Investigar se o histórico crescente prejudica a gravação. O stress isolado da IA não mede a evolução real de todo o jogo.
- Homologar online em liga de teste e medir requisições, consultas do servidor e fim de rodada; nenhuma alteração foi aplicada ao banco em produção. Revisão estrutural por etapas: separar módulos e remover código legado só após testes de equivalência; não apagar funções usadas por camadas de compatibilidade. Preservar histórico, carreira e backups.
