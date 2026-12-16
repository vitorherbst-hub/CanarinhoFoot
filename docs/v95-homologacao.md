# V95 / Rev32 — 8.14.5 Homologação Beta
V94 liberada para continuidade. Última versão do ciclo de preparação, não homologação integral nem autorização para publicar. GitHub feature/canarinho-5.0 ainda apresenta versionCode 85 (consulta de app/build.gradle). Sem commit, release ou alterações no banco. Base arquivada V85 commit 683caefbfc92eaf0692c18e5abb6f0fdf1fdaee7.

## Alterações efetivas
- Código de versão 95, cabeçalho, testes e nomes do workflow coerentes. Trava adicional do job publish: exige variável de repositório CANARINHO_V95_RELEASE_APPROVED=true além de branch correta e acionamento manual publish=true. Não configurar a variável até liberar o conjunto. Não remover o cofre de assinatura, não alterar segredo mestre.
- Aviso MIT integral do Gandula incorporado ao APK como asset gandula_license.txt. Fonte https://github.com/felipedbene/gandula/blob/main/LICENSE, blob 23ab74676b21d85caee4fbed9d5502d52fb03ef9, verificado em 16/12/2026. Crédito e código adaptado preservados; independência técnica não demonstrada. Revisar licenças dos dados Cartola e direitos dos escudos antes de distribuir comercialmente.
- Reconciliados estados históricos de continuidade no plano. Teste adicional de consistência do release e licença. Sem mudar motor, regras de simulação, saves, RPCs ou SQL nesta revisão.

## Evidências locais e limites
- 151/151 hashes Git da V94 conferidos. 26 arquivos SQL preservados. Bundle regenerado e verificado, sintaxe JS e 38/38 scripts JS aprovados (inclui novo teste da V95). Teste simulado de escudos, manifesto assinado de teste e cofre de teste aprovados. Não é assinatura real ou build Android.
- Benchmark VM determinístico V85 x V95, 24 etapas: snapshots idênticos, 48 gravações em ambos; média da função finish 55,02 ms x 51,48 ms, tempo total 4753,68 x 4778,82 ms. Uma execução local não comprova ganho de desempenho ou memória em Android. Teste sintético da IA cobre 100 temporadas/3800 rodadas, não temporadas completas do jogo.
- Chromium local iniciou, mas navegação de teste falhou ERR_BLOCKED_BY_ADMINISTRATOR. Interface física, build/assinatura APK, memória real e integração com duas contas não homologados. Testes de save e conflitos são simulados, não recuperação de backups reais. Não houve revisão humana exaustiva linha a linha.

## Auditoria Supabase somente leitura (16/12/2026)
- Projeto Canarinho Foot Manager, ativo. 26 migrações registradas no servidor; 22 migrations locais + 3 drafts + 1 teste SQL. Os conjuntos não são equivalentes: históricos e timestamps diferentes; por exemplo v63 calendar/discipline e reparo de economia, separate_career_autosaves e career_ai_development93_targeted_catchup no servidor. Antes de implantar, reconciliar definições efetivas e histórico em ambiente isolado; não reaplicar todo o diretório em produção.
- Metadados: canarinho_mp 4/4 e canarinho_online 27/27 tabelas com RLS, zero grants diretos SELECT/INSERT/UPDATE/DELETE a anon/authenticated nessas tabelas. 31 avisos INFO RLS sem policy consistentes com acesso mediado por RPCs; não adicionar políticas permissivas só para silenciar. RPC canarinho_multiplayer e APIs internas consultadas não executáveis por anon, executáveis por authenticated conforme metadados; isso não comprova isolamento entre duas contas. Validar auth.uid(), participação na liga e autorização por clube em todas as ações, incluindo saves.
- Advisor: 1 WARN proteção de senhas vazadas desativada; avaliar habilitação conforme plano/configuração. 9 INFO chaves estrangeiras sem índice; medir consultas antes de indexar. Nenhuma correção aplicada no banco.
- Definição efetiva de canarinho_online.api filtra eventos live por minuto do relógio servidor. Wrapper público canarinho_multiplayer menciona calendar87/calendar_report87; função calendar_report87 existe. Validar contrato e sigilo de placares/detalhes em todos endpoints, não apenas interface. API principal não contém marcadores roster87/cancel_train87; V87 ainda é draft, não habilitar sem testes. Confirmar definição de wrapper/rotas antes de promover. Nenhuma consulta a dados pessoais ou mutação executada.

## Pendências consolidadas e ordem recomendada
| Prioridade | Revisões | Requisito e critério de liberação |
|---|---|---|
| P0 | V86-V87 | Duas contas isoladas: titulares, bloqueio, treino contextual, confirmação, cancelamento, banco e substituição médica; reconciliar SQL, aplicar draft somente em staging, validar concorrência, venda e treino. |
| P0 | V89-V95 | Testar RPCs e saves por conta/liga, sigilo dos eventos futuros, relógio, reconexão, idempotência, autorização; backup e rollback do banco antes de qualquer implantação. |
| P0 | V95 | APK debug e assinado, certificado anterior, manifesto, hash, instalação limpa e atualização de V85 preservando saves, offline/online, falhas de rede e fronteira de atualização; teste visual viewport pequeno e aparelho. |
| P0 | V95 | Revisar licença de dados e ativos, distribuição e autorização final do proprietário; só então liberar a trava de publicação. |
| P1 | V86-V87 | Improvisação, moral, entrosamento, preparação coletiva, rodízio automático e paridade de duração de treino. |
| P1 | V88 | Anúncio/venda imediata, planos de estádio, ingresso R$15, público/ocupação, investimento e paridade de extratos. |
| P1 | V89-V90 | Banco automático efetivo, tipos de lances reais, pós-jogo financeiro, ranking anual por ID estável, premiação e galeria Online. |
| P1 | V91 | Histórico profissional, prestígio, torcida, diretoria, metas, propostas e troféus Online. |
| P2 | V92-V93 | Série B, estaduais, Copa do Brasil, acessos/rebaixamentos, Libertadores, Sul-Americana, Intercontinental e pênaltis calculados previamente pelo servidor. |
| P2 | V94 | Europa jogável na Carreira; Europa, Champions, seleções e Copa do Mundo Online. |

P0 bloqueia publicação segura. P1/P2 são lacunas de escopo: ou implementar/homologar, ou obter aprovação explícita para adiar e apresentar versão parcial sem prometer paridade integral. Não reduzir a funcionalidade existente.

## Diferença deliberada, não pendência
Online: treinador prepara antes do fechamento; servidor calcula antes da transmissão, treinador apenas assiste. Não criar motor incremental, pausas, trocas manuais, alterações táticas ou escolha manual de pênaltis ao vivo. Substituições automáticas com banco e preparação prévia continuam requisitos. Carreira preserva intervenção ao vivo.

## Plano de liberação
1. Congelar candidato e verificar manifesto/patch. Reconciliar e respaldar banco sem exportar dados privados no PDF; criar ambiente isolado.
2. Homologar reservas/cancelamento e contratos de servidor, testes de duas contas e regressão. Tratar alertas conforme avaliação.
3. Validar APK/assinatura e atualização de versão anterior em aparelho, saves, memória, fluxo de treino, escalação e transmissão. Documentar resultados reais.
4. Decidir escopo das lacunas P1/P2. Aprovação final explícita. Somente então commit revisado na branch de desenvolvimento, build CI e release manual com trava autorizada. Validar release e APK antes de anunciar.

Status: candidata bloqueada. Preparação de 10/10 revisões; homologação final NÃO concluída.
