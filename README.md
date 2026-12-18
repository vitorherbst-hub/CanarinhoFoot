# Canarinho Foot Manager

**V112 / Rev49 — candidata oficial** — um jogo, duas modalidades. Comece por [RETOMAR_AQUI.md](RETOMAR_AQUI.md). O código fonte editável está em `game-src/parts`, na ordem de `game-src/manifest.json`; execute `python3 scripts/check_v112_client.py --check`, `python3 scripts/build_game.py` e `--check`, e todos os `scripts/test_*.js`. O HTML gerado acompanha o pacote.

# Canarinho Foot Manager

## Código-fonte do jogo

A partir da v69 Rev07, editar os fragmentos ordenados em `game-src/parts/`. O manifesto `game-src/manifest.json` define a ordem de montagem. O HTML em `app/src/main/assets/index.html` é o artefato gerado, preservado no Git para compatibilidade com Android, testes e distribuição offline. Não editar apenas o HTML gerado.

```sh
python3 scripts/build_game.py
python3 scripts/build_game.py --check
for test in scripts/test_*.js; do node "$test" || exit 1; done
```

Os fragmentos são partes de um único documento, não módulos ES executáveis isoladamente. Preservar a ordem: o código legado contém redefinições intencionais e capturas de funções anteriores. O GIF Base64 fica em fragmento próprio; continua incorporado no HTML gerado. A CI verifica a equivalência antes de compilar e publicar. Consultar `docs/estrutura-v69.md` para arquitetura e próximos passos.

## Regra permanente: Carreira e Online
Toda edição deve contemplar os dois modos na mesma revisão, seguindo a Carreira como referência. Compartilhar interface e testes; adaptadores local/servidor separados; registrar e testar toda diferença. Consultar `docs/BASE_MESTRE.md` (referência obrigatória atual, matriz de paridade e checklist) e `docs/v72-unificacao.md`.

## Escudos e placar (V73)
O catálogo `game-src/crests73.json` usa revisão externa fixa; `scripts/prepare_crests73.py` valida e incorpora o pacote após a verificação do HTML fonte. Não buscar escudos durante o jogo. Consultar `docs/v73-placar.md` e `docs/CRESTS73_LICENSE.txt`.

## Homologação V95–V96
A publicação está bloqueada por padrão; consultar `docs/v95-homologacao.md`. O aviso integral MIT do Gandula está em `app/src/main/assets/gandula_license.txt`; a atribuição original foi preservada. Não equivale a independência do motor.

## V111 / Rev48
[Auditoria, evidências e próximos passos](docs/v111-rev48.md). Teste visual local: `python3 scripts/test_visual_parity111.py` (Playwright e Chromium).

## V112 Rev49 — Elenco e treino
Checkpoint ID06: `docs/v112/ID06.md` e `RETOMAR_V112.md`. Não publicado. Próximo ID17 conforme planilha oficial.


## V112 Rev49 — Clube e finanças
Checkpoint ID28: `docs/v112/ID28.md` e `RETOMAR_V112.md`. Sem publicação, próximo ID29 conforme planilha oficial.

## V112 Rev49 — distribuição oficial

Atualização com o mesmo applicationId, certificado permanente e manifesto assinado da V111. Estaduais na Carreira; servidor Online V111 preservado, com adaptação de mercado, estádio e departamento médico às capacidades confirmadas. Novas regras de servidor e estaduais Online não ativados. A compilação e a publicação são condicionadas aos testes de cliente e à verificação do APK anterior.
