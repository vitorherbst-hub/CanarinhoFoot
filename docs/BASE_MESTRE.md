# Canarinho Foot Manager — Base mestre de desenvolvimento
**Referência atual:** V85 / Revisão 22 / 8.13.5 Próxima Partida Beta. Continuidade de V84 Rev21. A documentação histórica em `docs/` permanece válida no que não foi substituído por revisões posteriores.

## Regra permanente — Carreira e Online
A Carreira é a referência visual e funcional. Toda revisão deve verificar os dois modos na mesma entrega, preferir renderizadores compartilhados e adaptadores de dados separados. Nenhum efeito Online pode ser inventado ou calculado pelo cliente quando o servidor é a autoridade. Se o motor Online ainda não oferece a operação, registrar a lacuna com requisito de servidor, em vez de simular um botão funcional. Não afirmar equivalência integral sem teste real. Manter a experiência simples, jogável com uma mão e com o mínimo de escolhas desnecessárias.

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

## Matriz de continuidade
| Setor | Carreira | Online | Pendência |
|---|---|---|---|
| Tabela / Copas | Competições da temporada, consultas | Mesmo componente, Brasileirão, classificação/agenda/artilharia/fases; Copas com indisponibilidade explícita | Calendário e motor de copas no servidor |
| Pênaltis | Cobrança real e escolha do batedor; especialização | Não há cobrança real | Motor autoritativo, escolha/tempo/validação de elegibilidade e especialização |
| Treino / potencial | 3 opções e dinâmica por notas | 2 opções e dinâmica por notas | Pênaltis Online, moral/entrosamento, paridade de duração e cancelamento |
| Melhor momento | Suspense e pausa local | Eventos confirmados, relógio compartilhado | Tipos reais de lance e pênalti Online |
| Médico / disciplina | Regras V74/V81 | Regras V74/V81 | Teste de duas contas em liga isolada |
| Elenco, mercado, estádio, finanças, patrocínio, notificações, súmulas | Existentes | Existentes | Verificar operações e indicadores, sem prometer equivalência completa |
| Escalação / gestão ao vivo | Banco, rodízio e substituições | Escalação prévia autoritativa | Substituição/rodízio e ações ao vivo no servidor |
| Técnico, troféus, seleção, Europa, história | Existentes conforme calendário | Parcial/indisponível | Expansão do servidor |

## Checklist obrigatório de cada revisão
1. Confirmar última versão e commit na branch `feature/canarinho-5.0`; nunca sobrescrever `main` antigo. Ler documentação mestre e revisão anterior.
2. Identificar impacto em Carreira e Online, usar contrato compartilhado, documentar lacunas e validar estados vazios, dados reais, autorização e persistência. Não alterar probabilidades esportivas em revisão visual.
3. Editar fragmentos em `game-src/parts`, executar `python scripts/build_game.py` e `--check`. Rodar todos os `scripts/test_*.js`, escudos e testes específicos da revisão. Verificar viewport pequeno e Android, dois treinadores para Online. Registrar testes realmente feitos e impedimentos.
4. Subir `versionCode`, `versionName`, cabeçalho e workflow de publicação; manter APK assinado, manifesto de atualização e verificações de integridade. Não publicar como concluído até release e APK confirmados.
5. Salvar pasta separada da revisão no Drive pessoal: ZIP integral, PDF mestre, manifesto de hashes Git e patch JSON. Preservar revisões anteriores. Verificar arquivos e hashes; vincular commit e resultado do build.
