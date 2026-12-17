# Loop 851bfe04 — mãos cheias, lados em arco, diagonal suave

Base: `851bfe04`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base sem regredir
patch/mãos/canal.

## Variantes renderizadas e lidas
- candA: `DEF-ass` 0,84/0,86/0,84→0,90/0,82/0,90, giro da coxa
  0,04→0,06, `DEF-thigh` 0,95→0,92, mão 1,06→1,14, curl de
  sample -0,20/-0,24/-0,20→-0,16/-0,19/-0,16, alvo do punho
  x124/y948/z-82→x132/y958/z-90 mm, normal radial inferior
  0,82→0,95, patch/interior mais pálidos — mãos mais cheias e
  agrupadas, lados em arco.
- candB: + `DEF-ass` 0,94/0,78/0,94, `DEF-thigh` 0,90, mão
  1,18, normal radial 1,08, patch/interior ainda mais pálidos.
  Ficou candB.

Leitura da folha inteira: mãos descem mais cheias/agrupadas pela
coroa, lados aberta/fechada em arco mais redondo e asa fechada
menor, diagonal mais suave, patch um pouco menos blob. Residuais
honestos: mãos ainda pálidas/fragmentadas contra b1/81, diagonal
ainda lê no zoom, fio preto segue sob o patch, patch ainda blob
no palco/zoom máximo, asa fechada ainda existe. Não é fechamento
de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x118/y857 mm, indicador x110/y874,
mindinho x140/y873, polegar x89/y947.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
