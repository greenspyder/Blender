# Resultado Galaxy S25 — ROSE 1.4.10 Phase 2.2, candidato cc9f95c (R7)

Status: **candidata, ainda não homologada**. Preencher durante/após o teste e
devolver ao Muse. Nada aqui decide homologação sozinho; a decisão vem depois,
com este registro + o relatório headless.

Build: commit `cc9f95c`, Godot 4.7.2.stable.official.ed1daf0bf, ZIP
`ROSE_1_4_10_Phase_2_2_Candidate_cc9f95c.zip`, 43.979.558 bytes, SHA-256
`952109ad8d86006a0ffebf501736673167c5f9d82a03b18c30556e1e3548c90c`
(conferido em disco em 2026-12-07).
Roteiro: `S25_ROTEIRO_2_2.md`. Relatório headless: `VALIDATION_2_2.md`.
Substitui o candidato `5802b16a` (2.1.2), cujo resultado não foi preenchido.

## Sessão

- Data/hora:
- Personagem: BUBUROSTO
- Roupa:
- Câmera:
- Configuração gráfica:
- Userdata limpo: [ ] sim / [ ] não
- Perfil `gl_compatibility`: [ ] sim / [ ] não

## Roteiro (marcar cada item)

- [ ] 1. Surface direta — Passou / Falhou — Capturas:
  Observações:
- [ ] 2. Prone direta — Passou / Falhou — Capturas:
  Observações:
- [ ] 3. `chest_close → prone` — Passou / Falhou — Capturas:
  Observações:
- [ ] 4. `low_front → prone` — Passou / Falhou — Capturas:
  Observações:
- [ ] 5. Entrada inicial em rear, chair e stand_lean — Passou / Falhou — Capturas:
  Observações:
- [ ] 6. Interações orais — Passou / Falhou — Capturas:
  Observações:
- [ ] 7. Apresentação e posicionamento — Passou / Falhou — Capturas:
  Observações:
- [ ] 8. Dent por lado (agarrar cada nádega/seio separadamente) — Passou / Falhou — Capturas:
  Observações:
- [ ] 9. Mão dela seguidora + mãos a 100% de opacidade — Passou / Falhou — Capturas:
  Observações:
- [ ] 10. Mãos flutuantes do parceiro (`chest_close` + prone) — Passou / Falhou — Capturas:
  Como a flag `partner_hands` foi ligada no aparelho:
  Observações:
- [ ] 11. Transição de pose (fade vs blend de câmera ~2,4 s) — Passou / Falhou — Capturas:
  Observações:

## Os pontos que não podem passar

- **Entrada da peça (headless: 0 falhas na R7):**
  Nasce limpa no aparelho, inclusive nas orais? [ ] sim / [ ] não
  `rear`/`chair`/`stand_lean` nascem com profundidade ~0,082–0,086? [ ] sim / [ ] não
  Notas:
- **Surface (headless: tronco direto +0,09, faixa < −0,02):**
  Tronco no aparelho é de costas (negativo) ou continua quase plano?
  Notas:
- **Prone (headless: re-mira 35,6° → 5,4°; direta y 0,106):**
  Quadril no aparelho é bruços baixo ou elevado?
  Notas:
- **Marginal da BUBUROSTO (headless: `chest_close → stand_lean` dy 0,117 vs limiar 0,12):**
  Passa no aparelho? [ ] sim / [ ] não
  Notas:
- **G6 a vigiar (headless: máx. observado 153,8 µs vs portão 160 µs):**
  Engasgo ou queda de fluidez no aparelho, sobretudo em `stand_lean`? [ ] sim / [ ] não
  Notas:
- **Mãos a 100% de opacidade (mudança visual intencional, sem validação no aparelho):**
  Fica natural? [ ] sim / [ ] não
  Notas:

## Comportamento que o headless não previu

-

## Decisão (só depois do teste)

- [ ] Homologar o `cc9f95c`
- [ ] Precisa de correção — qual:

## Depois do aparelho

Sequência decidida: validar no S25 → consolidar a Fase 2, incluindo a
suíte postural própria da BUBUROSTO (`BUBUROSTO_POSTURAL_SUITE_DESIGN.md`,
rascunho para aprovação, não implementado) → só então a fase de features
(magnitude + escada + P-5; fluido como estado do loop; menu +
jogabilidade) e, depois, a Fase 3.
