# malha43 — olho maior + mecha afunilando; cap rejeitado (2026-12-18 noite)

Base: `6d222ecb` (malha42), autorizada por Lucas apos aviso.
Cadeia local custo zero, prints p/ pacote, 0.1 aberto.
Plano/pesquisa: scratch malha43 PLANO_CAP_FRANJA_MECHA.md
(clumps/mechas, cap/escalpo primeiro, alpha scissor/hash).

## Variantes (Godot real, mesma camera, funda+rasa)
- A CAP=1 + FRINGE_DROP 10mm: cap preto grande cobre o olho,
  capacete. Rejeitada (cuidado com o feio).
- B LOCK_SPLIT=1 + TAPER 0.65: mechas separadas quase nao leem
  e expoem mais a orelha palida. Rejeitada.
- C EYE_X 1.28/Y 1.24/IRIS 1.12: olho maior e legivel
  semicerrado nas duas fases. Ganho claro.
- D cap menor/cor da franja/queda 5mm: ainda capacete preto
  nervurado com buraco de pele no topo. Rejeitada — cap de
  escalpo nesta forma nao fecha; franja baixa segue bloqueada
  pela forma da folha assada, nao por falta de fundo.
- E final C + LOCK_TAPER 0.60 (sem separar): olho maior,
  mecha afunila sutil na ponta, sem buraco/orelha nova.

## Refatoracao/documentacao
Defaults do bake_rosto_glb.py = malha43 (E); envs CAP*/
LOCK_SPLIT/LOCK_TAPER documentadas, experimentais off.
GLB final reproduz por md5 (31e96656...) sem envs.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. Diff final x base >10: 3.558 px funda /
3.316 px rasa. 0 SCRIPT ERROR.
PASS: blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract. Sem prova no S25; 0.1 aberto.

## Residual honesto
Franja ainda domo liso alto (cap nao fechou — proxima rota e
forma da folha/clumps assados, nao fundo), mecha ainda massa
unica afunilando, olho desenho planar maior na malha, tronco
diagonal leve, espinho rosa fino do contato (runtime).
Diferenca ref x jogo ainda reconhecivel — cadeia segue.
