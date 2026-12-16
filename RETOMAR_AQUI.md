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
