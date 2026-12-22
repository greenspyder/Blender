# Guia de código ROSE para IA (2026-12-21)

Leia antes de mexer. Objetivo: semelhança com as referências num produto
jogável. Foco vigente: terminar a `blow_grossa`; outras poses só regressão.

## Onde tudo mora

- Repo `greenspyder/Blender`, branch `rose/menu-v2`. Conferir `ls-remote`
  antes de cada rodada; worktree velha não é a ponta.
- Jogo Godot 4.7.2: `DynamicInteraction/game/` (`res://` = essa pasta).
  `docs/` fica na raiz do repo, fora do `res://`.
- Palco de poses: `ui/menu_v2/pose_stage_core.gd` (núcleo, ~5,5k linhas)
  → `pose_stage_camera.gd` → `pose_stage.gd` (cena instancia este).
  Stubs vazios no core são sobrescritos no `pose_stage.gd` — não apagar.
- Física de contato: `ui/menu_v2/contact_physics.gd` (canais mola-
  amortecedor, passo fixo 240 Hz). Contato é runtime, nunca forma
  congelada: selo labial, bochecha seguindo a boca, garganta/canal
  esticando, peça gelatinosa curvando inserida e reta fora.
- Poses autoradas: `poses/hibana_*.gd` (`base_pose()` local por osso).
- Malha fonte: bake em `docs/phase-2-2/malha-limpa/malha34/`
  (`bake_rosto_glb.py`, etapa final `fix_face_source_005hf.py` manda no
  cabelo; defaults reproduzem `assets/hibana.glb` por md5). Editar GLB
  na mão não dura: forma durável entra no bake/fix.
- Relatórios por rodada: `docs/phase-2-2/fisica-0.0.5/RELATORIO_005*.md`.
  Critério malha×remendo: `docs/phase-2-2/CRITERIO_MALHA_VS_REMENDO.md`.

## Regras que não podem regredir

- Medidas blow: funda 150,9 mm `no_limite`, lateral 0,0, dobra 25,0°,
  retirada 45,9 mm, 29,8 mm fora (decisão de Lucas pendente; não
  encolher além do autorizado ×0,87/×0,77 nem passar do limite).
- Rosto intacto primeiro; queixo nunca avança; olho visível/grande.
- Silhueta/proporção/topologia = vértices da fonte; detalhe = bake;
  procedural de uma pose = remendo de teto baixo. Residual repetido,
  deslocamento que só mancha ou remendo sobre remendo = ir à fonte.
- Antes de alterar: é física do motor ou pose? Contato = física.
- Ganho externo pago integra mesmo interno; regressão visual nunca.
- Bake antes de exportar GLB. Testes SceneTree, não gdUnit4.
  Empacotamento só via `package_integration.py`.

## Armadilhas provadas (não redescobrir)

- Comentário inline no meio de linha de continuação GDScript/Python
  anula fórmula/else em silêncio. Comentário em linha própria; conferir
  render e diff.
- Env do bake sem prefixo `HF_` não alcança a etapa final do fix.
- Cache `.godot/imported` segura GLB velho: reimportar após trocar
  `hibana.glb`.
- Diâmetro usado como raio saturou a abertura da boca (0.0.5ie):
  medir raio real no plano do lábio.
- Raio-X ancorado nela, não na peça; peça visível dentro no raio-X.
- "_l"/"_r" do jogo é espelhado vs esqueleto: "l" = mão anatômica direita.
- Folha quase igual = sem ganho visual, mesmo com métrica melhor
  (mas ganho pago integra mesmo assim, ver acima).

## Como verificar (toda rodada)

1. Variantes renderizadas no Godot real, folha referência/base/atual
   com zoom na parte julgada, funda+retirada, mesma câmera. Ler a folha
   inteira e nomear defeitos antes de anunciar.
2. Testes mínimos: `contact_physics`, `blow_grossa_xray`,
   `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`,
   `blow_opening_contact` — PASS, FAILURES 0, 0 `SCRIPT ERROR`.
3. Commit pequeno, rebase, push, render pós-push conferido.
   Sem prova no Galaxy S25, 0.1 segue aberto.

## Refatoração: estado e próximos passos seguros

- Feito 2026-12-21: `_bone_depth` ×3 (dela/dele/peça) unificado em
  `_bone_depth_of(skel, idx)` com wrappers; cabeçalho-mapa no core.
- Próximos, um por rodada com folha antes/depois idêntica:
  extrair constantes de mira/peca do topo do core para módulo próprio;
  unificar `_bone_world`/`_piece_bone_world`; quebrar `_setup` em
  etapas nomeadas sem mudar ordem; tipar dicionários de pose.
  Nunca refatorar e mudar visual na mesma rodada.
