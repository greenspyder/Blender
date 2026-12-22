# Sintonia local R10–R11 — tom rejeitado, segunda dose de massa aceita

Base: `686de755`, com R4 e o enquadramento R9 integrados. Godot 4.7.2,
GL Compatibility, llvmpipe/Xvfb, palco real, sete fases e câmeras idênticas por A/B.

## R10 — cor base do LipRing, `(0,92;0,62;0,58) -> (0,92;0,68;0,63)`

[Folha R10](FOLHA_SINTONIA_LOCAL_R10_AB.jpg). Somente a cor compartilhada do
lábio; a borda interna escura e toda a geometria ficaram intactas.

Nos pixels da região de contato com diferença maior que 12 níveis:

| Fase | Pixels | RGB médio base | RGB médio R10 |
|---|---:|---|---|
| Funda | 121 | (229,38;164,38;158,55) | (233,60;177,39;170,55) |
| Retirada | 96 | (241,88;170,32;165,56) | (244,60;184,96;177,64) |

O detalhe ampliado mostrou o mesmo arco apenas mais claro, sem ganho visual
claro. Profundidade, lateral, geometria e rosto neutro ficaram preservados.
**Rejeitada e revertida.**

## R11 — massa inferior, `0,065 -> 0`

Continuação da dose R4, agora com a câmera R9 fixa. Nenhum outro parâmetro mudou.
[Folha R11](FOLHA_SINTONIA_LOCAL_R11_AB.jpg).

| Medida | Base | R11 |
|---|---:|---:|
| Projeção inferior, funda | −30,19 mm | **−28,40 mm (+1,79)** |
| Projeção inferior, retirada | −29,58 mm | **−27,89 mm (+1,69)** |
| Projeção inferior, média de 7 fases | −29,236 mm | **−27,534 mm (+1,701)** |
| MAE radial, funda / retirada | 23,32 / 12,60 mm | **22,82 / 12,10 mm** |
| MAE radial, média de 7 fases | 19,391 mm | **18,910 mm** |
| RMS radial, média de 7 fases | 20,451 mm | **19,909 mm** |
| Penetração máxima, média de 7 fases | 27,933 mm | **26,749 mm** |
| Profundidade, funda / retirada | 125,93 / 45,90 mm | 125,93 / 45,90 mm |
| Lateral nas 7 fases | 0,00 mm | 0,00 mm |

A ponta inferior fica menor na folha, sem novo arco ou mudança de abertura.
Rosto neutro com 0 pixels alterados. **Ganho interno aceito.** A cobertura de
±2 mm continua em 0%; este ganho não declara o selo completo.

## Testes de R11

Exit 0 em `contact_physics_test` (`FAILURES 0`), `blow_grossa_xray_test`
(`FAILURES 0`), `internal_anatomy_test` (`RESULT PASS`),
`male_body_toggle_test` (`RESULT PASS`), `pose_registry_contract_test`
(`PASS pose_registry_contract`) e `blow_opening_contact_test` (`FAILURES 0`).
Sem pacote/release e sem execução no Android/Galaxy S25.
