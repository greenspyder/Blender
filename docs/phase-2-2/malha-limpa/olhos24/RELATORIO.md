# Olhos24 — arco labial, buraco da franja, espinho (2026-12-17)

Base `771171ac` (olhos23). Residuais: arco labial pendurado
abaixo do queixo, franja domo com buraco no topo, mecha com
espinho atras da orelha. Cuidado com feio/engracado.

## Sondas
Sem `LipRing` o arco rosa some (era a metade inferior do anel).
Sem `hair_front_004` o buraco some com a folha (vao entre topo
da folha e escalpo). Sem `hair_back_001` o espinho some; diff
base x sem-back concentrado na caixa do espinho (5.050 px funda).

## Variantes (Godot real, zoom rosto funda+rasa)
- A labio inferior recolhido (centro 0,96->0,78, tubo fino,
  centro sobe): arco encurta pouco.
- B mais forte (centro 0,64, tubo inferior quase zero, cor pele,
  arco encostado na bochecha): arco nao desce mais ao queixo na
  funda, mais curto/palido na rasa. Ficou.
- C topo da franja sobe/recua: buraco piora (mancha de pele) —
  rejeitada.
- D topo da franja encosta no escalpo (z recua menos): buraco
  some nas duas fases. Ficou.
- E mecha lateral curta/estreita: orelha pale exposta, espinho
  igual — revertida.
- F/G colapso lateral do back: espinho igual (vertices traseiros
  altos no repouso, puxados pelo skinning).
- H colapso tambem de v.z < -0,02 do back: espinho some, orelha
  em crescente, ponta curta de bob atras da orelha. Final.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas; preto na caixa do espinho funda 24.596->22.831 px,
rasa 24.584->23.885 px; rosa na caixa da boca funda
29.389->29.127 px, rasa 32.019->30.781 px; 0 SCRIPT ERROR.
PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. Sem S25, 0.1 aberto.

## Residual
Franja ainda domo liso, mecha massa unica, olho planar, arco
labial ainda so do lado da camera (mais curto), bochecha massa
com gradiente, ponta curta atras da orelha.
