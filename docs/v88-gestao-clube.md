# V88 / Rev25 — 8.13.8 Gestão do Clube Beta (candidata parcial)

V87 Rev24 liberada pelo proprietário para continuidade sem testes físicos; pendências não encerradas. Base publicada V85, candidatas V86 e V87 preservadas. Sem commit, publicação ou implantação.

## Entrega
- Mercado Online: abas Propostas, Buscar jogador, Vender e Histórico (abre consulta existente). Busca por nome sem distinção de acento ou caixa, todos os clubes ou clube específico, posição e idade, 30 registros por página incremental; lendas no setor de busca. Estado reiniciado ao mudar conta, liga ou clube. Mantidas operações autorizadas de propostas e compra da IA. Vender lista elenco e encaminha a propostas recebidas; anúncio e venda imediata não suportados, sem ação fictícia. Mercado Carreira preservado.
- Extrato detalhado: renderizador comum `clubLedger88` para Carreira e Online, até 100 registros, receitas/despesas/resultado, data, operação e saldo. Saldo inicial excluído de receitas; valores ausentes não estimados. Indicadores de período mais amplo na Carreira preservados. Nenhuma regra de economia alterada.
- Estádio Online: capacidade atual informada pelo servidor, aumento sobre a base de 25.000 lugares definida nas migrações, capacidade prevista em obra, preço de ingresso, limite e custo existentes. Ações desabilitadas quando gestão bloqueada/pausada. Acesso ao extrato confirmado; não calcular ocupação ou público médio com dados inexistentes. Planos de obra e ingresso de R$15 ainda dependem de suporte do servidor. Carreira preservada.
- Notificações: renderizador comum `clubNotices88`, filtros todas/não lidas/lidas, contadores, marcar uma/todas, abrir setor com operações existentes, atualização Online. Estado separado por conta/liga ou objeto de carreira. Patrocínios e resumo diário mantidos; nenhuma nova RPC nem mudança de frequência de consultas.

## Checklist
- [x] Mercado, busca, navegação e separação de conta/liga; venda por propostas existentes.
- [x] Extrato e notificações compartilhados; indicadores de estádio possíveis com dados existentes.
- [x] Bundle e --check, sintaxe JavaScript, 31/31 scripts JS, teste de escudos simulado. Teste V88 cobre funções e renderização textual; teste V70 atualizado para conferir ações no componente compartilhado.
- [ ] Anúncio/venda imediata Online, planos de ampliação adicionais, ingresso R$15, histórico completo de ocupação/bilheteria/investimento e paridade de indicadores financeiros. Exigem contrato e homologação de servidor.
- [ ] Pendências V86/V87: banco de reservas e cancelamento (SQL rascunho não aplicado), moral, entrosamento, preparação coletiva, rodízio automático; testes físicos e duas contas.
- [ ] Homologação visual Android, integração com duas contas, APK assinado, aprovação V88 e publicação final. Não avançar V89 sem autorização.
