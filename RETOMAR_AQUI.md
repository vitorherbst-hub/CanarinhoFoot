# V114 — Mercado ativo e animação dos lances importantes
19/12/2026 • versionCode 114 • PUBLICAÇÃO V121 FINAL - jogadores na narrativa compacta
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


## Atualização aplicada — menu inicial
- Commit da fonte: `7e1e3e8481a37bf937717835e7990282f50aa4b5`
- Menu inicial reorganizado com continuar carreira, nova carreira, minhas carreiras, modo online, importação, conta e atualizações.
- Bundle regenerado no commit `041eecae3e8ec9aae09ba162965518774e6d789e`.

- Ajuste de compatibilidade: crédito Gandula mantido no rodapé do menu inicial.

- Correção de mercado: propostas já recebidas continuam aceitando fora da janela; novas negociações seguem limitadas às janelas.
