# V74 / 8.10 Balanceamento Beta — Rev12
Carreira é referência; mesmas probabilidades nos dois modos. Preserva histórico, placares e saves.
- Amarelo: 0,0184 por minuto (antes 0,023); vermelho direto 0,00048 (antes 0,0016); segundo amarelo passa por um filtro de 35%; após primeira expulsão, filtro adicional de 25%.
- Risco médico base reduzido 55%; contribuição de reincidência/retorno reduzida 82% em valor absoluto. Segunda lesão tem fator 25%, máximo de duas por equipe/partida. Fadiga, idade, posição e nível médico continuam relevantes.
- Distribuição: pancada 55%, contratura 25%, entorse 13%, muscular 6%, fratura 0,8%, ligamento 0,2%. Afastamentos respectivamente 1, 1–2, 2–3, 3–5, 6–10, 12–20 jogos.
- Migração SQL altera apenas geração de novos eventos; não reprocessa partidas registradas. Amarelos acumulados continuam válidos. Nenhum ajuste histórico de habilidade ou finanças.
- Teste Monte Carlo de 10 mil jogos por cenário (condicionamento fixo 80%; modelo simplificado, não simulação integral do motor). Testes JS existentes e teste Python de escudos executados localmente. APK assinado e teste físico requerem validação de CI.
