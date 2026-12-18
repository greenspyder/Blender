# malha42 — blush largo + mecha orelha + olho semicerrado (2026-12-18)

Base: `ece25439` (malha41). Cadeia local custo zero, 0.1 aberto.
Lucas autorizou tudo; nao parar a cadeia da noite; prints p/ pacote.
Pesquisa: hair cards em camadas (cap opaco + breakup + pontas
afuniladas, alpha clip p/ silhueta) — hexarstudios.com/blog/
real-time-hair/hair-cards-real-time-characters-guide e
dreamyartworld.com/blog/how-to-make-realistic-hair-cards-for-game-characters.
Aplicado na forma assada: pontas de mecha mais longas e mecha
lateral mais larga/longas cobrindo a orelha, sem remendo novo.

## Leitura base (folha malha41, ref d9988248)
Blush fraco contra o rosa largo bochechas+nariz da ref, cunha
palida da orelha, olho aberto demais (ref semicerrado), franja
domo liso, mecha massa, tronco diagonal leve.

## Variantes (Godot real, mesma camera, funda+rasa)
- A FRINGE_DROP 12mm + TIP 20mm: franja baixa mas buraco de
  escalpo no topo. Rejeitada (cuidado com o feio).
- B BLUSH_A 0.72/POW 1.55/X 1.18 + EYE_Y 1.08: blush rosa
  largo como a ref, olho semicerrado. Ganho claro.
- C LOCK_LEN 190/HALFW 44/CZ 68: mecha cobre a orelha.
- D B+C+franja baixa compensada: fenda de escalpo persiste.
  Rejeitada.
- E queda 3mm: fenda menor, ainda presente. Rejeitada.
- F final: sem queda de franja; TIP 17mm, BLUSH_A 0.70/
  POW 1.65/X 1.14/Y 1.08, EYE_Y 1.12/IRIS 1.05, LOCK_LEN
  185/HALFW 42/CX 114/CZ 68/GAP 0.50/0.32. Na folha: blush
  largo, orelha coberta pela mecha, olho semicerrado visivel,
  sem buraco novo. Ganho modesto e limpo.

## Refatoracao/documentacao
Defaults do bake_rosto_glb.py = malha42 (F); envs novas
FRINGE_DROP/BLUSH_X/BLUSH_Y documentadas no script. GLB final
reproduz por md5 (d871eea4...) rodando o script sem envs.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. Diff final x base >10: 36.145 px funda /
32.604 px rasa. 0 SCRIPT ERROR.
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract.
Sem prova no S25; 0.1 aberto.

## Residual honesto
Franja ainda domo liso (baixar abre escalpo — proxima rota e
cap de escalpo assado sob a franja, nao queda da folha), mecha
ainda massa unica, olho desenho planar na malha, tronco ainda
diagonal leve, espinho rosa fino no contato. Diferenca ref x
jogo ainda reconhecivel — cadeia segue na forma da fonte.
