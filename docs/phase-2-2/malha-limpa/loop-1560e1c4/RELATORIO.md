# Loop 1560e1c4 — mãos mais cheias na lateral da coroa

Base: `1560e1c4`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base.

## Variantes renderizadas e lidas
- candA (ficou): mão 1,22→1,32, curl -0,08/-0,10/-0,08→
  -0,05/-0,07/-0,05, giro da mão no puxão -0,10/±0,10→-0,18/±0,14,
  alvo do punho x132/y990/z-70→x148/y985/z-88 mm. Mãos abertas
  mais cheias e laterais sobre a coroa, dedo longo descendo a
  lateral como ref 81, menos garra pequena no centro.
- candB: dose do campo opening 0,38→0 — diagonal quase igual e
  sulco lavou; descartada/revertida.
- candC: patch/interior mais pálidos por escala de albedo — cor
  não mudou na folha (lóbulos vermelhos nas coxas internos são
  superfície do patch, não nó isolável); revertida.
- Isolamento por nó (dress/body_010/panties/patch/canal) não
  removeu diagonal nem lóbulos: são superfície da pele/patch.

Leitura da folha inteira: ganho nas mãos abertas/fechadas e no
perfil (mão mais perto da massa). Residuais honestos: mãos ainda
pálidas/fragmentadas contra b1/81, diagonal ainda lê no zoom,
fio preto segue sob o patch, patch ainda blob/lóbulos vermelhos
nas coxas, asa fechada ainda existe. Não é fechamento de
bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x140/y844 mm, indicador x129/y864,
mindinho x164/y857, polegar x103/y934.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
