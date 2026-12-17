# Loop b715df4e — patch rosa no GLB, mãos longas, lados/diagonal suaves

Base: `b715df4e`. Critério: folha ref b1/81 em cima,
antes/depois mesma câmera/luz, sem roupa; só sobe se ganhar
visivelmente da base sem regredir patch/mãos/canal.

## Diagnóstico e variantes renderizadas
- Base: patch lia blob vermelho escuro no zoom/palco; mãos
  pálidas/fragmentadas; lados pontiagudos na fechada; diagonal
  da face inferior e fio preto sob o patch ainda liam.
- candA: cor do patch no GLB força 0,75 — clareou, mas o centro
  ainda lia escuro no palco.
- candB: cor do patch no GLB força 1,0 — rosa pálido mais perto
  de b1/81, centro ainda mais escuro que a borda.
- candC: patch candB + mão escala 1,18, curl de sample
  -0,08/-0,12/-0,08, alvo medial/baixo/trás, `DEF-ass`
  0,85/0,86/0,83 e coxas mais juntas — dedos longos visíveis,
  lados mais estreitos e fio mais curto; perfil ficou pontudo.
- candD: refino do candC (mão 1,12, curl -0,04/-0,06/-0,04,
  `DEF-ass` 0,86/0,87/0,84, alvo intermediário, contato sob os
  dedos mais fraco e normal radial inferior 0,26 com envelope
  mais largo). Ficou candD.

## O que mudou
- `hibana.glb` via `editar_patch_cor.py` (reproduz a partir da
  base, mesmo tamanho de arquivo): COLOR_0 visível do patch
  (alfa > 0,35) de RGB médio (0,533; 0,259; 0,260) para
  (0,797; 0,487; 0,472), preservando alfa/posição/morph/pesos;
  COLOR_0 do canal vaginal de (0,520; 0,270; 0,290) para
  (0,780; 0,520; 0,520), sem dobrar o escurecimento do material.
- `hibana_opening.gd`: punho -0,26/±0,15, `DEF-ass`
  0,86/0,87/0,84, coxa giro ±0,14 e escala 0,98, cintura 1,04,
  adução maior, curl de sample negativo cancelando parte do curl
  da base_pose, mão escala 1,12.
- `pose_stage.gd`: alvo das mãos x142/y972/z-102 mm.
- `buttock_sulco.gd` (opening): contato sob os dedos centrado
  ax0,150/y0,925 e mais fraco; envelope radial inferior mais
  largo e normal 0,26 na base e no morph.

Leitura da folha inteira: patch rosa pálido em vez de blob
vermelho, dedos mais longos/agrupados descendo a lateral, lados
menos pontiagudos, diagonal mais suave e fio mais curto.
Residuais honestos: mãos ainda pálidas/fragmentadas contra
b1/81, diagonal ainda lê no zoom/palco, fio segue sob o patch,
patch ainda blob no zoom máximo/palco. Não é fechamento de
bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x143/y876 mm, indicador x135/y892,
mindinho x160/y890, polegar x110/y950.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
