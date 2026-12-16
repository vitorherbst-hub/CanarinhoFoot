# V89 / Rev26 — 8.13.9 Gestão de Partidas Beta (candidata parcial)

V88 Rev25 autorizada para continuidade; não equivale à homologação. Base publicada arquivada V85. Sem commit, publicação, alteração de migrações ou implantação no banco.

## Entrega em código
- Online: alternância Partida/Rodada, botão Meu jogo e seleção dos confrontos da rodada. Narração por filtros Todos/Gols/Cartões/Lesões e trocas. Estado separado por conta, liga, clube, temporada e rodada. Apenas eventos com minuto já alcançado, clube e confronto válidos entram no placar, narração e melhores momentos; sem ampliar polling. Tipos desconhecidos não são rotulados como expulsão. Relógio compartilhado permanece independente da interface.
- Gestão ao vivo: consulta da escalação existente; aviso explícito de que substituição manual e alterações táticas ao vivo não existem no motor Online atual. Não disponibilizar botões que não surtam efeito. Carreira conserva seus comandos de partida, rodízio, trocas e pênaltis.
- Pós-jogo: selecionar resultados da última temporada/rodada realmente concluída e abrir a súmula de qualquer confronto ali exibido. Consulta por temporada, rodada e mandante; uma única solicitação calendar87, bloqueio durante carregamento, descarte de respostas quando a conta/liga/rodada muda. Corrigida a concorrência na abertura da súmula da última partida própria.
- Informações financeiras pós-jogo: público e bilheteria bruta do mandante somente quando registrados; acesso ao extrato, sem inventar resultado líquido por partida. Súmula comum distingue substituições não registradas de lista vazia. Não alterar estatísticas, probabilidades, saves ou regras financeiras.

## Dependência do servidor — projeto técnico histórico (superado pela decisão V90)
**Atenção:** o proprietário dispensou motor incremental, gestão manual ao vivo e escolha de cobradores durante a transmissão. Conservar simulação prévia; banco automático e preparação prévia continuam pendentes. Consultar BASE_MESTRE.md e v90-estatisticas.md.
O código de simulate_due() gera eventos antecipadamente para toda a rodada, em conjunto com generate_medical92(), e os apresenta progressivamente pelo relógio. Alterar apenas t.lineup ou t.tactic após o início não altera legitimamente os eventos já calculados. Assim, a migração necessária não foi criada nem aplicada nesta revisão. A arquitetura abaixo é proposta, não funcionalidade entregue.
1. Definir versão do motor por liga/temporada; manter rodadas antigas no motor legado. Migrar somente em janela sem rodada ativa, com backup e rollback. Preservar histórico, resultados, reservas V87 e permissões.
2. Processar o jogo incrementalmente no servidor, com estado por partida/minuto, escalações iniciais e atuais, banco confirmado, alterações táticas, cartões, lesões e eventos imutáveis já publicados. Processar somente minutos autorizados pelo relógio do servidor; recuperação após interrupção sem duplicar gols, receitas, XP ou punições. Não devolver eventos futuros ao cliente.
3. Comandos manuais autenticados e idempotentes: verificar proprietário/participação na liga, clube, temporada, rodada e partida ativa; verificar versão do estado e minuto sob bloqueio transacional. Aplicar somente a partir do próximo minuto não processado. Trocas exigem atleta em campo, reserva convocado e elegível, não utilizado/expulso, cinco trocas e três janelas (intervalo não consome janela). Lesão e substituição manual devem consumir o mesmo limite. Rejeitar conflitos e confirmar estado persistido. Táticas apenas opções que afetem de fato o motor. Nenhuma pausa do relógio comum pelo cliente.
4. Pênaltis: separar cobrança dentro do jogo e disputa eliminatória; esta última depende também das competições futuras. Escolha, especialização, prazo e fallback devem ser decididos e persistidos no servidor; nunca derivar desfecho de animação. Preservar lógica da Carreira e limites de melhores momentos existentes.
5. Homologar SQL/contratos numa instância isolada, com duas contas, concorrência de comandos, relógio, queda/reconexão, permissões e liquidação única. Comparar integridade de resultados e distribuição de gols/cartões/lesões com a referência V85. Validar APK e interface antes de habilitar capacidade por liga. Não publicar o motor novo como pronto sem esses testes.

## Checklist
- [x] Alterações de interface e consulta, proteção de eventos futuros, pós-jogo e súmula.
- [x] Bundle, --check, sintaxe JS, 32/32 scripts JS, teste de escudos simulado. Teste V89 usa VM e respostas simuladas, não servidor real.
- [x] Migrações e rascunhos SQL anteriores preservados byte a byte.
- [ ] Motor incremental, substituições manuais, táticas durante o jogo, utilização efetiva do banco e pênaltis Online. V87 SQL rascunho não aplicado; validar primeiro.
- [ ] Equivalência visual integral da partida (campo, indicadores e escalações ao vivo com dados reais), tipos de lances reais, resultado financeiro líquido por partida Online.
- [ ] Pendências V86–V88 (reservas/cancelamento, moral, entrosamento, rodízio automático, venda imediata, indicadores/planos de estádio, paridade financeira).
- [ ] Android físico, integração duas contas, APK assinado, aprovação V89 e publicação final. Não iniciar V90 sem autorização do proprietário.
