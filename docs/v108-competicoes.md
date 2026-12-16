# V108 / Revisão 45 — Competições

Candidato local, acumulado sobre V107 verificada. Sem push, APK oficial, migração ou publicação.

## Implementação
- `compStandings108`: tabela comum para Carreira/Online/grupos; modelos `careerStandingRows108`, `onlineStandingRows108` e `groupStandingRows108`. Preserva campos existentes, zona e clube destacado; valores numéricos ausentes aparecem como traço, zero permanece zero.
- `compPhaseList108`: apresentação de fases da Carreira (incluindo internacionais e seleções) e da liga Online, com resultados e pênaltis somente quando registrados.
- `uiCalendar108`: estrutura comum de calendário, controles e súmulas; adaptadores preservam filtro de divisão/ano Carreira e consultas autorizadas Online.
- `onlineCalendarGames108` e `onlineRoundVisible108`: mesma referência de rodadas concluídas da Tabela (`nationalOnlineCompleted92`), ocultando placares, pênaltis e detalhes de partidas futuras na consulta do calendário. Consulta de rodada valida identidade da conta/liga e temporada/rodada retornadas; não aumenta frequência de consultas.

## Limites
Não houve alteração de regras esportivas, classificação calculada, sorteios, acesso/rebaixamento, cronograma, RPC ou banco. Brasileirão é a única competição operacional no Online; demais competições dependem de implementação do servidor. A Carreira mantém seus campeonatos existentes e consulta europeia/mundial nas capacidades anteriores. Renderizadores compartilhados não equivalem a motor de calendário único. Sem validação física Android ou duas contas reais.

## Próxima revisão
V109 / Rev46: estatísticas, histórico, treinador, Gazeta, troféus e premiações. Continuar do ZIP V108, sem publicação intermediária.
