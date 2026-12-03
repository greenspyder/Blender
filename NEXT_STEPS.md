# ROSE · próximos passos (`rose/piece-initial-entry-1.4.10`)

Estado atual na branch `rose/piece-initial-entry-1.4.10` (`29853c4`). Este arquivo consolida a retomada após a migração para `core.skin`, a separação de `BUBUROSTO_ANCHORS` e a reexportação uniforme de `DynamicInteraction/game/assets/dih.glb` a partir de `Dih.blend11.blend`.

Documentos de referência: [CHECKPOINT.md](CHECKPOINT.md) · [ARCHITECTURE.md](ARCHITECTURE.md) · [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md) · [VALIDATION.md](VALIDATION.md) · [ROADMAP.md](ROADMAP.md) · [AGENTS.md](AGENTS.md).

## 1. Validação headless imediata no Godot 4.7.2

Executar **um processo Godot por vez** em `DynamicInteraction/game` (scripts de `SceneTree` encerram sozinhos; não usar `--quit-after 1`) para confirmar o efeito das correções de `29853c4` frente ao baseline pré-correção registrado no [CHECKPOINT.md](CHECKPOINT.md):

1. Prioridade alta (tinham falhas no baseline):
   - `tests/piece_initial_entry_test.gd` (baseline: 4 falhas — recuo em `rear` e `real=false` em `low_front`).
   - `tests/adult_present_test.gd` (baseline: 5 falhas — `PRESENT oral` fora da câmera).
   - `tests/adult_gameplay_test.gd` (baseline: 1 falha — `base_px.y` fora da visão normal 400×400).
   - `tests/adult_position_test.gd` (baseline: 1 falha conhecida na câmera traseira).
2. Regressão das demais suítes:
   - `tests/adult_underdesk_test.gd`
   - `tests/adult_oral_climax_test.gd`
   - `tests/presentation_position_test.gd`
   - `tests/stability_hotfix_test.gd`
   - `tests/stability_observation_test.gd`
   - `tests/vitality_test.gd`
   - `tests/postural_fidelity_test.gd`
3. Revisão de asserções em testes que ainda leem `g.sk`:
   - Conferir `tests/adult_position_test.gd` e `tests/presentation_position_test.gd` onde ainda consultam `g.sk` em vez de `core.skin`, seguindo a regra de [VALIDATION.md](VALIDATION.md) (não afrouxar asserção para mascarar defeito; validar com captura visual quando necessário).

## 2. Verificação visual e ajuste fino (PC / GL Compatibility)

1. Gerar capturas das posições (`oral`, `rear`, `low_front`, `chair`, `prone`, `stand_lean`, `chest_close`, `surface`), de `present("oral")` e `present("chest")`, e da visão normal com a peça reexportada (`TIP_LENGTH = 0.146 m`).
2. Confirmar visualmente:
   - Se a glande entra alinhada ao vão entre os lábios visíveis da BUBUROSTO (`oral` e `low_front`) sem subir para nariz/olhos.
   - Se as âncoras `BUBUROSTO_ANCHORS` (`vaginal`, `breast_l/r`, `glute_l/r`) e `cum_drops` acompanham a malha física sem desvios.
   - Se o material `DihSkin` (`dih_albedo` / `dih_roughness`) e a proporção uniforme de `dih.glb` estão corretos sob iluminação de cena.
   - Compatibilidade de regressão na personagem legada Rosé (`rig121.glb`).

## 3. Higiene do repositório antes de empacotar

1. Decidir sobre o arquivo-fonte `Dih.blend11.blend` (não versionado na raiz) e não incluir `.godot/`, `desktop.ini` nem `*.uid` soltos nos commits.
2. Conferir que `DynamicInteraction/game/project.godot` e arquivos `.import` estão limpos e com quebras de linha preservadas.

## 4. Pacote e validação no Samsung Galaxy S25

1. Somente após zerar as regressões headless e validar visualmente no PC:
   - Gerar o pacote a partir de um commit limpo com `DynamicInteraction/package_integration.py` (sem `--dirty`, verificando extração, `--import --quit`, subida de `main.tscn` e log da BUBUROSTO com `queda_labio_mm -15.8` e `verts_boca 435`).
   - Não sobrescrever tags/ZIPs intocáveis (`v1.4.9` a `v1.4.10`).
2. Executar no **Samsung Galaxy S25** pelo usuário para aceite real de experiência (geometria da peça, entrada oral/vaginal, toque/arraste, câmera de estação e postura), mantendo pendentes as dívidas listadas em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md) e [ROADMAP.md](ROADMAP.md).
3. Atualizar [CHECKPOINT.md](CHECKPOINT.md) com as medições obtidas e (em commit textual separado, se houver novo pacote) os hashes do ZIP gerado.
