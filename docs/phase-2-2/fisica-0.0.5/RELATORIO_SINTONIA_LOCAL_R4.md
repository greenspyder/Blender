# Sintonia local R4 — menos massa inferior no LipRing

Base de código: `4b82babf` (documentação local em `7910ec7e`). Família:
estrutura/massa do toro, depois das três escalas/posições rejeitadas.
Uma variável apenas: coeficiente inferior do tubo `0,135 -> 0,065`.

## Isolamento e ganho

Na base atual, a ponta rosa inferior **some sem `LipRing`** e permanece sem
`TongueTip`, nas fases funda e de retirada. Isso confirma o alvo antes da dose.

Godot 4.7.2, GL Compatibility, llvmpipe/Xvfb, mesma cena/câmera/ciclo e sete
fases da sonda anterior. [Folha A/B](FOLHA_SINTONIA_LOCAL_R4_AB.jpg).

| Medida | Base | R4 |
|---|---:|---:|
| Projeção inferior, funda t=1,40 | −32,19 mm | **−30,27 mm (+1,92)** |
| Projeção inferior, retirada t=0,95 | −31,49 mm | **−29,67 mm (+1,82)** |
| Projeção inferior, média de 7 fases | −31,153 mm | **−29,321 mm (+1,831)** |
| MAE radial, média de 7 fases | 19,921 mm | **19,390 mm** |
| RMS radial, média de 7 fases | 21,050 mm | **20,446 mm** |
| Penetração radial máxima, média | 29,300 mm | **27,870 mm** |
| Profundidade funda / retirada | 125,93 / 45,90 mm | 125,93 / 45,90 mm |
| Lateral nas 7 fases | 0,00 mm | 0,00 mm |

A folha mostra a ponta inferior mais curta, sem criar arco destacado nem mudar
o restante do contorno. Rosto neutro: **0 pixels alterados**. O ganho é de
estrutura local, não uma alegação de selo completo: a cobertura radial de ±2 mm
permanece em 0% nesta dose.

## Testes e limites

Exit 0 em `contact_physics_test` (`FAILURES 0`), `blow_grossa_xray_test`
(`FAILURES 0`), `internal_anatomy_test` (`RESULT PASS`),
`male_body_toggle_test` (`RESULT PASS`), `pose_registry_contract_test`
(`PASS pose_registry_contract`) e `blow_opening_contact_test` (`FAILURES 0`).
Sem execução no Android/Galaxy S25; sem pacote ou release nesta rodada.
