# v69 Rev07 — revisão estrutural e publicação

Base de homologação: d8f038aa8816324f1109bc0450a5a97841f477cd (v69). A versão 69 ainda não estava publicada; manter o versionCode 69 e nome 8.5-performance-beta. A publicação assinada foi autorizada pelo responsável para testes com colega.

## Inventário e diagnóstico

- HTML de 1.369.520 bytes, um script clássico, estilos e imagens embutidas. O GIF sozinho ocupa 708.460 caracteres Base64. Separar o arquivo de fonte facilita revisão, mas não reduz por si só o tamanho do APK nem o tempo de execução.
- Redefinições explícitas de função: render 19, upgradeCareer 9, live 7, finish 6, save 4, begin 3. Contagem textual indicativa; não equivale a prova de código morto. Muitas camadas capturam as anteriores, portanto apagar por nome é perigoso.
- Motor de carreira, IA, finanças, persistência, central de contas, liga online e UI compartilham variáveis globais. Java mantém o WebView, migração de origem de armazenamento, bridge e bloqueio de atualização; SQL e migrações são separados. Não modificar contratos, chave de assinatura, esquema do servidor ou regras nesta revisão.
- Pontos já atacados na v69: persistência coalescida, índices temporários de atletas, súmulas e renderização pós-jogo. O risco remanescente é histórico crescente e operações síncronas no WebView. A ausência de medição no aparelho impede conclusão de que todos os gargalos foram eliminados.

## Mudanças implantadas

- 17 fragmentos de fonte ordenados, incluindo um arquivo Base64 exclusivo da abertura; manifesto explícito; gerador determinístico; validação na CI; instruções no README.
- HTML final permanece exatamente igual ao da v69 homologada (SHA-1 Git blob efac3b69a70aeeb62743b46e9a90a583614a1e8b). Nenhum novo efeito sobre dados, estado, temporizadores, execução JavaScript ou rede. O fragmento não é um módulo ES, e não é carregado individualmente no WebView.
- A CI continua exigindo todos os testes, compilação e verificação de continuidade da assinatura antes de gerar o manifesto assinado e a release. Apenas o commit autorizado desta revisão tem gatilho adicional de publicação; o modo manual continua disponível. O APK publicado será beta para teste real.

## Dependências e sequência de manutenção

| Grupo | Responsabilidade / risco |
|---|---|
| 01–03 | Estilos, motor original, calendário, competições e UI; preservar IDs de clubes e ordem de inicialização. |
| 04–06 | Conta, armazenamento, sincronização, central e multiplayer; preservar chaves de carreira, checkpoints, bridges e identidade da conta. |
| 07–10 | Treino, química, economia, partidas e gestão online; preservar unidade de caixa, efeitos de rodada e contratos RPC. |
| 11–13 | Evolução, súmulas, disciplina, médico, IA; preservar regras de migração e marcadores de idempotência. |
| 14–17 | Camada de performance, tela pós-jogo e inicialização GIF; preservar salvamento final e preferência de movimento reduzido. |

## Próxima fase estrutural

1. Inventariar dependências dinâmicas e eventos de UI; instrumentar chamadas e tamanho do estado sem registrar dados pessoais.
2. Consolidar camadas de render/live e finish/save em funções explícitas com testes de equivalência por cenário e save antigo. Só remover código após comprovar ausência de chamadas indiretas, inclusive HTML onclick e bridges.
3. Separar contratos de estado, motor de simulação e UI em módulos reais; migrar incrementalmente, mantendo saída HTML autocontida e testes de regressão. Medir antes de introduzir Web Workers ou persistência assíncrona.
4. Validar Android e liga de teste: partidas, carreira antiga, login, GIF, atualização, desempenho, memória e retorno após perda de rede. Rodar carreiras integrais longas; medir servidor. Os testes sintéticos anteriores não comprovam essas metas.

Esta revisão estrutural organiza a fonte e impede divergência entre fonte e artefato. Não é uma reescrita integral nem uma remoção comprovada de todo código legado. Nenhum teste de aparelho foi executado aqui.
