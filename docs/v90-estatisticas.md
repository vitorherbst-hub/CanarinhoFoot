# V90 — Rev27 — 8.14.0 Estatísticas Beta (candidata parcial)

## Decisão definitiva do proprietário
Online: simulação antecipada no servidor e transmissão passiva. Preparação (titulares, banco, formação, estratégia, treino) antes do fechamento; nenhuma alteração tática, substituição manual, pausa ou escolha de cobradores ao vivo. Motor incremental dispensado. Substituições automáticas respeitando banco convocado ainda exigem homologação V87. Carreira continua interativa. Pênaltis de copas futuras calculados pelo servidor, sem ação ao vivo. O projeto incremental V89 fica como histórico superado.

## Entrega
- Renderizador comum de ranking com posição empatada, clube quando registrado, jogos, gols, nota e minutos; campos ausentes como travessão. Carreira: seletor de competição, líderes provisórios, notas médias e elegibilidade mínima original (3 jogos e 45% da maior participação); acesso à galeria oficial existente. Não modificar algoritmo de prêmio, caixa, XP ou saves.
- Online: artilharia dos jogos encerrados retornada pelo servidor (até 50 registros). Não atribuir clube atual como clube histórico. Notas, minutos e gols por rodada encerrada, consultados sob demanda por calendar87, sem polling novo. Cobertura de súmulas indicada, sem inferir dados faltantes. Rejeitar jogos sem placar final e entradas sem nota ou minutos válidos. Estado isolado por conta, liga e temporada; descartar resposta obsoleta. Destaques são provisórios, não prêmios oficiais.
- Nenhum SQL novo ou aplicado. Ranking médio anual por atleta, premiação e galeria oficial Online permanecem pendentes: precisam de identidade estável (UUID, clube no jogo), registros de temporada com cobertura, critério de elegibilidade, premiação idempotente e autorização. Não agregar nomes das súmulas como se fossem IDs nem usar notas recentes como média anual. Futuro cálculo deverá usar somente partidas liquidadas, separar transferências, preservar dados históricos e não pagar retroativamente sem autorização.

## Checklist
- [x] Componentes de ranking e líderes, consulta por rodada, atualização da regra Online, código e backup candidato.
- [ ] Ranking anual de notas e galeria/premiação oficial Online; banco automático V87, moral, entrosamento e demais lacunas anteriores.
- [ ] Android, teste real com duas contas, homologação isolada do SQL anterior, APK assinado e revisão final antes da publicação. V90 aguardando liberação para V91.
- Validação local: 33/33 scripts JavaScript aprovados, sintaxe, build e --check; teste de escudos simulado; 26 SQL anteriores idênticos. Ajustadas somente as expectativas de versão em dois testes históricos. Teste V90 simula RPC em VM, não servidor real.
