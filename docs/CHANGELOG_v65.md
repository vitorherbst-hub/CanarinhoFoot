# Canarinho Foot 8.1 / v65 — Registro de publicação
Data: 15/12/2026. Base v64: 9b65da4b5ad9f8d6c630a95c750d78cf6f950cbc.

## Alterações
- Cartões por competição; 3 amarelos = 1 jogo; vermelho direto = 1 jogo; amarelo de acúmulo + vermelho = 2. Libertadores: reset de amarelos antes da semifinal. Suspensões automáticas nacionais não passam para edição seguinte.
- Carreira: cinco trocas em três janelas, com intervalo livre. Online: substituições automáticas por lesão com a mesma regra; sem gestão manual ao vivo.
- Menu online no padrão da carreira, com setores realmente disponíveis.
- Lesões em ambos os modos: risco conforme idade/físico, afastamento 1–30 jogos, perdas de habilidade 0–5, tratamentos, manutenção, estrutura médica níveis 1–5; reincidência e preservação entre temporadas. IA da carreira com elenco persistente também troca lesionados e paga custos. Online simula cartões e lesões em ordem cronológica, registra substitutos e minutos, calcula XP/físico e protege a cobrança contra repetição. Histórico anterior preservado.

## Evidências
Testes JS de disciplina, lesões, idade, XP, economia e artilharia passaram. SQL aplicado após dois testes de rodada completa com rollback, incluindo 10 jogos, 5 lesões, 5 substituições, upgrade médico, acesso às súmulas e verificação dos minutos de substitutos, sem duplicar custos. Liga existente preservada, 440 atletas; sem lesões retroativas.

## Limitações e próximos testes
Compilação e teste de dispositivo ainda necessários. Não há substituição manual online, lesão em treino nem retorno antecipado voluntário. Copas e seleção ainda são exclusivas da carreira. Adversários da carreira sem elenco persistente não têm histórico individual de lesões. Critérios finais de desempate, abandono por menos de 7, acréscimos, prorrogação, impedimento e VAR pendentes. Teste de balanceamento com várias temporadas ainda necessário.

## Ajuste da compilação
A primeira execução de CI falhou em uma asserção antiga que buscava o menu no bloco 72. Atualizado o teste para conferir a chamada do menu 91, seu componente, classes e controle de abertura. Não foram removidos testes de regressão. Banco de dados não foi alterado novamente.
