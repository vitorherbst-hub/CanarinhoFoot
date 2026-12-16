# V87 / Rev24 — 8.13.7 Gestão de Elenco Beta (candidata parcial)

V86 Rev23 liberada pelo proprietário para continuar o ciclo, não para publicar. Base V85 commit 683caefbfc92eaf0692c18e5abb6f0fdf1fdaee7, candidata V86 preservada. Não houve commit nem implantação.

## Entrega candidata
- Lista compartilhada permite marcar até 12 reservas Online somente se o servidor retornar `league.roster87=true`. Banco validado, sem duplicidade, titular ou jogador indisponível; confirmação junto à escalação e reconferência pela resposta do servidor. Banco vazio explícito é diferente de ausência de configuração. Rascunho SQL em `supabase/drafts/v87/roster87.sql`: persistência por liga/clube/temporada/rodada com UUID de atleta, RLS e acesso revogado; restrição de reservas em substituições médicas automáticas. Clientes antigos continuam com o fluxo anterior e, ao salvar escalação sem banco, removem a configuração da rodada.
- Sugestões de titulares: melhor equipe disponível (habilidade x físico) ou poupar cansados (prioriza físico), respeitando formação e disponibilidade. São sugestões explícitas a confirmar, não rodízio automático de calendário.
- Interromper treino individual: mesmo princípio da Carreira (sem bônus e sem reembolso). Rascunho SQL usa autenticação, clube, rodada, bloqueio e treino ativo; notificação específica. Corrida com término já ocorrido deve ser homologada. Botão indisponível no servidor antigo.
- Carreira conserva o fluxo anterior; lista comum revisada. Não alteradas migrações existentes, probabilidades ou produção. SQL novo permanece rascunho, não aplicado.

## Checklist
- [x] Código cliente e rascunho SQL para banco de reservas e cancelamento.
- [x] Sugestão manual de rodízio, filtro de disponibilidade e limite de banco.
- [x] Bundle, sintaxe JS, 30/30 scripts JS; teste V87 cobre comportamento cliente e marcadores SQL (não execução SQL).
- [ ] Homologar SQL numa instância isolada com duas contas; conferir âncoras, permissão, integridade, venda de atleta, treino, confirmação, bloqueio e substituição médica; só depois promover a migração.
- [ ] Moral, entrosamento e preparação coletiva autoritativos, rodízio automático por calendário e equivalência integral de treinos; pênaltis dependem do motor da V89. Não simular dados ou efeitos no cliente. Definir e validar impacto no motor antes de habilitar.
- [ ] Android físico, assinatura APK, teste real de duas contas e aprovação V87. Não iniciar V88 sem autorização. Sem publicação no GitHub.
