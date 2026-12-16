# V72 / 8.8 Unificação Beta — Rev. 10
## Diretriz permanente e obrigatória
A Carreira é a referência visual e funcional oficial. Toda alteração deve contemplar Carreira e Online na mesma revisão. Usar componentes de interface e contratos de dados compartilhados; separar somente operações locais e RPCs autorizadas. Toda função nova ou corrigida precisa de verificação nos dois modos, incluindo navegação, estados vazios, disponibilidade, persistência, segurança e regressões. Uma diferença inevitável precisa ser explicitamente registrada, justificada e acompanhada até a equivalência. Não marcar como concluída uma operação inexistente no servidor; não simular dados ou efeitos online no cliente. Nunca publicar como equivalência integral se houver pendências.
## Entrega
- Centro de treinamento usa um único renderizador (trainingView72), com adaptadores para carreira e liga. Filtros, seleção múltipla, contadores, habilidade/físico/XP, programas e investimento seguem o padrão da carreira. Moral e entrosamento não são inventados: servidor ainda não dispõe desses campos. A carreira mantém treino por partidas, cancelamento, preparação coletiva, moral. Online mantém programas, preços e horários atuais. Confirmação de vários atletas usa RPC beta_train existente, uma operação por atleta; não é transação atômica. Exibe número confirmado, interrompe após erro e atualiza estado do servidor; sem repetição automática.
- Motivos de indisponibilidade (lesão, suspensão e treino), com ícones e duração, compartilhados entre carreira e online; opções inválidas visíveis e desabilitadas. A elegibilidade não muda; no online treino concluído antes do fechamento não impede escalação. Suspensão não é necessariamente expulsão direta (pode ser acúmulo de amarelos).
- Painel online aproxima indicadores da carreira e acrescenta departamento médico e estatísticas reais da temporada atual, incluindo artilharia e acesso a súmulas. Navegação inclui Estatísticas. Patrocínios, médico, súmulas e pós-jogo já utilizam componentes comuns.
## Matriz de equivalência — não concluída
| Setor | Situação |
|---|---|
| Treino | Interface comum; regras, interrupção, moral, preparação coletiva e entrosamento ainda diferentes |
| Escalação | Motivos comuns; banco, improvisação, substituições ao vivo e rodízio dependem do motor online |
| Início/estatísticas | Indicadores alinhados parcialmente; diretoria, prestígio, histórico e premiação pendentes |
| Elenco/mercado/finanças/estádio | Existem nos dois modos, não totalmente unificados; faltam operações, indicadores e regras |
| Médico/patrocínios/súmulas | Componentes compartilhados preexistentes; validar equivalência de dados |
| Competições/técnico/troféus/gazeta/histórico | Liga online limitada ao Brasileirão; expansão depende de calendário e motor do servidor |
| Notificações/navegação | Estruturas semelhantes; não equivalência completa |
## Segurança e homologação
Nenhuma alteração ao banco ativo nesta revisão. RPCs, certificados, saves, competições e regras existentes preservados. A unificação completa exige revisão das funções SQL, migrações compatíveis com ligas existentes, validação em ambiente isolado e testes reais com dois treinadores. Testes locais não comprovam integração Android/servidor. Revisar regras de atualização inteligente da v71 em aparelho.

## Reforço da Rev19 (V82)
Toda mudança tem dois adaptadores, ou uma justificativa registrada quando o motor do servidor ainda não tem o recurso. Usar a matriz e o checklist de `BASE_MESTRE.md` como condição de entrega. Tabela e Copas são consultas esportivas: nunca incorporar controles de modo de jogo, rodízio, treino, escalação ou preparação nesses setores. A Carreira e o Online compartilham o componente `competitionShell82`; a liga Online continua apenas nacional. Seletor de batedor é homologado visualmente como componente de interface na Carreira; Online não possui pênaltis reais e não deve exibir uma seleção fictícia. A futura implementação server-side deverá reutilizar o componente, preservar autorização e validar com dois treinadores. A existência de um botão ou de um protótipo não equivale à funcionalidade implementada.
