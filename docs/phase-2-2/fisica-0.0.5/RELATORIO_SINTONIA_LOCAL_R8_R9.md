# Sintonia local R8–R9 — centro inferior rejeitado, azimute oposto aceito

Base: `c712c498`, com o ganho R4 já integrado. Godot 4.7.2, GL Compatibility,
llvmpipe/Xvfb, palco real, sete fases e as mesmas câmeras por par A/B.

## R8 — centro do arco inferior, `0,90 -> 0,84`

[Folha R8](FOLHA_SINTONIA_LOCAL_R8_AB.jpg). Apenas o centro geométrico inferior;
a massa R4 `0,065` ficou intacta.

| Medida | Base | R8 |
|---|---:|---:|
| Projeção inferior, funda | −30,27 mm | −28,62 mm |
| Projeção inferior, retirada | −29,67 mm | −28,12 mm |
| MAE radial, funda | 23,32 mm | **23,68 mm (pior)** |
| MAE radial, retirada | 12,60 mm | **12,95 mm (pior)** |
| Penetração máxima, funda | 33,18 mm | **34,51 mm (pior)** |
| Profundidade funda / retirada | 125,93 / 45,90 mm | 125,93 / 45,90 mm |

O arco encurtou, mas o contato piorou e a folha não mostrou ganho que compensasse.
Rosto neutro com 0 pixels alterados. **Rejeitada e revertida.**

## R9 — azimute principal, `X 0,00 -> +0,04`

A R6 tinha piorado com `−0,06`; R9 testou somente a direção oposta, sem mudar
FOV, distância, mira, física ou geometria. [Folha R9](FOLHA_SINTONIA_LOCAL_R9_AB.jpg)
com o quadro principal e os zooms de contato.

| Medida | Base | R9 | Ganho |
|---|---:|---:|---:|
| Boca projetada, funda | 98,12 px | **103,82 px** | +5,8% |
| Boca projetada, retirada | 99,53 px | **107,54 px** | +8,1% |
| MAE radial, funda / retirada | 23,32 / 12,60 mm | 23,32 / 12,60 mm | preservado |
| Profundidade, funda / retirada | 125,93 / 45,90 mm | 125,93 / 45,90 mm | preservado |
| Lateral nas 7 fases | 0,00 mm | 0,00 mm | preservado |

A leitura fica mais frontal e a boca maior, sem remover peça ou contato do quadro
e sem cortar a cabeça no quadro principal. Rosto neutro com 0 pixels alterados.
**Ganho interno aceito.** A mudança atinge a câmera de paisagem; a ramificação de
retrato e a experiência no aparelho não foram revalidadas.

## Testes de R9

Exit 0 em `contact_physics_test` (`FAILURES 0`), `blow_grossa_xray_test`
(`FAILURES 0`), `internal_anatomy_test` (`RESULT PASS`),
`male_body_toggle_test` (`RESULT PASS`), `pose_registry_contract_test`
(`PASS pose_registry_contract`) e `blow_opening_contact_test` (`FAILURES 0`).
Sem pacote/release e sem execução no Android/Galaxy S25.
