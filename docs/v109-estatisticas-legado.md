# V109 / Rev46 — Estatísticas e legado compartilhados

Base V108 integral, 184 hashes verificados. Fonte candidata local 8.15.9 Beta. Publicação bloqueada.

- `legacyMetrics109`, `legacySection109`, `legacyAction109`, `statRankingSection109` e `statLeadersSection109`: seções comuns de indicadores, rankings e líderes. Preservados critérios de elegibilidade e consultas autorizadas por rodada.
- `trophyView109`: estrutura de sala de troféus, filtros e histórico. Carreira usa conquistas pessoais salvas; Online usa estado desconhecido explícito (—), não zero.
- `historyView109`: mesma tabela de resultados e campeões, mantendo exportação/importação local. `onlineHistory109` filtra temporada, clube, rodada encerrada, placar confirmado e remove duplicatas. Acesso no menu Histórico nos dois modos.
- Perfil e Gazeta reutilizam os modelos e renderizadores existentes V91; atalhos de histórico e conquistas comuns. Premiação anual da Carreira preservada; Online apresenta indisponibilidade explícita.
- Sem alteração de economia, motor, saves, licenças, atualizador, SQL ou produção. Não confundir interface comum com dados ou capacidades equivalentes.
- Limites: notas médias anuais, identidade histórica de atletas, histórico completo, contratos, títulos e premiações oficiais Online ainda dependem de servidor. Sem teste físico, sem execução SQL, sem duas contas reais.
- Próxima etapa: V110, auditoria final e consolidação acumulada V103→V110. Não fazer push ou publicar até autorização.
