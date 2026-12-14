# Receita coordenação âncora patch ride — peça×pelve v17 (2026-12-14, scratch, sem empilhar GLB)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Estado medido (v16 → v17, inalterado no patch)
- Patch ride `Plane_001` (2844 verts, BoneAttachment sem skin, pai
  `PelvisPlaneAttachment`): vert mais próximo da âncora a 109–129 mm.
  Abertura tangencial cap 8 mm = **disp 0/2844 honesto no normativo**
  (v17 confirma todos k, axial 0). Não é falloff, é ancoragem.
- Amazon patch `pussy` atua (v17 disp 64–529/1888, axial ≤1,5 mm, sem
  cratera). Ass sem patch na fonte, declarado.

## O que a pelve precisa aplicar DE VERDADE (DIAG ≠ aplicado)
1. **Reancora estrutural**: prender o attachment do patch ride à âncora
   da peça (`piece_anchor_world`, coordenada de superfície da pelve),
   não offset fixo — vetor medido v17 por k varia com a pose: mundo
   k0/k2 (+94,0, −72,3, −10,0), k1 (+100,0, −80,5, −10,1),
   k3 (+87,2, −64,9, −9,8) mm; local pai k0/k2 (−4,6, −81,6, +74,9),
   k1 (−4,6, −95,7, +72,0), k3 (−4,6, −67,3, +76,0) mm. Offset fixo
   só aproxima o k médio; a variação (±7 mm mundo, ±14 mm local pai)
   é maior que o cap de abertura (8 mm).
2. **Densidade/desenho perto da âncora**: reancorado (DIAG simulado),
   a abertura cap 8 mm desloca só 18–22/2844 verts — patch esparso
   perto da âncora. Abertura que lê no render sem roupa pede
   densidade/desenho da frente pelve na âncora, não só translação.
   Critério de aceite sugerido p/ pelve: render sem roupa (DIAG
   rotulado ou normativo sem casaco cobrindo) com abertura legível na
   boca + disp/axial medidos, não só translação aplicada.
3. Depois de reancorado, a abertura atua sem mudança: falloff axial
   centrado no s do vert mais próximo, tangencial cap 8 mm,
   R_boca = R(0) envelope (v17 ride gap1,185 ≈ 23,8–24,3 mm), axial ≈0,
   nunca cratera. Canal v17: capacidade 170 mm, bend_w proporcional
   ao dot eixo/inward (ride k0/k2 ≈0,037, canal quase reto), R(s) =
   gap·r_env(s)·perfil(s) com r_local definição v16 — camada da
   peça/canal, a pelve não precisa mudar nada disso. Dose alpha/gap
   é decisão de Lucas, só comparação nas folhas, não presumir na
   receita.

## O que é só DIAG simulado nesta frente
- Combo `ride_v17_a1_g1185_reanc_diagT`: translação do patch pelo
  vetor medido, **só DIAG rotulado, nunca normativo** (disp 18–22/2844
  cap 8 axial 0). Prova que a abertura atua após reancora; não prova
  que o desenho lê certo.
- Normativo ride segue disp 0 declarado até a pelve aplicar de verdade.

## Coordenação por receita/hash (nenhum GLB empilhado, sem duplicar)
- Base v16: RELATORIO `55e610f0924657e0c7667465563350680774d28f5a0bacd4feebd6763d44c552`,
  RECEITA `0387d422c559011730e352291c335b9f168dd9802aed44e94af5c9d35320e217`.
- Pelve v16 viva na leitura (sem RELATORIO/DONE fechado), costura v18
  viva (só BRIEF), nádegas-domo-entradas v1 viva, panties v12 build
  `8d92887318ce4f94850340378dee0d4f7bc8d417bf6b5a750f5ea54967286c67` —
  hashes registrados em `out/fontes.json`, coordenação só por esta
  receita, nenhum GLB de pelve/costura/panties/nádegas empilhado aqui.
- Panties/costura/nádegas não mudam a âncora; se a pelve mover a
  superfície, re-medir o vetor antes de aplicar. Hide normativo só
  `dress_001*`+`panties_001*` (panties ausente nesta fonte, hide_counts
  nos JSON), `body_010*` nunca normativo, DIAG rotulado.
- Lucas/PC/S25 portão final. Sem integração/commit/push nesta frente.
