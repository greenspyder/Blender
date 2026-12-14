# Receita coordenação âncora patch ride — peça×pelve v15 (2026-12-14, scratch, sem empilhar GLB)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Problema medido (v14 + v15 probe ride)
- Patch ride `Plane_001` (2844 verts, BoneAttachment sem skin, pai `PelvisPlaneAttachment`):
  vert mais próximo da âncora a 109–129 mm, centroide a 215–231 mm (v14; v15 probe k0–k3:
  119,0 / 128,7 / 119,0 / 109,1 mm). Abertura tangencial cap 8 mm = disp 0 honesto no
  normativo — não é falloff, é ancoragem.
- Amazon patch `pussy` offset 29–43 mm, disp atua (30–441/1888). Ass sem patch na fonte.

## Receita para a frente pelve (não aplicar aqui, nenhum GLB empilhado)
1. Reancorar o patch ride na âncora da peça (`piece_anchor_world`, coordenada de
   superfície da pelve), não no centroide do patch: transladar o attachment/malha pelo
   vetor `reancora_vec_mm` medido por k no JSON v15 (mundo) /
   `reancora_vec_parent_local_mm` (local do pai `PelvisPlaneAttachment`).
   Probe ride: mundo ≈ (+87…+100, −65…−80, −10) mm; local pai ≈ (−4,6, −67…−96, +72…+76) mm.
   Vetor varia com k (pose), logo a reancora certa é estrutural (attachment preso à
   superfície/âncora), não offset fixo — offset fixo só aproxima k médio.
2. Depois de reancorado, a abertura v13–v15 atua sem mudança: falloff axial centrado no
   s do vert mais próximo, deslocamento tangencial cap 8 mm, R_boca = R(0) local
   (v15: ≈22,6 mm ride gap 1,185), nunca cratera (axial ≈0).
3. Prova nesta frente: combo `ride_v15_a1_g1185_reanc_diagT` — translação simulada
   DIAG-only rotulada, nunca normativo. Normativo ride segue disp 0 declarado até a
   pelve aplicar de verdade.
4. Coordenação por receita/hash: pelve v14 BRIEF `c781d9df…` (sem RELATORIO fechado na
   leitura), costura v14 stats `00e75572…` + spec ride d55 `41b043a7…`, panties v12
   build `8d928873…` (hashes completos em `out/fontes.json`). Panties/costura não
   mudam a âncora; se a pelve v15+ mover a superfície, re-medir vetor antes de aplicar.

## Limites
- Reancora simulada prova que a abertura atua, não que o desenho da pelve lê certo —
  leitura visual é da frente pelve com V30 lado a lado, sem roupa, hide só
  `dress_001*`+`panties_001*` (panties ausente nesta fonte, declarado).
- Lucas/PC/S25 portão final. Sem integração/commit/push nesta frente.
