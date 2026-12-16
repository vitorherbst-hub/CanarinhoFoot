# V96 / Rev33 — 8.14.6 Integração Beta (candidata bloqueada)
V95 liberada para continuidade, não para publicação. A Carreira permanece referência; Online preparação antecipada e transmissão passiva. Sem commit, release, alteração em produção ou execução de SQL de escrita.

## Entrega
- 154 hashes Git V95 conferidos. Versão 96, cabeçalho e trava de release específica CANARINHO_V96_RELEASE_APPROVED. Não habilitar.
- Consulta somente leitura ao catálogo do projeto ativo: quatro âncoras do draft V87 aparecem exatamente uma vez nas funções implantadas; campos de jogadores, equipes e ligas conferidos. API efetiva autentica auth.uid(), localiza clube por liga/UID, bloqueia linha da liga FOR UPDATE, valida temporada/rodada e horário; wrapper encaminha beta_calendar87 para calendar_report87 e demais beta para api. complete_training bloqueia linhas e liquida treinos vencidos. Isso não prova autorização de todas as rotas nem concorrência real.
- Draft alternativo supabase/drafts/v96/roster96_staging.sql preserva V87 histórico, exige opt-in de sessão em ambiente isolado, valida fingerprints das quatro funções, mantém transação e RLS. É alternativa ao V87, NÃO executar ambos. Guarda de sessão é precaução, não identificação automática de ambiente. Não aplicar na produção. Se qualquer fingerprint divergir, abortar e revisar.
- Reserva persiste UUID, não número reutilizável; cliente envia UUID dos titulares e reservas junto dos números se servidor anunciar roster96. Servidor proposto compara as duas listas ordenadas sob bloqueio da liga antes de confirmar. Se elenco mudar, cliente rejeita rascunho desatualizado e pede reconfirmação. Banco vazio explícito distinto de ausência; clientes antigos sem banco mantêm fluxo legado. Não há fake de capacidade em produção.
- Cancelamento exige treino ativo e clube próprio, bloqueio da linha e rechecagem do relógio; sem XP, bônus ou reembolso. Motor de substituição médica restringe escolha ao banco configurado; não criar intervenção ao vivo. Rascunho não testado no PostgreSQL.

## Reconciliação das migrações (leitura 16/12/2026)
26 registros ativos, 22 arquivos migrations locais; 12 pares com timestamp e nome coincidentes, demais precisam comparação de definições e efeitos. Correspondência nominal não comprova equivalência. Não executar migration repair, nem reaplicar histórico. Matriz abaixo inclui todos os registros do servidor; quatro sem equivalente direto em migrations (podem existir rascunhos/trechos em outros arquivos). Comparar com schema-only export em staging e preservar ordem efetiva.

| Versão servidor | Nome servidor | Arquivo local | Estado |
|---|---|---|---|
| 20261214021655 | cloud_saves | 202612130001_cloud_saves.sql | Candidato nominal, revisar |
| 20261214031821 | separate_career_autosaves | Sem migration local direta | Ausente de migrations, reconciliar |
| 20261214032914 | canarinho_multiplayer | 20261214060000_multiplayer.sql | Candidato nominal, revisar |
| 20261214130831 | career_center_metadata | 20261214090000_career_center_metadata.sql | Candidato nominal, revisar |
| 20261214171603 | canarinho_online_pilot | 20261214171603_canarinho_online_pilot.sql | Coincide nome/timestamp |
| 20261214171633 | canarinho_online_fix_score | 20261214171633_canarinho_online_fix_score.sql | Coincide nome/timestamp |
| 20261214171658 | canarinho_online_score_variables | 20261214171658_canarinho_online_score_variables.sql | Coincide nome/timestamp |
| 20261214173210 | canarinho_online_first_round_same_day | 20261214173210_canarinho_online_first_round_same_day.sql | Coincide nome/timestamp |
| 20261214174950 | canarinho_online_admin_pause_resume | 20261214174950_canarinho_online_admin_pause_resume.sql | Coincide nome/timestamp |
| 20261214182123 | canarinho_online_live_names_scorers | 20261214182123_canarinho_online_live_names_scorers.sql | Coincide nome/timestamp |
| 20261214182206 | canarinho_online_market_stadium | 20261214182206_canarinho_online_market_stadium.sql | Coincide nome/timestamp |
| 20261214182256 | canarinho_online_auto_confirm_cron | 20261214182256_canarinho_online_auto_confirm_cron.sql | Coincide nome/timestamp |
| 20261214191948 | canarinho_online_notifications | 20261214191948_canarinho_online_notifications.sql | Coincide nome/timestamp |
| 20261214191952 | canarinho_online_management | 20261214191952_canarinho_online_management.sql | Coincide nome/timestamp |
| 20261214191956 | canarinho_sponsorship | 20261214191956_canarinho_sponsorship.sql | Coincide nome/timestamp |
| 20261214200530 | canarinho_training_and_admin_activity | 20261214200530_canarinho_training_and_admin_activity.sql | Coincide nome/timestamp |
| 20261215015138 | v63_calendar_reports_and_discipline | Sem migration local direta | Ausente de migrations, reconciliar |
| 20261215022321 | v63_online_round1_economy_and_match_xp_repair89 | Sem migration local direta | Ausente de migrations, reconciliar |
| 20261215030004 | online_age_lifecycle90_v64 | 20261215030000_online_age_and_lifecycle90.sql | Candidato nominal, revisar |
| 20261215151240 | online_rules_medical92_v65 | 20261215120000_online_rules_medical92.sql | Candidato nominal, revisar |
| 20261215181658 | career_ai_development93_targeted_catchup | Sem migration local direta | Ausente de migrations, reconciliar |
| 20261216005157 | balanceamento74_rev12 | 20261216010000_balanceamento74.sql | Candidato nominal, revisar |
| 20261216012719 | highlights76_rev14 | 20261216013000_highlights76.sql | Candidato nominal, revisar |
| 20261216013834 | highlight_probability78_rev15 | 20261216014000_highlight_probability78.sql | Candidato nominal, revisar |
| 20261216023112 | development80_rev17 | 20261216023000_development80.sql | Candidato nominal, revisar |
| 20261216025339 | discipline81_rev18 | 20261216030000_discipline81.sql | Candidato nominal, revisar |

## Roteiro obrigatório de staging
- [ ] Clonar somente esquema e dados sintéticos, restaurar funções e permissões, confirmar fingerprints e âncoras. Não copiar dados pessoais para PDF. Verificar política de acesso ao backup e rollback.
- [ ] Criar duas contas de teste em liga isolada, autenticar, testar acesso cruzado e fora da liga, mutações autorizadas e anônimas rejeitadas.
- [ ] Confirmar 11 titulares e 0/12 reservas, ordem, duplicidade, titular repetido, lesão, suspensão, treino até cutoff, ID trocado após transferência e número reutilizado. Confirmar novamente por view; cliente legado sem banco deve limpar registro da rodada conforme regra V87.
- [ ] Testar janela fechada, liga pausada, temporada/rodada incorretas, chamadas simultâneas, fechamento e venda/treino concorrentes.
- [ ] Cancelar treino ativo, conferir XP/caixa inalterados, notificação única, cancelamento repetido rejeitado, treino já vencido concluído normalmente.
- [ ] Simular lesão com banco configurado, vazio e ausente; validar seleção de goleiro e ausência de atleta vendido. Testar round idempotente e não vazamento de resultados futuros em todas as RPCs.
- [ ] Conferir grants/RLS, advisors e regressões; somente depois promover draft a migration pelo fluxo de implantação.

## Checklist de liberação
- [x] Catálogo e histórico consultados somente leitura; matriz nominal e guardas de compatibilidade.
- [x] Cliente protege identidade dos atletas e preserva fallback de servidor antigo.
- [x] Draft SQL alternativo preparado; sem alterações às 26 peças SQL anteriores.
- [ ] Reconciliação integral de efeitos e migrations, staging, SQL executado e duas contas. Apenas um projeto ativo acessível; nenhum PostgreSQL local instalado.
- [ ] Homologação física e APK assinado, atualização de saves, segurança/ativos e aprovação final.
- [ ] V97 complementar Online; manter P0 bloqueado.
- [x] Bundle, sintaxe e 39/39 scripts JavaScript aprovados. Teste de identidade em VM e marcadores SQL; não substitui PostgreSQL, integração real ou Android.
