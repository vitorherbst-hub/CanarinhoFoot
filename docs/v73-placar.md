# V73 / 8.9 Placar Beta — Rev. 11
## Diretriz permanente
Carreira é a referência. Toda alteração deve contemplar Carreira e Online na mesma revisão; usar componentes comuns e registrar divergências. Mantém a diretriz da Rev. 10.
## Mudanças
- Placar: nome, escudo e colocação abaixo de cada clube. Carreira: classificação projetada da divisão ou grupo durante o jogo e confirmada ao fim. Mata-mata sem classificação inventada. Online: tabela confirmada da temporada e projeção dos placares ao vivo; não reaplica partidas já contabilizadas. Em temporada anterior, não mostra classificação da temporada nova.
- Fonte comum de escudos: catálogo de 138 dos 143 clubes em coleção de referência, revisão Git fixa. Os cinco sem referência confirmada (Aimoré, Paraná, Hekari United, AS Pirae, Ifira Black Bird) mantêm arte anterior. Todos os 40 clubes jogáveis iniciais estão mapeados. Os dois modos utilizam badgeHTML; o pacote é incorporado no HTML do APK em CI, sem acesso à internet durante a partida. As imagens não foram todas inspecionadas visualmente; a compilação verifica XML, hashes, cobertura e limite de 8 MiB. Repositório de referência não comprova licenciamento das marcas; ver CRESTS73_LICENSE.txt.
- O HTML fonte no Git e no backup mantém o ponto de incorporação e a arte de contingência. A CI prepara e arquiva o pacote real em Canarinho-v73-crest-pack, reutiliza o mesmo no APK assinado. O backup de fonte é reprodutível com o catálogo, gerador e revisão pinada, não contém os bytes externos do pacote ainda não gerado. A publicação não deve ocorrer se qualquer escudo mapeado falhar.
- Nenhuma mudança no banco, regras esportivas, saves ou proteção de atualização. A unificação funcional do servidor segue pendente conforme Rev. 10.

## Ajuste de compilação Rev. 11
A primeira execução da CI foi interrompida por um SVG do Sevilla de 1.347.524 bytes. O limite individual passa a 2 MiB, com tamanho exato e hash verificados na árvore Git; mantém-se o limite global de 8 MiB.
