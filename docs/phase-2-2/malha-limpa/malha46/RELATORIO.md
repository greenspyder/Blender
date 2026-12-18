# malha46 — pontas de franja, blush largo, tronco de frente (2026-12-18 noite)

Base: `a870418d` (malha45). Cadeia local custo zero, prints p/
pacote, 0.1 aberto. Pesquisa do plano malha43/45: cabelo anime
por clumps com bordas controladas e pontas afuniladas; baixar a
folha inteira/cap ja rejeitados (malha43/44) — rota nova e
alongar as PONTAS dos clumps, nao baixar a borda.

## Variantes (Godot real, mesma camera, funda+rasa)
- A TIP 30mm + NOTCH 16mm + LAYER_DROP 18mm: pontas longas
  leem franja baixa irregular como a ref, ponto central cobre
  um pouco a sobrancelha. Ganho, forte demais.
- B TIP 26/NOTCH 14/LAYER_DROP 16 + blush largo macio
  (X1.32/Y1.22/POW1.5/A0.46) + mecha estreita afunilando
  (GAP0.85/GAP2 0.50/TAPER0.92/HALFW34mm): blush rosa largo
  na bochecha, mecha menos massa. Ganho claro.
- C B + EYE_Y1.18/IRIS1.12 + clavicula curta/suave +
  comissura redonda (-0.034) + areola maior: olho maior
  semicerrado, clavicula sem arranhao, espinho menor; areola
  maior lia arco-arranhao sob o bico — revertida.
- D final C (areola revertida) + TORSO_YAW 0.24->0.28:
  tronco mais de frente, claviculas simetricas, orelha segue
  coberta. Ficou.

## Refatoracao/documentacao
Defaults do bake_rosto_glb.py = malha46; GLB reproduz por md5
(f4ea89c9...) sem envs. Quota de disco estourou no meio:
limpei GLBs candidatos regeneraveis e caches .godot de
worktrees velhas, folhas/relatorios preservados.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. Diff final x base >10: 106.627 px funda /
110.386 px rasa. 0 SCRIPT ERROR.
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract. Sem S25; 0.1 aberto.

## Residual honesto
Franja em clumps com pontas, ainda alta no topo vs ref,
mecha massa unica afunilando, olho desenho planar na malha,
blush largo mas ainda mancha localizada, bico rosa oval sem
areola legivel, tronco diagonal leve, espinho rosa menor
ainda no contato (runtime). Diferenca ref x jogo ainda
reconhecivel — cadeia segue.
