# Roteiro Galaxy S25 — ROSE 1.4.10 Phase 2.2, candidato cc9f95c (R7)

Commit: `cc9f95c`
ZIP: `ROSE_1_4_10_Phase_2_2_Candidate_cc9f95c.zip`
Tamanho: 43.979.558 bytes (273 arquivos)
SHA-256: `952109ad8d86006a0ffebf501736673167c5f9d82a03b18c30556e1e3548c90c`
Godot: 4.7.2.stable.official.ed1daf0bf
Status: **candidata, ainda não homologada**.

Adaptado de `phase-2-1-2/S25_ROTEIRO_2_1_2.md` (candidato `5802b16a`).
**Este ZIP substitui o `5802b16a`** — inclui tudo desde ele (79 commits) e o
`S25_RESULTADO_2_1_2.md` não foi preenchido: fica superseded.
Relatório headless: `phase-2-2/VALIDATION_2_2.md` (R7 fechada, regressão
12/12 por corrida, 0 `SCRIPT ERROR`, G5 média 32,53 mm PASSA, G6 110,0–139,5 µs PASSA).

## Antes de começar

- Instalar o ZIP acima, sem misturar arquivos de outra build.
- Conferir o SHA-256 do ZIP antes de instalar.
- Anotar personagem (BUBUROSTO), roupa, câmera e configuração gráfica em
  cada captura e vídeo.
- Usar userdata limpo, perfil `gl_compatibility`, como no roteiro anterior.

## Roteiro curto e controlado

1. Surface direta.
2. Prone direta.
3. `chest_close → prone`.
4. `low_front → prone`.
5. Entrada inicial em rear, chair e stand_lean.
6. Interações orais.
7. Apresentação e posicionamento.
8. **Dent por lado (novo na R7):** agarrar cada nádega e cada seio
   separadamente — o dent aparece só no lado agarrado, sem vazar para o
   outro lado?
9. **Mão dela como seguidora (novo na R7):** no oral, a mão dela segura a
   haste com uma mão só (a L do jogo, curl 0,82)? As mãos aparecem a 100%
   de opacidade (mudança visual intencional, sem validação no aparelho)?
10. **Mãos flutuantes do parceiro (novo na R7):** no titjob (`chest_close`,
    V11) e no prone (V4), as mãos de apresentação são as flutuantes do
    parceiro, e as mãos dela ficam onde estão (lados do corpo / chão)?
    **[A CONFIRMAR] — a flag `partner_hands` é default off e não há
    interruptor na interface nem setter no código do checkout
    (`adult_interaction.gd:2832`, só a declaração `var partner_hands:=false`);
    confirmar como ligá-la no aparelho antes de rodar este item — sem ela,
    o item fica só no headless.**
11. **Transição de pose:** ao trocar de pose, o aparelho faz fade de tela
    ou blend de câmera de ~2,4 s? (No código, `select_position` faz blend
    de câmera, não fade explícito — [A VERIFICAR] antes de implementar o menu.)

## Os pontos que não podem passar

- **Entrada da peça (headless: 0 falhas na R7 — era 21 → 24 no 5802):**
  a entrada nasce limpa no aparelho, inclusive nas orais? `rear`/`chair`/
  `stand_lean` continuam nascendo com profundidade ~0,082–0,086?
- **Surface:** o tronco no aparelho é de costas (negativo) ou continua
  quase plano, como o +0,09 medido no headless?
- **Prone:** o quadril no aparelho é bruços baixo ou elevado? O teste
  atual aceita bruços baixo; ele não demonstra a versão elevada. A
  re-mira do prone (35,6° → 5,4° no headless, direta y 0,106) se confirma
  no aparelho?
- **Marginal da BUBUROSTO:** `chest_close → stand_lean` dy 0,117 vs limiar
  0,12 — só 3 mm de margem no headless. No aparelho, esse caso passa?
- **G6 a vigiar:** o máx. observado até aqui é 153,8 µs (verificador do
  item 3, `stand_lean`) contra o portão de 160 µs. Há engasgo / queda de
  fluidez no aparelho, sobretudo em `stand_lean`?
- **Mãos a 100% de opacidade:** a mudança visual intencional do item 2
  fica natural no aparelho, ou as mãos chamam atenção demais?

## Registrar

- Capturas e vídeos de cada item do roteiro.
- O que passou e o que falhou, com os mesmos termos do relatório
  (`VALIDATION_2_2.md`).
- Qualquer comportamento que o headless não previu.

## Depois do aparelho

- Só então decidir se o `cc9f95c` será homologado ou se precisará de
  uma correção.
- Antes da Fase 3: a BUBUROSTO precisa da sua própria suíte de
  fidelidade postural. A suíte atual roda na Rosé por omissão e os
  bons números de postura não comprovam a BUBUROSTO.
- Sequência decidida: validar no S25, consolidar a Fase 2 com validação
  postural específica da BUBUROSTO, só então a fase de features
  (magnitude do estímulo + escada de reações + marcadores P-5; fluido
  como estado do loop; menu + jogabilidade) e, depois, a Fase 3.
