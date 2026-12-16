# V111 / Revisão 48 — 8.16.1 Beta (candidata)
16/12/2026 • versionCode 111 • NÃO PUBLICADA

## Base recuperada
V110 Rev47: 188 arquivos conferidos com manifesto SHA-256. ZIP original: 36a0c5fc49a2c6960a3535288aadd841edd00ca7ecbbb16eab615dd253f5a1ba. Release v110 e HEAD release/v110 confirmados no GitHub: 6ba0c412f3781235e9c70a3c92ab4486f0f6953b. Pasta V111: https://drive.google.com/drive/folders/1xwJ9yswE7BvgMzagFiwv8OjrqShOQrsn. Repositório: https://github.com/vitorherbst-hub/CanarinhoFoot.

## Regra permanente
UM JOGO. UM CÓDIGO PRINCIPAL. DUAS MODALIDADES. Carreira é o padrão visual obrigatório. Mesmos componentes, tema e navegação. Online conserva autoridade e ações do servidor. Não alterar economia, motor esportivo, licenças, saves e autenticação. Nenhum SQL em produção, nenhum serviço contratado, nenhuma publicação automática.

## Implementação
- Shell `.game-shell111` e setor `.game-sector111` comuns; classes aplicadas à Carreira e ao corpo do Online. `.game-viewport111` é apenas o suporte do diálogo de tela inteira. Abertura, lobby, conta, avisos, fechamento e ações específicas permanecem sob controle Online; não remover o diálogo sem revisar seu ciclo de vida.
- Tema escuro da Carreira, cartões, seletores, tipografia, campo, indicadores, menu Mais, aba ativa e CTA amarelo compartilhados. Regras antigas do diálogo isoladas para não sobrescrever o jogo. O cabeçalho externo Online preserva seus controles específicos de sair e atualizar.
- `uiMeasureDock111` centraliza reserva dinâmica da área inferior e observação de altura; Carreira e Online usam a mesma função. Rolagem e largura ajustadas no host.
- Android API 30+: tratamento nativo das barras, recorte e teclado com WindowInsets no FrameLayout que contém WebView. APIs anteriores mantêm comportamento anterior. Ajuste ainda não compilado no SDK nem testado em aparelho.
- Fonte editada em `game-src/parts`; HTML regenerado, não edição isolada do artefato. Versão atualizada. CI mantém verificações de integridade/assinatura e exige workflow_dispatch com publish explicitamente habilitado para publicação. Push de branch poderá compilar debug sem publicar, após autorização do proprietário.

## Evidências e limites
52 scripts JS passaram; build do jogo e regras esportivas, sintaxe JS, testes auxiliares de escudos, continuidade, feed, cofre e APK stream passaram. Teste Chromium com componentes e CSS reais, dados equivalentes simulados, ícones reais e sem servidor: 14 componentes × 3 viewports (375×834, 834×375, 1024×768) × 2 estados (editável e bloqueado); 15 propriedades e largura/altura; tolerância dimensional de 1 px CSS; nenhuma diferença nesses componentes. Conferidos ausência de overflow horizontal, fim de conteúdo livre do dock, aba ativa, posição do dock e estado disabled. Imagens são capturas do fixture, não APK real. O cabeçalho do host não é idêntico por preservar controles de modalidade. A aplicação global do tema às telas irmãs está implementada na estrutura compartilhada, mas a comparação visual individual dessas telas, fluxos completos, autenticação, partidas reais Online, teclado e recortes físicos não foi validada. Não declarar paridade integral. Nenhum APK assinado gerado ou publicado; sem ambiente Android SDK nesta sessão. A V110 continua publicada.

## Retomar
Extrair ZIP integral desta candidata; conferir manifesto JSON e SHA-256. Editar `game-src/parts` e regenerar com `python3 scripts/build_game.py`; rodar `--check`, `python3 scripts/build_sport_rules.py --check`, todos `scripts/test_*.js`, testes auxiliares e `python3 scripts/test_visual_parity111.py` (Python Playwright e Chromium, variável CHROMIUM se necessário). Comparar telas restantes e revisar fluxo do diálogo, safe areas e teclado em APK debug antes de aprovar release. Manter a publicação bloqueada até decisão expressa do proprietário. Não retroceder à V110 para futuras mudanças sem necessidade. Relatório de testes, comparação visual, patch e manifesto acompanham o ZIP.

---

# Histórico preservado até V110

# RETOMAR AQUI — CANARINHO FOOT MANAGER
V110 / Revisão 47 / 8.16.0 Beta — pacote acumulado | 16/12/2026

## Estado atual e próxima ação (prevalece sobre o histórico)
Base publicada verificada no início da revisão: V103 (commit 9ba4aefbf0a61f036b55dbff597b2af0c11b7a0d). V104–V110 são acumuladas no ZIP integral da V110, sem publicações intermediárias. A V110 é a candidata de encerramento deste ciclo; confirmar branch release/v110, HEAD, execução de CI, release assinada e manifesto antes de declarar publicação. Não iniciar novas alterações a partir de versão anterior ao ZIP mais recente. Nenhum SQL executado em produção. Nenhum serviço adicional contratado.

Pasta oficial: https://drive.google.com/drive/folders/1NYlM7TVDSaKanbKmZywMSJzGXiz00V3N. Repositório: https://github.com/vitorherbst-hub/CanarinhoFoot. ZIP integral, manifesto SHA-256, patch acumulado V103→V110, PDF com código legível + ZIP interno, Markdown, RETOMAR_AQUI e testes devem estar na pasta V110 Rev47: https://drive.google.com/drive/folders/1JkJjni2zy8uFfhFWsDp6jd6InlU8f94u.

## Diretriz permanente
UM JOGO, UM CÓDIGO PRINCIPAL, DUAS MODALIDADES. Carreira é referência visual e funcional. Interface e regras comuns; adaptadores mantêm dados, ações e autoridade do servidor. Online: rodada diária e transmissão somente para assistir; Carreira: avanço livre e gestão ao vivo. Não inventar capacidades do servidor. Preservar saves, assinatura, feed e licenças. Não contratar serviços pagos. Homologação manual dispensada pelo proprietário; verificações automáticas e integridade obrigatórias. Nunca aplicar SQL em produção sem autorização e validação específicas.

## Encerramento do cronograma
V102 interface; V103 painel; V104 elenco e táticas; V105 treino; V106 mercado/economia; V107 contrato esportivo; V108 competições; V109 estatísticas e legado; V110 auditoria e consolidação. Removida a cadeia de renderizadores de menu legados substituída pela V102. Adaptadores e ações preservados. Não remover funções esportivas redefinidas sem rastrear dependências. O cronograma de migração de interface foi percorrido, NÃO significa paridade integral.

## Matriz de diferenças e pendências
| Área | Compartilhado | Lacunas/diferenças |
|---|---|---|
| Interface | Cabeçalho, dock, menu, painel, campo, elenco e táticas, treino, mercado, estádio, finanças, competições, rankings, histórico e troféus | Shell Online ainda é dialog; estilos e telas específicas ainda requerem verificação física |
| Partidas | Contrato de parâmetros V107 e fórmulas extraídas da Carreira | Motor Online usa algoritmo distinto; SQL de referência não implantado. Não afirmar equivalência |
| Treinos e economia | Apresentação e modelos | Valores, duração, permissões, XP autoritativo, operações dependem do servidor; pênaltis e coletivos limitados |
| Competições | Consulta e layout | Online somente Brasileirão; copas, Europa, seleções e acessos dependem do servidor |
| Histórico/premiações | Componentes e registros confirmados | Títulos pessoais, notas anuais e prêmios Online ainda indisponíveis |
| Persistência e segurança | APK e protocolo de atualização | Carreira local, Online servidor; testes físicos e duas contas não realizados |

## Próximo passo
Conferir publicação V110 e testar no aparelho os dois modos, em especial menu, elenco, Táticas, treino, mercado, tabela, histórico e preservação das carreiras. Se houver regressão, partir do ZIP V110 e corrigir em V111. Priorizar lacunas reais de servidor com plano separado, sem serviços pagos. Se mudar de chat, ler este checkpoint, manifesto e BASE_MESTRE, verificar GitHub e restaurar a última revisão local. Nunca depender do histórico da conversa.

---
# Histórico técnico das revisões anteriores (não prevalece sobre o estado V110)
# RETOMAR AQUI — CANARINHO FOOT MANAGER
V109 / Revisão 46 / 8.15.9 Beta — candidato LOCAL (não publicado) | 16/12/2026

## Estado e política atual (prevalece sobre documentos anteriores)
Última release remota confirmada nesta revisão: V103 / Rev40 / 8.15.3 Beta (https://github.com/vitorherbst-hub/CanarinhoFoot/releases/tag/v103), commit-base `9ba4aefbf0a61f036b55dbff597b2af0c11b7a0d`. A V109 foi desenvolvida a partir do ZIP integral da V108, validado com os 184 hashes SHA-256 do manifesto. A V109 é candidata LOCAL, sem commit remoto, APK oficial ou release. Fonte reproduzível: ZIP integral arquivado no Drive.

DECISÃO DO PROPRIETÁRIO: desenvolver e compactar TODAS as revisões restantes da unificação localmente (V104 a V110). Não fazer push, criar release, disparar build remoto nem publicar atualizações individuais. Ao concluir o ciclo, consolidar as mudanças em uma única entrega ao GitHub e publicar uma única atualização após autorização. A publicação está explicitamente bloqueada no workflow candidato. Manter a V103 disponível durante o ciclo. Nenhum serviço pago; nenhuma alteração no Supabase de produção.

Pasta oficial: https://drive.google.com/drive/folders/1NYlM7TVDSaKanbKmZywMSJzGXiz00V3N (Drive pessoal). Pasta atual V109 Rev46: https://drive.google.com/drive/folders/1IB6N6d-3uZ88b13kntVKmovsQC8Nec6P. Pasta anterior V108 Rev45: https://drive.google.com/drive/folders/1kLxsrYCNONHA8LXFLyvf7p0yJKRmT30N. GitHub: https://github.com/vitorherbst-hub/CanarinhoFoot (somente referência remota nesta fase).

## Regra permanente
UM JOGO, UM CÓDIGO PRINCIPAL, DUAS MODALIDADES. Carreira é referência de layout e jogabilidade. Compartilhar componentes, telas, contratos de dados e regras, separando controladores/adaptadores. Online: rodada diária, servidor autoritativo, transmissão somente para assistir. Carreira: avanço livre, gestão ao vivo. Não inventar dados nem operações que o servidor não suporta. Preservar saves, licenças, certificados, versão crescente e mecanismo de atualização. Homologação manual dispensada, preservar testes automáticos e registrar limites reais.

## Roteiro obrigatório
- V102 / Rev39 — cabeçalho, menus, navegação inferior e campo tático compartilhados (publicada).
- V103 / Rev40 — painel inicial, indicadores, compromisso, notícias, classificação e atalhos compartilhados (publicada).
- V104 / Rev41 — elenco, escalação, campo clicável, controles de formação/postura, lista e estado do banco compartilhados; adaptadores preservam ações e permissões, sem alteração do motor ou SQL. Candidato local. Recursos adicionais exclusivos da Carreira (identidade tática, química, rodízio, gestão ao vivo e aposentadoria) preservados; não prometer equivalência de capacidades do servidor. 
- V105 / Rev42 — catálogo, apresentação de programas, seleção/custo/bloqueio, progresso XP, previsão de ganho, treinos ativos e cancelamento compartilhados. Candidato local. Valores e durações por modalidade preservados; pênaltis Online indisponível, coletivos/moral dependem das capacidades do servidor. Evolução Online continua autoritativa; XP exibido é conversão/estimativa. 
- V106 / Rev43 — componentes compartilhados de mercado (abas, cabeçalho, busca, filtros, cards de atletas), histórico de transferências, estádio (resumo, ingresso, ampliação e histórico), indicadores de finanças e patrocínios. Candidato local. Mantidos preços, janelas, ações, regras econômicas e permissões de cada modalidade; patrocínios/extrato já eram compartilhados. Propostas e venda continuam com ações específicas; dados Online ausentes aparecem como indisponíveis. Próxima etapa V107: regras do motor esportivo. Não alterar probabilidades nem servidor por inferência; comparar regras e registrar divergências, extrair núcleo comum com adaptadores e testes, sem prometer paridade total antes de homologação.
- V107 / Rev44 — candidato local. Contrato canônico game-src/sport-rules.json e gerador scripts/build_sport_rules.py centralizam parâmetros de disciplina, lesões, físico, substituições e chances de gol. Carreira usa funções geradas; cálculo de probabilidade dos melhores momentos usa a mesma fórmula do chute. SQL de referência em supabase/drafts/v107/ (pg_temp, não implantado), com comparação estática das migrações arquivadas e fixtures Node. Simulação de placares Online permanece distinta (seis tentativas versus minuto a minuto); não há paridade integral nem validação PostgreSQL. Próxima revisão V108: competições, calendário, fases e classificação.
- V108 / Rev45 — candidato local: renderizador de classificação comum (liga Carreira, liga Online e grupos), lista de fases, calendário e navegação compartilhados. Adaptadores mantêm ordenação, vagas, campos e ações reais. Proteção de placar, pênaltis e súmula de rodadas Online não concluídas, com mesma regra de visibilidade da Tabela; consulta por conta/liga/temporada/rodada. Nenhuma nova competição Online ou mudança de calendário esportivo no servidor. Próxima etapa V109: estatísticas, histórico, técnico, gazeta, troféus e premiações; não inventar estatísticas, títulos ou capacidades ausentes.
- V109 / Rev46 — candidato local. Seções de ranking, líderes, métricas e atalhos, perfil/Gazeta já comuns, sala de troféus e histórico de resultados com renderizadores compartilhados. Novo Histórico Online consulta apenas resultados confirmados do próprio clube na temporada atual e janela carregada. Preservados títulos, filtros, galeria anual e prêmios da Carreira; Online indica registros oficiais ausentes (não zero títulos), sem fabricar premiações, notas anuais ou histórico pessoal. Nenhum SQL alterado. Próxima etapa V110: auditoria e consolidação do pacote acumulado, análise de duplicidades e das lacunas reais do servidor, sem publicação antes da autorização.
- V110 / Rev47 — auditoria final e remoção de duplicidades substituídas, regressões, matriz de diferenças intencionais. Preparar um pacote acumulado V103→V110 e somente então enviar/publicar após autorização do proprietário.

## Procedimento para cada versão local
1. Recuperar o ZIP da última revisão LOCAL do Drive, não reconstruir a partir da última release remota (a partir da V104 estarão defasadas). Ler este arquivo, BASE_MESTRE e manifesto, comparar hashes.
2. Editar os fragmentos de game-src/parts; verificar regras com python3 scripts/build_sport_rules.py --check (se alterar contrato, regenerar primeiro); regenerar index.html com python3 scripts/build_game.py; executar --check, sintaxe JS, todos os scripts/test_*.js e testes auxiliares. Não alterar saves, produção, atualizador ou probabilidades durante a migração visual.
3. Incrementar versionCode/versionName/cabeçalho e registrar escopo e limites; manter publicação BLOQUEADA e não criar branch/commit remoto. Salvar ZIP integral, manifesto SHA-256, patch incremental, Documento Mestre PDF com código legível + ZIP interno, Markdown e RETOMAR_AQUI na nova pasta Drive. O ZIP é a referência reproduzível; o PDF tem quebras visuais. Conferir uploads e hashes.
4. No final V110, comparar a fonte acumulada com a release V103 (ou a release real vigente, se mudou), gerar patch acumulado, preparar build/assinatura de continuidade e obter autorização para o único envio/publicação. Não sobrescrever mudanças remotas inesperadas. Registrar resultado real.

## Retomar em outro chat
"Continue a unificação do Canarinho Foot Manager a partir do ZIP da última revisão LOCAL na pasta oficial do Drive, lendo RETOMAR_AQUI e o Documento Mestre. Siga o cronograma até V110, sem subir cada versão no GitHub. Um jogo, um código principal, duas modalidades. Não contrate serviços pagos."


---
## Histórico técnico preservado
# RETOMAR AQUI — CANARINHO FOOT MANAGER
V108 / Revisão 45 / 8.15.8 Beta — candidato LOCAL (não publicado) | 16/12/2026

## Estado e política atual (prevalece sobre documentos anteriores)
Última release remota confirmada nesta revisão: V103 / Rev40 / 8.15.3 Beta (https://github.com/vitorherbst-hub/CanarinhoFoot/releases/tag/v103), commit-base `9ba4aefbf0a61f036b55dbff597b2af0c11b7a0d`. A V108 foi desenvolvida a partir do ZIP integral da V107, validado com os 182 hashes SHA-256 do manifesto. A V108 é candidata LOCAL, sem commit remoto, APK oficial ou release. Fonte reproduzível: ZIP integral arquivado no Drive.

DECISÃO DO PROPRIETÁRIO: desenvolver e compactar TODAS as revisões restantes da unificação localmente (V104 a V110). Não fazer push, criar release, disparar build remoto nem publicar atualizações individuais. Ao concluir o ciclo, consolidar as mudanças em uma única entrega ao GitHub e publicar uma única atualização após autorização. A publicação está explicitamente bloqueada no workflow candidato. Manter a V103 disponível durante o ciclo. Nenhum serviço pago; nenhuma alteração no Supabase de produção.

Pasta oficial: https://drive.google.com/drive/folders/1NYlM7TVDSaKanbKmZywMSJzGXiz00V3N (Drive pessoal). Pasta atual V108 Rev45: https://drive.google.com/drive/folders/1kLxsrYCNONHA8LXFLyvf7p0yJKRmT30N. Pasta anterior V107 Rev44: https://drive.google.com/drive/folders/1qsWf9sMSAYl6fLj6XhsHbyJKX20TP-Nx. GitHub: https://github.com/vitorherbst-hub/CanarinhoFoot (somente referência remota nesta fase).

## Regra permanente
UM JOGO, UM CÓDIGO PRINCIPAL, DUAS MODALIDADES. Carreira é referência de layout e jogabilidade. Compartilhar componentes, telas, contratos de dados e regras, separando controladores/adaptadores. Online: rodada diária, servidor autoritativo, transmissão somente para assistir. Carreira: avanço livre, gestão ao vivo. Não inventar dados nem operações que o servidor não suporta. Preservar saves, licenças, certificados, versão crescente e mecanismo de atualização. Homologação manual dispensada, preservar testes automáticos e registrar limites reais.

## Roteiro obrigatório
- V102 / Rev39 — cabeçalho, menus, navegação inferior e campo tático compartilhados (publicada).
- V103 / Rev40 — painel inicial, indicadores, compromisso, notícias, classificação e atalhos compartilhados (publicada).
- V104 / Rev41 — elenco, escalação, campo clicável, controles de formação/postura, lista e estado do banco compartilhados; adaptadores preservam ações e permissões, sem alteração do motor ou SQL. Candidato local. Recursos adicionais exclusivos da Carreira (identidade tática, química, rodízio, gestão ao vivo e aposentadoria) preservados; não prometer equivalência de capacidades do servidor. 
- V105 / Rev42 — catálogo, apresentação de programas, seleção/custo/bloqueio, progresso XP, previsão de ganho, treinos ativos e cancelamento compartilhados. Candidato local. Valores e durações por modalidade preservados; pênaltis Online indisponível, coletivos/moral dependem das capacidades do servidor. Evolução Online continua autoritativa; XP exibido é conversão/estimativa. 
- V106 / Rev43 — componentes compartilhados de mercado (abas, cabeçalho, busca, filtros, cards de atletas), histórico de transferências, estádio (resumo, ingresso, ampliação e histórico), indicadores de finanças e patrocínios. Candidato local. Mantidos preços, janelas, ações, regras econômicas e permissões de cada modalidade; patrocínios/extrato já eram compartilhados. Propostas e venda continuam com ações específicas; dados Online ausentes aparecem como indisponíveis. Próxima etapa V107: regras do motor esportivo. Não alterar probabilidades nem servidor por inferência; comparar regras e registrar divergências, extrair núcleo comum com adaptadores e testes, sem prometer paridade total antes de homologação.
- V107 / Rev44 — candidato local. Contrato canônico game-src/sport-rules.json e gerador scripts/build_sport_rules.py centralizam parâmetros de disciplina, lesões, físico, substituições e chances de gol. Carreira usa funções geradas; cálculo de probabilidade dos melhores momentos usa a mesma fórmula do chute. SQL de referência em supabase/drafts/v107/ (pg_temp, não implantado), com comparação estática das migrações arquivadas e fixtures Node. Simulação de placares Online permanece distinta (seis tentativas versus minuto a minuto); não há paridade integral nem validação PostgreSQL. Próxima revisão V108: competições, calendário, fases e classificação.
- V108 / Rev45 — candidato local: renderizador de classificação comum (liga Carreira, liga Online e grupos), lista de fases, calendário e navegação compartilhados. Adaptadores mantêm ordenação, vagas, campos e ações reais. Proteção de placar, pênaltis e súmula de rodadas Online não concluídas, com mesma regra de visibilidade da Tabela; consulta por conta/liga/temporada/rodada. Nenhuma nova competição Online ou mudança de calendário esportivo no servidor. Próxima etapa V109: estatísticas, histórico, técnico, gazeta, troféus e premiações; não inventar estatísticas, títulos ou capacidades ausentes.
- V109 / Rev46 — estatísticas, histórico, técnico, gazeta, troféus e premiações. Candidato local.
- V110 / Rev47 — auditoria final e remoção de duplicidades substituídas, regressões, matriz de diferenças intencionais. Preparar um pacote acumulado V103→V110 e somente então enviar/publicar após autorização do proprietário.

## Procedimento para cada versão local
1. Recuperar o ZIP da última revisão LOCAL do Drive, não reconstruir a partir da última release remota (a partir da V104 estarão defasadas). Ler este arquivo, BASE_MESTRE e manifesto, comparar hashes.
2. Editar os fragmentos de game-src/parts; verificar regras com python3 scripts/build_sport_rules.py --check (se alterar contrato, regenerar primeiro); regenerar index.html com python3 scripts/build_game.py; executar --check, sintaxe JS, todos os scripts/test_*.js e testes auxiliares. Não alterar saves, produção, atualizador ou probabilidades durante a migração visual.
3. Incrementar versionCode/versionName/cabeçalho e registrar escopo e limites; manter publicação BLOQUEADA e não criar branch/commit remoto. Salvar ZIP integral, manifesto SHA-256, patch incremental, Documento Mestre PDF com código legível + ZIP interno, Markdown e RETOMAR_AQUI na nova pasta Drive. O ZIP é a referência reproduzível; o PDF tem quebras visuais. Conferir uploads e hashes.
4. No final V110, comparar a fonte acumulada com a release V103 (ou a release real vigente, se mudou), gerar patch acumulado, preparar build/assinatura de continuidade e obter autorização para o único envio/publicação. Não sobrescrever mudanças remotas inesperadas. Registrar resultado real.

## Retomar em outro chat
"Continue a unificação do Canarinho Foot Manager a partir do ZIP da última revisão LOCAL na pasta oficial do Drive, lendo RETOMAR_AQUI e o Documento Mestre. Siga o cronograma até V110, sem subir cada versão no GitHub. Um jogo, um código principal, duas modalidades. Não contrate serviços pagos."

---
## Histórico técnico integral preservado
# RETOMAR AQUI — CANARINHO FOOT MANAGER
V107 / Revisão 44 / 8.15.7 Beta — candidato LOCAL (não publicado) | 16/12/2026

## Estado e política atual (prevalece sobre documentos anteriores)
Última release remota confirmada nesta revisão: V103 / Rev40 / 8.15.3 Beta (https://github.com/vitorherbst-hub/CanarinhoFoot/releases/tag/v103), commit-base `9ba4aefbf0a61f036b55dbff597b2af0c11b7a0d`. A V107 foi desenvolvida a partir do ZIP integral da V106, validado com os 176 hashes SHA-256 do manifesto. A V107 é candidata LOCAL, sem commit remoto, APK oficial ou release. Fonte reproduzível: ZIP integral arquivado no Drive.

DECISÃO DO PROPRIETÁRIO: desenvolver e compactar TODAS as revisões restantes da unificação localmente (V104 a V110). Não fazer push, criar release, disparar build remoto nem publicar atualizações individuais. Ao concluir o ciclo, consolidar as mudanças em uma única entrega ao GitHub e publicar uma única atualização após autorização. A publicação está explicitamente bloqueada no workflow candidato. Manter a V103 disponível durante o ciclo. Nenhum serviço pago; nenhuma alteração no Supabase de produção.

Pasta oficial: https://drive.google.com/drive/folders/1NYlM7TVDSaKanbKmZywMSJzGXiz00V3N (Drive pessoal). Pasta atual V107 Rev44: https://drive.google.com/drive/folders/1qsWf9sMSAYl6fLj6XhsHbyJKX20TP-Nx. Pasta anterior V106 Rev43: https://drive.google.com/drive/folders/1ayzA1zUVL0tU5qTa9jJ4cl2APxXfM6d-. GitHub: https://github.com/vitorherbst-hub/CanarinhoFoot (somente referência remota nesta fase).

## Regra permanente
UM JOGO, UM CÓDIGO PRINCIPAL, DUAS MODALIDADES. Carreira é referência de layout e jogabilidade. Compartilhar componentes, telas, contratos de dados e regras, separando controladores/adaptadores. Online: rodada diária, servidor autoritativo, transmissão somente para assistir. Carreira: avanço livre, gestão ao vivo. Não inventar dados nem operações que o servidor não suporta. Preservar saves, licenças, certificados, versão crescente e mecanismo de atualização. Homologação manual dispensada, preservar testes automáticos e registrar limites reais.

## Roteiro obrigatório
- V102 / Rev39 — cabeçalho, menus, navegação inferior e campo tático compartilhados (publicada).
- V103 / Rev40 — painel inicial, indicadores, compromisso, notícias, classificação e atalhos compartilhados (publicada).
- V104 / Rev41 — elenco, escalação, campo clicável, controles de formação/postura, lista e estado do banco compartilhados; adaptadores preservam ações e permissões, sem alteração do motor ou SQL. Candidato local. Recursos adicionais exclusivos da Carreira (identidade tática, química, rodízio, gestão ao vivo e aposentadoria) preservados; não prometer equivalência de capacidades do servidor. 
- V105 / Rev42 — catálogo, apresentação de programas, seleção/custo/bloqueio, progresso XP, previsão de ganho, treinos ativos e cancelamento compartilhados. Candidato local. Valores e durações por modalidade preservados; pênaltis Online indisponível, coletivos/moral dependem das capacidades do servidor. Evolução Online continua autoritativa; XP exibido é conversão/estimativa. 
- V106 / Rev43 — componentes compartilhados de mercado (abas, cabeçalho, busca, filtros, cards de atletas), histórico de transferências, estádio (resumo, ingresso, ampliação e histórico), indicadores de finanças e patrocínios. Candidato local. Mantidos preços, janelas, ações, regras econômicas e permissões de cada modalidade; patrocínios/extrato já eram compartilhados. Propostas e venda continuam com ações específicas; dados Online ausentes aparecem como indisponíveis. Próxima etapa V107: regras do motor esportivo. Não alterar probabilidades nem servidor por inferência; comparar regras e registrar divergências, extrair núcleo comum com adaptadores e testes, sem prometer paridade total antes de homologação.
- V107 / Rev44 — candidato local. Contrato canônico game-src/sport-rules.json e gerador scripts/build_sport_rules.py centralizam parâmetros de disciplina, lesões, físico, substituições e chances de gol. Carreira usa funções geradas; cálculo de probabilidade dos melhores momentos usa a mesma fórmula do chute. SQL de referência em supabase/drafts/v107/ (pg_temp, não implantado), com comparação estática das migrações arquivadas e fixtures Node. Simulação de placares Online permanece distinta (seis tentativas versus minuto a minuto); não há paridade integral nem validação PostgreSQL. Próxima revisão V108: competições, calendário, fases e classificação.
- V108 / Rev45 — competições, calendários, fases e classificação. Candidato local.
- V109 / Rev46 — estatísticas, histórico, técnico, gazeta, troféus e premiações. Candidato local.
- V110 / Rev47 — auditoria final e remoção de duplicidades substituídas, regressões, matriz de diferenças intencionais. Preparar um pacote acumulado V103→V110 e somente então enviar/publicar após autorização do proprietário.

## Procedimento para cada versão local
1. Recuperar o ZIP da última revisão LOCAL do Drive, não reconstruir a partir da última release remota (a partir da V104 estarão defasadas). Ler este arquivo, BASE_MESTRE e manifesto, comparar hashes.
2. Editar os fragmentos de game-src/parts; verificar regras com python3 scripts/build_sport_rules.py --check (se alterar contrato, regenerar primeiro); regenerar index.html com python3 scripts/build_game.py; executar --check, sintaxe JS, todos os scripts/test_*.js e testes auxiliares. Não alterar saves, produção, atualizador ou probabilidades durante a migração visual.
3. Incrementar versionCode/versionName/cabeçalho e registrar escopo e limites; manter publicação BLOQUEADA e não criar branch/commit remoto. Salvar ZIP integral, manifesto SHA-256, patch incremental, Documento Mestre PDF com código legível + ZIP interno, Markdown e RETOMAR_AQUI na nova pasta Drive. O ZIP é a referência reproduzível; o PDF tem quebras visuais. Conferir uploads e hashes.
4. No final V110, comparar a fonte acumulada com a release V103 (ou a release real vigente, se mudou), gerar patch acumulado, preparar build/assinatura de continuidade e obter autorização para o único envio/publicação. Não sobrescrever mudanças remotas inesperadas. Registrar resultado real.

## Retomar em outro chat
"Continue a unificação do Canarinho Foot Manager a partir do ZIP da última revisão LOCAL na pasta oficial do Drive, lendo RETOMAR_AQUI e o Documento Mestre. Siga o cronograma até V110, sem subir cada versão no GitHub. Um jogo, um código principal, duas modalidades. Não contrate serviços pagos."


---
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


---
## Histórico preservado da V106
# RETOMAR AQUI — CANARINHO FOOT MANAGER
V106 / Revisão 43 / 8.15.6 Beta — candidato LOCAL (não publicado) | 16/12/2026

## Estado e política atual (prevalece sobre documentos anteriores)
Última release remota confirmada nesta revisão: V103 / Rev40 / 8.15.3 Beta (https://github.com/vitorherbst-hub/CanarinhoFoot/releases/tag/v103), commit-base `9ba4aefbf0a61f036b55dbff597b2af0c11b7a0d`. A V106 foi desenvolvida a partir do ZIP integral da V105 recuperado do Drive, validado com os 175 hashes SHA-256 do manifesto. A V106 não tem commit remoto, APK oficial nem release: sua fonte é o ZIP integral local arquivado no Drive.

DECISÃO DO PROPRIETÁRIO: desenvolver e compactar TODAS as revisões restantes da unificação localmente (V104 a V110). Não fazer push, criar release, disparar build remoto nem publicar atualizações individuais. Ao concluir o ciclo, consolidar as mudanças em uma única entrega ao GitHub e publicar uma única atualização após autorização. A publicação está explicitamente bloqueada no workflow candidato. Manter a V103 disponível durante o ciclo. Nenhum serviço pago; nenhuma alteração no Supabase de produção.

Pasta oficial: https://drive.google.com/drive/folders/1NYlM7TVDSaKanbKmZywMSJzGXiz00V3N (Drive pessoal). Pasta atual V106 Rev43: https://drive.google.com/drive/folders/1ayzA1zUVL0tU5qTa9jJ4cl2APxXfM6d-. Pasta anterior V105 Rev42: https://drive.google.com/drive/folders/1R8u7Aox0vyCHtSr4Jkm-lF3sAdnuhN4N. GitHub: https://github.com/vitorherbst-hub/CanarinhoFoot (somente referência remota nesta fase).

## Regra permanente
UM JOGO, UM CÓDIGO PRINCIPAL, DUAS MODALIDADES. Carreira é referência de layout e jogabilidade. Compartilhar componentes, telas, contratos de dados e regras, separando controladores/adaptadores. Online: rodada diária, servidor autoritativo, transmissão somente para assistir. Carreira: avanço livre, gestão ao vivo. Não inventar dados nem operações que o servidor não suporta. Preservar saves, licenças, certificados, versão crescente e mecanismo de atualização. Homologação manual dispensada, preservar testes automáticos e registrar limites reais.

## Roteiro obrigatório
- V102 / Rev39 — cabeçalho, menus, navegação inferior e campo tático compartilhados (publicada).
- V103 / Rev40 — painel inicial, indicadores, compromisso, notícias, classificação e atalhos compartilhados (publicada).
- V104 / Rev41 — elenco, escalação, campo clicável, controles de formação/postura, lista e estado do banco compartilhados; adaptadores preservam ações e permissões, sem alteração do motor ou SQL. Candidato local. Recursos adicionais exclusivos da Carreira (identidade tática, química, rodízio, gestão ao vivo e aposentadoria) preservados; não prometer equivalência de capacidades do servidor. 
- V105 / Rev42 — catálogo, apresentação de programas, seleção/custo/bloqueio, progresso XP, previsão de ganho, treinos ativos e cancelamento compartilhados. Candidato local. Valores e durações por modalidade preservados; pênaltis Online indisponível, coletivos/moral dependem das capacidades do servidor. Evolução Online continua autoritativa; XP exibido é conversão/estimativa. 
- V106 / Rev43 — componentes compartilhados de mercado (abas, cabeçalho, busca, filtros, cards de atletas), histórico de transferências, estádio (resumo, ingresso, ampliação e histórico), indicadores de finanças e patrocínios. Candidato local. Mantidos preços, janelas, ações, regras econômicas e permissões de cada modalidade; patrocínios/extrato já eram compartilhados. Propostas e venda continuam com ações específicas; dados Online ausentes aparecem como indisponíveis. Próxima etapa V107: regras do motor esportivo. Não alterar probabilidades nem servidor por inferência; comparar regras e registrar divergências, extrair núcleo comum com adaptadores e testes, sem prometer paridade total antes de homologação.
- V107 / Rev44 — regras do motor esportivo: contrato comum, parâmetros e testes de equivalência; autoridade Online preservada. Não aplicar SQL em produção sem revisão/autorização específica.
- V108 / Rev45 — competições, calendários, fases e classificação. Candidato local.
- V109 / Rev46 — estatísticas, histórico, técnico, gazeta, troféus e premiações. Candidato local.
- V110 / Rev47 — auditoria final e remoção de duplicidades substituídas, regressões, matriz de diferenças intencionais. Preparar um pacote acumulado V103→V110 e somente então enviar/publicar após autorização do proprietário.

## Procedimento para cada versão local
1. Recuperar o ZIP da última revisão LOCAL do Drive, não reconstruir a partir da última release remota (a partir da V104 estarão defasadas). Ler este arquivo, BASE_MESTRE e manifesto, comparar hashes.
2. Editar os fragmentos de game-src/parts; regenerar index.html com python3 scripts/build_game.py; executar --check, sintaxe JS, todos os scripts/test_*.js e testes auxiliares. Não alterar saves, produção, atualizador ou probabilidades durante a migração visual.
3. Incrementar versionCode/versionName/cabeçalho e registrar escopo e limites; manter publicação BLOQUEADA e não criar branch/commit remoto. Salvar ZIP integral, manifesto SHA-256, patch incremental, Documento Mestre PDF com código legível + ZIP interno, Markdown e RETOMAR_AQUI na nova pasta Drive. O ZIP é a referência reproduzível; o PDF tem quebras visuais. Conferir uploads e hashes.
4. No final V110, comparar a fonte acumulada com a release V103 (ou a release real vigente, se mudou), gerar patch acumulado, preparar build/assinatura de continuidade e obter autorização para o único envio/publicação. Não sobrescrever mudanças remotas inesperadas. Registrar resultado real.

## Retomar em outro chat
"Continue a unificação do Canarinho Foot Manager a partir do ZIP da última revisão LOCAL na pasta oficial do Drive, lendo RETOMAR_AQUI e o Documento Mestre. Siga o cronograma até V110, sem subir cada versão no GitHub. Um jogo, um código principal, duas modalidades. Não contrate serviços pagos."

---
## Histórico técnico preservado (V105 e anteriores)
# RETOMAR AQUI — CANARINHO FOOT MANAGER
V105 / Revisão 42 / 8.15.5 Beta — candidato LOCAL (não publicado) | 16/12/2026

## Estado e política atual (prevalece sobre documentos anteriores)
Última release remota confirmada nesta revisão: V103 / Rev40 / 8.15.3 Beta (https://github.com/vitorherbst-hub/CanarinhoFoot/releases/tag/v103), commit-base `9ba4aefbf0a61f036b55dbff597b2af0c11b7a0d`. A V105 foi desenvolvida a partir do ZIP integral da V104, validado com os 174 hashes SHA-256 do manifesto. A V105 não tem commit remoto, APK oficial nem release: sua fonte é o ZIP integral local arquivado no Drive.

DECISÃO DO PROPRIETÁRIO: desenvolver e compactar TODAS as revisões restantes da unificação localmente (V104 a V110). Não fazer push, criar release, disparar build remoto nem publicar atualizações individuais. Ao concluir o ciclo, consolidar as mudanças em uma única entrega ao GitHub e publicar uma única atualização após autorização. A publicação está explicitamente bloqueada no workflow candidato. Manter a V103 disponível durante o ciclo. Nenhum serviço pago; nenhuma alteração no Supabase de produção.

Pasta oficial: https://drive.google.com/drive/folders/1NYlM7TVDSaKanbKmZywMSJzGXiz00V3N (Drive pessoal). Pasta atual V105 Rev42: https://drive.google.com/drive/folders/1R8u7Aox0vyCHtSr4Jkm-lF3sAdnuhN4N. Pasta anterior V104 Rev41: https://drive.google.com/drive/folders/1es6gE-laHO0IK3_iQa8bjFCa7ID-fjW_. GitHub: https://github.com/vitorherbst-hub/CanarinhoFoot (somente referência remota nesta fase).

## Regra permanente
UM JOGO, UM CÓDIGO PRINCIPAL, DUAS MODALIDADES. Carreira é referência de layout e jogabilidade. Compartilhar componentes, telas, contratos de dados e regras, separando controladores/adaptadores. Online: rodada diária, servidor autoritativo, transmissão somente para assistir. Carreira: avanço livre, gestão ao vivo. Não inventar dados nem operações que o servidor não suporta. Preservar saves, licenças, certificados, versão crescente e mecanismo de atualização. Homologação manual dispensada, preservar testes automáticos e registrar limites reais.

## Roteiro obrigatório
- V102 / Rev39 — cabeçalho, menus, navegação inferior e campo tático compartilhados (publicada).
- V103 / Rev40 — painel inicial, indicadores, compromisso, notícias, classificação e atalhos compartilhados (publicada).
- V104 / Rev41 — elenco, escalação, campo clicável, controles de formação/postura, lista e estado do banco compartilhados; adaptadores preservam ações e permissões, sem alteração do motor ou SQL. Candidato local. Recursos adicionais exclusivos da Carreira (identidade tática, química, rodízio, gestão ao vivo e aposentadoria) preservados; não prometer equivalência de capacidades do servidor. 
- V105 / Rev42 — catálogo, apresentação de programas, seleção/custo/bloqueio, progresso XP, previsão de ganho, treinos ativos e cancelamento compartilhados. Candidato local. Valores e durações por modalidade preservados; pênaltis Online indisponível, coletivos/moral dependem das capacidades do servidor. Evolução Online continua autoritativa; XP exibido é conversão/estimativa. Próxima etapa V106.
- V106 / Rev43 — mercado, economia, finanças, estádio e patrocínios. Candidato local.
- V107 / Rev44 — regras do motor esportivo: contrato comum, parâmetros e testes de equivalência; autoridade Online preservada. Não aplicar SQL em produção sem revisão/autorização específica.
- V108 / Rev45 — competições, calendários, fases e classificação. Candidato local.
- V109 / Rev46 — estatísticas, histórico, técnico, gazeta, troféus e premiações. Candidato local.
- V110 / Rev47 — auditoria final e remoção de duplicidades substituídas, regressões, matriz de diferenças intencionais. Preparar um pacote acumulado V103→V110 e somente então enviar/publicar após autorização do proprietário.

## Procedimento para cada versão local
1. Recuperar o ZIP da última revisão LOCAL do Drive, não reconstruir a partir da última release remota (a partir da V104 estarão defasadas). Ler este arquivo, BASE_MESTRE e manifesto, comparar hashes.
2. Editar os fragmentos de game-src/parts; regenerar index.html com python3 scripts/build_game.py; executar --check, sintaxe JS, todos os scripts/test_*.js e testes auxiliares. Não alterar saves, produção, atualizador ou probabilidades durante a migração visual.
3. Incrementar versionCode/versionName/cabeçalho e registrar escopo e limites; manter publicação BLOQUEADA e não criar branch/commit remoto. Salvar ZIP integral, manifesto SHA-256, patch incremental, Documento Mestre PDF com código legível + ZIP interno, Markdown e RETOMAR_AQUI na nova pasta Drive. O ZIP é a referência reproduzível; o PDF tem quebras visuais. Conferir uploads e hashes.
4. No final V110, comparar a fonte acumulada com a release V103 (ou a release real vigente, se mudou), gerar patch acumulado, preparar build/assinatura de continuidade e obter autorização para o único envio/publicação. Não sobrescrever mudanças remotas inesperadas. Registrar resultado real.

## Retomar em outro chat
"Continue a unificação do Canarinho Foot Manager a partir do ZIP da última revisão LOCAL na pasta oficial do Drive, lendo RETOMAR_AQUI e o Documento Mestre. Siga o cronograma até V110, sem subir cada versão no GitHub. Um jogo, um código principal, duas modalidades. Não contrate serviços pagos."

---
## Histórico técnico preservado (V104 e anteriores)
# RETOMAR AQUI — CANARINHO FOOT MANAGER
V104 / Revisão 41 / 8.15.4 Beta — candidato LOCAL (não publicado) | 16/12/2026

## Estado e política atual (prevalece sobre documentos anteriores)
Última release remota confirmada nesta revisão: V103 / Rev40 / 8.15.3 Beta (https://github.com/vitorherbst-hub/CanarinhoFoot/releases/tag/v103), commit-base `9ba4aefbf0a61f036b55dbff597b2af0c11b7a0d`. A V104 foi desenvolvida a partir do ZIP integral da V103, validado com os 173 hashes SHA-256 do manifesto. A V104 não tem commit remoto, APK oficial nem release: sua fonte é o ZIP integral local arquivado no Drive.

DECISÃO DO PROPRIETÁRIO: desenvolver e compactar TODAS as revisões restantes da unificação localmente (V104 a V110). Não fazer push, criar release, disparar build remoto nem publicar atualizações individuais. Ao concluir o ciclo, consolidar as mudanças em uma única entrega ao GitHub e publicar uma única atualização após autorização. A publicação está explicitamente bloqueada no workflow candidato. Manter a V103 disponível durante o ciclo. Nenhum serviço pago; nenhuma alteração no Supabase de produção.

Pasta oficial: https://drive.google.com/drive/folders/1NYlM7TVDSaKanbKmZywMSJzGXiz00V3N (Drive pessoal). Pasta V104 Rev41: https://drive.google.com/drive/folders/1es6gE-laHO0IK3_iQa8bjFCa7ID-fjW_. GitHub: https://github.com/vitorherbst-hub/CanarinhoFoot (somente referência remota nesta fase).

## Regra permanente
UM JOGO, UM CÓDIGO PRINCIPAL, DUAS MODALIDADES. Carreira é referência de layout e jogabilidade. Compartilhar componentes, telas, contratos de dados e regras, separando controladores/adaptadores. Online: rodada diária, servidor autoritativo, transmissão somente para assistir. Carreira: avanço livre, gestão ao vivo. Não inventar dados nem operações que o servidor não suporta. Preservar saves, licenças, certificados, versão crescente e mecanismo de atualização. Homologação manual dispensada, preservar testes automáticos e registrar limites reais.

## Roteiro obrigatório
- V102 / Rev39 — cabeçalho, menus, navegação inferior e campo tático compartilhados (publicada).
- V103 / Rev40 — painel inicial, indicadores, compromisso, notícias, classificação e atalhos compartilhados (publicada).
- V104 / Rev41 — elenco, escalação, campo clicável, controles de formação/postura, lista e estado do banco compartilhados; adaptadores preservam ações e permissões, sem alteração do motor ou SQL. Candidato local. Recursos adicionais exclusivos da Carreira (identidade tática, química, rodízio, gestão ao vivo e aposentadoria) preservados; não prometer equivalência de capacidades do servidor. Próxima etapa V105.
- V105 / Rev42 — unificar treinamento e evolução; modelos, UI e contratos de regras. Candidato local.
- V106 / Rev43 — mercado, economia, finanças, estádio e patrocínios. Candidato local.
- V107 / Rev44 — regras do motor esportivo: contrato comum, parâmetros e testes de equivalência; autoridade Online preservada. Não aplicar SQL em produção sem revisão/autorização específica.
- V108 / Rev45 — competições, calendários, fases e classificação. Candidato local.
- V109 / Rev46 — estatísticas, histórico, técnico, gazeta, troféus e premiações. Candidato local.
- V110 / Rev47 — auditoria final e remoção de duplicidades substituídas, regressões, matriz de diferenças intencionais. Preparar um pacote acumulado V103→V110 e somente então enviar/publicar após autorização do proprietário.

## Procedimento para cada versão local
1. Recuperar o ZIP da última revisão LOCAL do Drive, não reconstruir a partir da última release remota (a partir da V104 estarão defasadas). Ler este arquivo, BASE_MESTRE e manifesto, comparar hashes.
2. Editar os fragmentos de game-src/parts; regenerar index.html com python3 scripts/build_game.py; executar --check, sintaxe JS, todos os scripts/test_*.js e testes auxiliares. Não alterar saves, produção, atualizador ou probabilidades durante a migração visual.
3. Incrementar versionCode/versionName/cabeçalho e registrar escopo e limites; manter publicação BLOQUEADA e não criar branch/commit remoto. Salvar ZIP integral, manifesto SHA-256, patch incremental, Documento Mestre PDF com código legível + ZIP interno, Markdown e RETOMAR_AQUI na nova pasta Drive. O ZIP é a referência reproduzível; o PDF tem quebras visuais. Conferir uploads e hashes.
4. No final V110, comparar a fonte acumulada com a release V103 (ou a release real vigente, se mudou), gerar patch acumulado, preparar build/assinatura de continuidade e obter autorização para o único envio/publicação. Não sobrescrever mudanças remotas inesperadas. Registrar resultado real.

## Retomar em outro chat
"Continue a unificação do Canarinho Foot Manager a partir do ZIP da última revisão LOCAL na pasta oficial do Drive, lendo RETOMAR_AQUI e o Documento Mestre. Siga o cronograma até V110, sem subir cada versão no GitHub. Um jogo, um código principal, duas modalidades. Não contrate serviços pagos."


---
# Histórico técnico anterior (referências antigas de publicação são históricas)
# RETOMAR AQUI — CANARINHO FOOT MANAGER
V103 / Revisão 40 / 8.15.3 Beta | 16/12/2026

## Estado de referência
Última publicação confirmada antes da V103: V102 / Rev39 / 8.15.2 Beta, commit f6299e46c5aafdf53ff5f4b939465680140d4bbb.
V103: branch release/v103. Conferir o HEAD, o GitHub Actions e a última release antes de continuar; não presumir publicação. A versão de referência para nova alteração é a última versão publicada e o candidato mais recente explicitamente registrado. Repositório: https://github.com/vitorherbst-hub/CanarinhoFoot. Pasta oficial de versões: https://drive.google.com/drive/folders/1NYlM7TVDSaKanbKmZywMSJzGXiz00V3N (Drive pessoal).

## Regra permanente do proprietário
UM JOGO, UM CÓDIGO PRINCIPAL, DUAS MODALIDADES. Carreira é referência de layout e jogabilidade. Compartilhar componentes, telas, contratos de dados e regras; adaptadores locais e do servidor fornecem dados e ações. Online: rodada diária, resultados autoritativos, transmissão passiva e permissões próprias. Carreira: avanço livre, gestão ao vivo. Não inventar dados ou funcionalidades de servidor. Preservar carreiras, assinatura, canal de atualização e licenças. Não contratar serviços adicionais. Homologação manual dispensada; manter testes automáticos, validação de integridade e registrar limitações. Não aplicar SQL em produção sem revisão e autorização específica.

## Roteiro obrigatório de unificação
- V102 / Rev39: módulo comum de cabeçalho, navegação, menus e campo tático. Publicada e compilada. Shells e telas setoriais ainda parcialmente separados.
- V103 / Rev40: painel inicial compartilhado, indicadores, compromisso, notícias, classificação e atalhos. Modelos Carreira e Online normalizam os dados; manter ações e permissões. Não declarar publicada antes de confirmação.
- V104 / Rev41: elenco e táticas completos — tabela de atletas, campo, titulares, banco, edição e estados indisponíveis. Remover duplicação após migração e testes.
- V105 / Rev42: treinamento e evolução — modelos, interface, contratos de regras e capacidades reais.
- V106 / Rev43: mercado, economia, finanças, estádio e patrocínios.
- V107 / Rev44: regras do motor esportivo — extrair contrato comum, parâmetros e testes de equivalência; servidor mantém autoridade. Nenhuma troca abrupta do motor ou SQL sem revisão.
- V108 / Rev45: competições, calendários, fases e classificação.
- V109 / Rev46: estatísticas, histórico, técnico, gazeta, troféus e premiações.
- V110 / Rev47: auditoria final, eliminar duplicidades substituídas, testar regressões, fechar matriz de diferenças intencionais e registrar pendências reais.

## Procedimento para cada versão
1. Ler RETOMAR_AQUI.md, docs/BASE_MESTRE.md e manifesto da revisão anterior. Conferir release, branch, commit, pasta Drive e ZIP. Nunca confiar apenas no histórico de chat.
2. Implementar no fragmento fonte; usar renderizador compartilhado e adaptadores, preservar operações existentes. Regenerar index.html com python3 scripts/build_game.py. Rodar todos os testes. Não confundir paridade visual com equivalência funcional.
3. Incrementar versionCode, versionName e identificação visível; compilar com certificado original e feed assinado. Publicar somente quando build/assinatura confirmados; manter versão anterior como recuperação.
4. Salvar nova pasta no Drive com PDF mestre legível, Markdown, ZIP integral, manifesto de hashes, patch JSON e este checkpoint. Confirmar uploads e registrar commit/resultados. Atualizar o estado da publicação por evidência. Próxima revisão planejada: V104, salvo correção necessária da V103.

## Limites atuais
V103 é migração do painel inicial, não unificação total. Online ainda tem operações/competições que dependem do servidor; não exibir dados fabricados. Teste físico não realizado pelo assistente. Sem mudanças no banco de produção ou no atualizador nesta revisão.

---
## Histórico técnico preservado
# V102 / Rev39 — Base única
Referência anterior publicada: V101 / 8.15.1 Beta, commit aaceee236ddf6ecd6623477b32ddfcae55e1f443. V102: 8.15.2 Beta. Publicação só confirmada por release e execução bem-sucedida.

## DIRETRIZ PERMANENTE (prevalece sobre notas históricas)
O Canarinho é UM jogo com duas modalidades. Carreira é referência funcional e visual. Cada tela, componente e regra deve possuir uma implementação compartilhada; controladores/adaptadores fornecem dados e ações locais ou autoritativas. Diferenças autorizadas: rodada livre versus diária, persistência, segurança, permissões e transmissão Online passiva. Não duplicar HTML/CSS por modalidade nem inventar capacidades do servidor. Manter saves, licenças, certificados e canal de atualização. Sem custos adicionais; não aplicar SQL em produção nesta etapa.

## Entrega V102
Módulo game-src/parts/00-shared-ui.js.part: uiHeader102, uiDock102, uiMenuGroups102, uiNavButton102, uiToggle102 e uiPitch102, usados pelos dois modos; adaptadores careerDock102/onlineDock102. Campo Online mantém seleção por slot e validação do servidor, campo Carreira mantém escalação do rascunho. Cabeçalho de clube, navegação e grupos comuns passam a compartilhar renderização. As telas setoriais e motores continuam parcialmente separados; a V102 não representa unificação integral. Próximas etapas: shell principal, painel Início, elenco/táticas completos, treino, mercado, economia, competições e núcleo de regras. Não remover código legado até migrar consumidores e testes.

## Continuidade entre chats
Fonte oficial: GitHub CanarinhoFoot, última release verificada e branch release/vNNN. Ler este arquivo, manifest.json, docs da revisão e ZIP integral. Backup no Drive pessoal, pasta de revisão separada, PDF mestre com código legível, Markdown, ZIP, manifesto e patch. A documentação histórica abaixo não substitui as regras atuais. Não depender do histórico do chat. Rodar build_game.py, testes automáticos e assinatura anterior; homologação manual dispensada pelo proprietário. Registrar falhas, limitações e publicação real, nunca antecipar conclusão.

---
# Histórico das revisões V98 e anteriores, preservado

## Regra permanente — Carreira e Online
A Carreira é a referência visual e funcional. Toda revisão deve verificar os dois modos na mesma entrega, preferir renderizadores compartilhados e adaptadores de dados separados. Nenhum efeito Online pode ser inventado ou calculado pelo cliente quando o servidor é a autoridade. Se o motor Online ainda não oferece a operação, registrar a lacuna com requisito de servidor, em vez de simular um botão funcional. Não afirmar equivalência integral sem teste real. Manter a experiência simples, jogável com uma mão e com o mínimo de escolhas desnecessárias.

**Decisão do proprietário (V90):** Online é preparação antes do fechamento e transmissão somente para assistir, com eventos calculados antecipadamente no servidor. Não implementar motor incremental, pausas, substituições manuais, mudanças táticas ou escolha manual de cobradores ao vivo. Seleção prévia de reservas e substituições automáticas efetivas permanecem pendentes de homologação. Em futuras copas, pênaltis serão calculados pelo servidor, sem intervenção durante a transmissão. Essa diferença é intencional, não defeito de equivalência. Esta decisão substitui o projeto de motor incremental em V89, preservado apenas como histórico.

## Diretrizes preservadas
- Saves locais e sincronizados, carreiras existentes, histórico, elenco, finanças, estatísticas e competições devem permanecer íntegros. Atualização segura: V71, assinatura, hash, certificado e versão crescente; não interromper partida, cobrança ou rodada ativa.
- V73: escudos incorporados e verificados no build, catálogo externo fixado, fallback; placar e classificação com dados confirmados ou projeção identificada.
- V74/V81: lesões rebalanceadas, cartões amarelos −45% e vermelhos −65% sobre V80 (0,01012 e 0,000168 por equipe/minuto; segundo amarelo condicionado 0,1225), filtro progressivo após três amarelos. Não apagar punições anteriores. Preserve testes de disciplina.
- V75–V79: melhores momentos seletivos, suspense e placar sem antecipar o resultado; frequência reduzida/normal/intensa com limite comum 1/2/3, exceções para pênaltis reais e situações decisivas. Online não pausa relógio compartilhado. Cenas são narrativas do motor e não alteram o resultado.
- V80: potencial dinâmico com cinco atuações recentes, idade e posição, declínio gradual, treino simplificado e prévia de XP/habilidade. Carreira: evolução técnica, recuperação, pênaltis; Online: técnica e recuperação; programas antigos concluem normalmente. Não adicionar opções de treinamento sem necessidade do usuário.
- V82: botão Tabela e setor Copas são exclusivamente consultas esportivas: seletor de competição, classificação, jogos, artilharia, fases; configurações de jogabilidade ficam em Início/preparação. Copa do Mundo consultada sem aceitar convites ou simular partidas; gestão em Seleção. Cards de pênalti com nome/gols, posição/HAB/físico, chance real e especialização quando aplicável; borda externa, altura automática e confirmação fixa. Versão visível no cabeçalho deve coincidir com versionName do APK.

- V83: Jogos em Tabela/Copas navega uma rodada ou fase por vez (anterior, próxima, seleção direta e rodada atual). Consulta somente: não avança partida, calendário ou save. Carreira usa agenda e súmulas da temporada; futuros confrontos indefinidos não são inventados. Online usa janela já carregada e RPC autorizada `calendar87` somente sob demanda para outras rodadas da temporada, sem ampliar consultas periódicas. Estados separados por conta/carreira, competição e temporada.

- V84: Tabela inicia com banner do próximo confronto (competição/fase, clubes e posições na classificação pertinente; mata-mata sem posição fictícia e confronto indefinido sinalizado). Mercado exibe HAB nas propostas e negociações, Carreira e Online, sem inventar habilidade ausente. Otimizar consultas: carregar confrontos apenas da rodada selecionada, normalizar busca uma vez, indexar atletas/propostas e clubes humanos por renderização. Sem alterar probabilidades, saves, polling ou regras esportivas.

- V85: botão de próxima partida/rodada (dock, início, pós-jogo) exibe campeonato e fase dentro do botão, em segunda linha: rodada do Brasileiro, fase de grupos e rodada, mata-mata e fase, final, Copa do Mundo. Online usa rodada real e preserva ação Ao vivo e pausa. Nenhuma informação de adversário no botão; banner da Tabela mantém confrontos e posições. Não alterar escalação, rodízio, ação original, bloqueios ou saves.

- V86 candidata: lista de titulares compartilhada, seleção Online por posição natural, sugestão automática, barra contextual de treino/escalação e atalho de treino. Banco Online, improvisação e rodízio continuam pendentes de servidor. Checklist em `docs/v86-unificacao-interface.md`.

- V87 candidata parcial: banco de até 12 reservas, cancelamento de treino e sugestões de rodízio; cliente protegido por capacidade do servidor, SQL em rascunho não aplicado. Moral, entrosamento e preparação coletiva pendentes. V86 liberada para continuidade, não para publicação.

- V88 candidata parcial: mercado Online em abas com busca por nome, extrato e notificações compartilhados, estádio com capacidade confirmada e acesso ao extrato. Não inventar anúncio de venda, indicadores de estádio ou opções não suportadas. V87 liberada para continuidade sem homologação.

- V89 candidata parcial: acompanhamento Online em Partida/Rodada, retorno ao próprio jogo, filtro de eventos confirmados, consulta direta de súmulas por temporada/rodada e detalhes financeiros registrados. Carreira preservada, distinção de ausência de dados na súmula comum. V88 liberada para continuidade. Motor Online gera eventos antes da exibição; gestão manual ao vivo dispensada por decisão V90; banco autoritativo ainda exige homologação isolada. Ver `docs/v89-gestao-partidas.md`.

- V90 candidata parcial: tabela de estatísticas comum, Carreira com competição, ranking de gols e notas e acesso à galeria preservada; Online com gols confirmados e consulta de notas/minutos por rodada via calendar87, sem inventar identificação histórica ou média anual. Premiações oficiais Online e ranking anual por ID estável pendentes. V89 liberada para continuidade. Ver `docs/v90-estatisticas.md`.

- V91 candidata parcial: perfil e Gazeta com componentes comuns; Carreira preserva contratos, prestígio, diretoria, torcida, recordes e troféus; Online usa indicadores confirmados do clube e boletim de resultados encerrados, sem atribuir títulos ou reputação fictícios. V90 liberada para continuidade; histórico pessoal, metas, avaliações e troféus Online dependem de servidor. Ver `docs/v91-carreira-treinador.md`.

- V92 candidata parcial: consulta independente das Séries A e B na Carreira, classificação, jogos, artilharia, fases e campeões registrados; proteção de placares antecipados no calendário Online. Série B, estaduais, Copa do Brasil e acessos/rebaixamentos Online dependem de motor autoritativo; nenhuma migração aplicada. V91 liberada para continuidade. Ver `docs/v92-competicoes-nacionais.md`.

- V93 candidata parcial: grupos continentais com projeção/confirmada, fases com resultados registrados e pênaltis, participantes e campeões da Intercontinental consultados sem simular. Competições internacionais Online pendentes de servidor; V92 liberada para continuidade, não homologada. Ver `docs/v93-competicoes-internacionais.md`.

- V94 candidata parcial: Europa com consulta por liga/rodada, histórico registrado e fases da Champions simplificada; Copa do Mundo com seleção de edições e campeões registrados, sem gerar sorteios ou convites durante consulta. Europa e seleções Online pendentes de motor; V93 liberada para continuidade, não homologada. Ver `docs/v94-expansao-mundial.md`.

- V95: auditoria local, metadados Supabase somente leitura, licença Gandula integral, trava adicional de publicação; nenhuma migração aplicada. V94 liberada para continuidade. Checklist e pendências consolidadas em `docs/v95-homologacao.md`. Homologação real não concluída.

## Matriz de continuidade
| Setor | Carreira | Online | Pendência |
|---|---|---|---|
| Tabela / Copas | Competições da temporada, consultas | Mesmo componente, Brasileirão, classificação/agenda/artilharia/fases; Copas com indisponibilidade explícita | Calendário e motor de copas no servidor |
| Pênaltis | Cobrança real e escolha do batedor; especialização | Não há cobrança real | Motor autoritativo de copas e especialização prévia, sem escolha ao vivo |
| Treino / potencial | 3 opções e dinâmica por notas | 2 opções e dinâmica por notas | Pênaltis Online, moral/entrosamento, paridade de duração e cancelamento |
| Melhor momento | Suspense e pausa local | Eventos confirmados, relógio compartilhado | Tipos reais de lance e pênalti Online |
| Médico / disciplina | Regras V74/V81 | Regras V74/V81 | Teste de duas contas em liga isolada |
| Elenco, mercado, estádio, finanças, patrocínio, notificações, súmulas | Existentes | Existentes | Verificar operações e indicadores, sem prometer equivalência completa |
| Escalação / gestão ao vivo | Banco, rodízio e substituições | Escalação prévia autoritativa | Banco automático e rodízio prévio; ações manuais ao vivo dispensadas |
| Técnico, troféus, seleção, Europa, história | Existentes conforme calendário | Parcial/indisponível | Expansão do servidor |

## Checklist obrigatório de cada revisão
1. Confirmar última versão e commit na branch `release/vNNN` correspondente à última publicação; nunca sobrescrever `main` antigo. Ler documentação mestre e revisão anterior.
2. Identificar impacto em Carreira e Online, usar contrato compartilhado, documentar lacunas e validar estados vazios, dados reais, autorização e persistência. Não alterar probabilidades esportivas em revisão visual.
3. Editar fragmentos em `game-src/parts`, executar `python scripts/build_game.py` e `--check`. Rodar todos os `scripts/test_*.js`, escudos e testes específicos da revisão. Verificar viewport pequeno e Android, dois treinadores para Online. Registrar testes realmente feitos e impedimentos.
4. Subir `versionCode`, `versionName`, cabeçalho e workflow de publicação; manter APK assinado, manifesto de atualização e verificações de integridade. Não publicar como concluído até release e APK confirmados.
5. Salvar pasta separada da revisão no Drive pessoal: ZIP integral, PDF mestre, manifesto de hashes Git e patch JSON. Preservar revisões anteriores. Verificar arquivos e hashes; vincular commit e resultado do build.

- V96 candidata: compatibilidade verificada por leitura do catálogo ativo; draft V96 substitui o draft V87 para teste isolado, com fingerprints e IDs estáveis de atletas. Nenhum SQL implantado. Ver `docs/v96-integracao.md`.

- V97 candidata parcial: seleção de treino invalidada quando elenco muda; painel de estádio usa recorte do extrato; recuperação coletiva somente com capacidade explícita do servidor, draft V97 após V96. Draft opcional de moral/entrosamento por liga de staging preparado; SQL e equilíbrio ainda pendentes de homologação. Prêmios oficiais permanecem pendentes. Ver docs/v97-complemento-online.md.

- V98 candidata: ponte Android aceita somente as duas novas operações previstas (cancelamento e coletivo); download APK por fluxo limitado e SHA-256 incremental, mantendo verificação de certificado, versão e origem. Motor esportivo e SQL intactos. Auditoria de dependência Gandula não equivale a independência. Ver docs/v98-seguranca.md.

- V99 candidata: V98 liberada para continuidade; workflow local separa assinatura de homologação e publicação (job de publicação removido da candidata), exige staging, cofre somente leitura e artefato criptografado; verifica hash anterior contra manifesto assinado. 42 testes JS e testes auxiliares locais. APK, CI, servidor isolado e homologação física não executados. Ver `docs/v99-homologacao-apk.md`. V100 bloqueada até P0 e aprovação.

- V100 / Rev37 (16/12/2026): proprietário autorizou publicação direta da base V99, dispensando homologação manual e recusando custos adicionais. Versão 8.15.0 Beta, versionCode 100. Preservar testes automáticos e continuidade criptográfica; nenhum SQL novo aplicado no Supabase ativo, capacidades Online dependentes de drafts permanecem condicionadas ao servidor. APK, release e atualização real só serão registrados como concluídos após evidência. Risco residual: saves, integração Online e instalação física não homologados.

- V101 / Rev38: restaura o campo visual na aba Táticas da Carreira, antes dos controles, usando escalação prevista e posições reais do rascunho. Online mantém campo, edição autorizada e lista, com título e melhor leitura no celular. Nenhuma mudança no motor, saves ou Supabase.
