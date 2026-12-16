# V107 / Rev44 — Contrato esportivo compartilhado

## Escopo realizado
- Fonte canônica `game-src/sport-rules.json`; gerar com `python3 scripts/build_sport_rules.py` e conferir com `--check`. O módulo JS registrado no manifest é gerado, não editar manualmente. O HTML deve ser regenerado com build_game.py.
- Carreira: probabilidade de posse, criação de chance, chute no alvo, conversão, penalidade por ataque, multiplicador de pressão final, probabilidade dos melhores momentos, lesões (risco e gravidade), desgaste/recuperação, disciplina e limites de substituição passam a usar as funções/parâmetros comuns. Mantidas as fórmulas, a ordem de sorteios e os limites da V106.
- Online: fórmulas de referência de lesão e disciplina e parâmetros físicos alinhados aos SQL arquivados V74/V81/V90. O gerador produz `supabase/drafts/v107/sport_rules_reference.sql` com funções de sessão pg_temp para comparação futura. **Não é migração e não foi executada**. O JS da fórmula legada de placar Online é usado somente em testes; o app não calcula resultados oficiais Online.
- Sem alteração de saves, de atualizador, do motor SQL em produção ou de cron. Nenhuma publicação intermediária.

## Matriz técnica de diferenças
| Regra | Carreira | Online (migrações arquivadas) | Situação |
|---|---|---|---|
| Amarelo/vermelho | limiares .010288/.000168, gates .1225/.25 e filtro progressivo | mesmos parâmetros nas migrações V81 | contrato comum; execução distinta; ordem de sorteios pode diferir |
| Lesão | risco por minuto, cap .00405, até dois incidentes, severidade V74 | mesmos parâmetros, seleção por peso e cálculo SQL | contrato comum, referência SQL não executada |
| Desgaste | bandas etárias, perda a cada 5 min e recuperação local | mesmas bandas, minutos reais e recuperação no settlement | parâmetros comuns; arredondamento/momento de aplicação distintos |
| Gols | chances minuto a minuto, ataque/defesa/goleiro | 6 sorteios por clube, força agregada e postura, eventos pré-calculados | algoritmos diferentes: não equivalentes |
| Substituições | até 5, 3 janelas, intervalo fora da janela | automáticas no servidor quando suportadas | parâmetros alinhados; gestão ao vivo intencionalmente distinta |
| Pênaltis | seleção manual e resolução local | copas e disputa dependentes de expansão autoritativa | pendente |
| XP e notas | evolução com minutos, gols, notas e potencial | rotinas SQL próprias, XP convertido para exibição | não unificado integralmente |

## Evidência e próximo passo
Teste de 1.322 combinações dos parâmetros contra fórmulas legadas independentes, incluindo limites, perfis de risco, posições, idade, condições de cartões e fórmula de placar Online; análise estática de SQL arquivado. Não comprova execução SQL, equivalência de resultados estocásticos ou estado atual da produção. Sem PostgreSQL local nem validação real de duas contas. Para migrar o motor Online futuramente, reproduzir simulação Carreira no servidor com RNG controlado, validar transições, ordenação, escalação/lesão, liquidação, idempotência, custo e segurança; não aplicar sem revisão/autorização específica. V108 deve seguir o cronograma e manter as lacunas documentadas.
