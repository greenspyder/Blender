# Integração volume+babado+barriga+patch — malha limpa (2026-12-15 noite)

Base `cdca12b`, GLB limpo v2 `4cb1194b…`. Combinado integrado
`b52a3ef7…` (11.295.604 B), corretivos velhos seguem desligados.

## Ordem medida (sem conflito)
1. **Volume v5** (`construir_variante.py --preset v5`, reproduz sha
   `8b259523…`): campo lateral+posterior baixo em body.011/body.010/
   dress.001 + transferência DEF-thigh→DEF-ass. Largura y=0,95
   0,403→0,452; massa ride/boner volta, babado menor.
2. **Barriga+patch** (`build_combinado.py` sobre o passo 1): patch
   autorado na superfície já alargada, pesos DEF-ass copiados na prim
   duplicada; assert nádegas deslocamento 0 e peito H16 <2 mm passam.
   Ajustes de integração: (a) normais suaves da barriga restritas
   (y<1,0 só centro |x|<0,06) p/ não sobrescrever as normais do volume
   nas bandas; (b) campo da cintura também em dress.001/body.010
   (vestido tinha 0,238 na cintura contra corpo 0,264 — cliparia);
   (c) seleção do patch |x|<0,019/0,014 (124/24 faces, antes 130/22).
   Cintura 0,233→0,264, umbigo legível, patch relevo+interior rosado
   (≤3,3 mm, sem cratera).

## Leitura das folhas (8 poses, jogo+forma sem roupa, vestida; Blender d9bda5d ao lado)
- base/amazon/titjob: bandas largas/redondas, sulco presente, patch
  rosado discreto legível no zpost/zfrontal; perfil projeta.
- ride/boner: massa posterior de volta, pontinha lateral menor mas
  presente; facetas claras no topo (luz forma).
- Restam nomeados: linha da dobra reta na base + cunha central pequena;
  rolo/faixa na cintura (reduzido, não zerado; forte no posterior
  amazon/ride); prateleira sob a massa na `ass`; cintura ainda pinçada
  em razão ao quadril novo (0,264/0,452=0,58 — dose da barriga foi
  medida contra o quadril antigo; subir a dose é decisão de julgamento
  na folha, não aplicada em silêncio); câmeras blow/cum não enquadram
  a pelve (patch não julgável nelas); sem print Blender
  boner/titjob/blow/cum (declarado nas folhas).
- Vestida: sem clipping novo cintura/quadril; saia atravessando coxa
  na `ass` segue (pré-existente).
- S25 não provado; 0.1 aberto; julgamento de Lucas nas folhas
  (scratch `integracao-vol-barriga-2026-12-15/folha_combinada_*.png`).
