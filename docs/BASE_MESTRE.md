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
