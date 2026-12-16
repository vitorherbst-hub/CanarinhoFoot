# V86 / Rev23 — 8.13.6 Unificação Beta (candidata local)

Base publicada/arquivada: V85 Rev22, commit 683caefbfc92eaf0692c18e5abb6f0fdf1fdaee7. Não há commit V86 nem publicação nesta etapa; aprovação do proprietário é necessária antes do ciclo seguinte.

## Escopo e checklist
- [x] Lista de escalação compartilhada `lineupList86`: Carreira preserva seleção manual de titulares/reservas; Online recebe a mesma tabela com seleção de titulares por posição natural e indicação explícita de banco não configurável.
- [x] Online: desmarcar titular, preencher vaga da mesma posição, trocar pelo campo, restaurar sugestão automática e confirmar 11 titulares distintos, disponíveis, incluindo goleiro. Preservada RPC `tactic`, confirmação pelo servidor e edição em rascunho. Rodada encerrada, bloqueio, pausa ou operação em andamento impedem alterações.
- [x] Online: barra inferior contextual em Treino (voltar quando vazio, iniciar treino com contagem e validação), e Táticas (editar/salvar escalação ou voltar quando bloqueada). Demais telas preservam ação de rodada existente. Nenhuma partida é iniciada pelo treino.
- [x] Atalho Centro de treinamento em Elenco e Táticas nos dois modos; atalhos principais já coincidem. Não foi reestruturado o menu inteiro.
- [x] Versão candidata 86 / 8.13.6-unificacao-beta; build HTML regenerado, sintaxe JS, 29 testes JS, escudos simulados, manifesto e cofre de teste aprovados. Publicação do workflow exige acionamento manual com publish=true; não publicar a cada revisão.
- [ ] Homologação visual em aparelho físico, confirmação real da escalação e contratação de treinos com duas contas em liga isolada.
- [ ] V87: banco de reservas real, rodízio, moral, entrosamento, cancelamento e demais operações de treino (dependem do servidor); V89: substituições e gestão ao vivo. Não usar seleção de reserva fictícia ou simular pênaltis Online.
- [ ] Aprovação do proprietário para avançar V87. GitHub e release ficam intactos durante o ciclo local; publicar apenas após revisão final, build, testes e autorização.

## Regressões e limites
Sem alterações em migrations, saves, RPCs, probabilidades, calendário, finanças ou regras de treino. Jogadores improvisados continuam exclusivos da Carreira nesta etapa. O botão principal do Online muda somente em Treino/Táticas; na Carreira permanece o fluxo anterior. O banco do Online não é operacional. A validação local de interface não comprova a execução do servidor. O pacote é código-fonte editável, não APK assinado.
