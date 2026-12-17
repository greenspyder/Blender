# Loop a579da6 — parar de empilhar campo, voltar a melhor base

Lucas (2026-12-16): a nadega so piorando; parar de empilhar campo,
comparar versoes, voltar a melhor base e reconstruir da fonte.

## Comparacao de versoes (folhas opening, mesma pose)

- `30b6804`/`cc2e6da`: silhueta pera redonda, patch coracao grande.
- `6e8ea8b`: melhor base — zoom traseiro redondo, sulco legivel,
  patch pequeno vertical, maos nas laterais com dedos p/ baixo.
- `7f32365` em diante: slab retangular, prateleira em cima, duas
  asas embaixo unindo as coxas, anus losango marrom, maos em garra.
- `a579da6`: pior leitura traseira (slab/asas), apesar das medidas.

Variante nova desta rodada (taper analitico + remap GLB) foi
renderizada, piorou (barbatanas laterais, mao flutuando) e foi
descartada sem commit.

## Restaurado sobre a ponta atual

So as pecas da nadega de `6e8ea8b`, sem perder cabelo/blush/saliva
da blow (commits posteriores em pose_stage preservados):

- `hibana.glb` de `6e8ea8b` (geometria/morph/patch daquela base);
- `buttock_sulco.gd` de `6e8ea8b` (campo daquela base, sem as
  camadas 7f32365/530b717/a579da6);
- `hibana_opening.gd` de `6e8ea8b` (curl das maos);
- `_seat_opening_hands` de `6e8ea8b` (alvo lateral, sem giro de
  punho empilhado).

## Verificacao

Prints Godot real sem roupa, mesma camera: `a579da6` zoom traseiro
slab/asas x restaurada redonda; perfil restaurado sem undercut
dentado. Folha referencia b1/81 em cima, jogo embaixo, lida inteira.
Testes PASS: blow_grossa_xray 14/14, v4_contact_limit,
internal_anatomy, teste_controles_02, male_body_toggle 9/9.
0 SCRIPT ERROR nos renders.

## Residuais honestos / proximo passo

Melhor base, nao fechou: sulco escuro largo no topo, canto inferior
ainda asa curta, patch coracao pequeno, palco 3/4 assimetrico,
mao distante flutua. Proximo passo e reconstruir da fonte limpa
(`hibana_base.blend`, pipeline malha-limpa: export -> camada1 ->
dobra -> harness, bake antes do GLB), autorando topo/baixo da
nadega e patch na fonte — nao empilhar campo analitico sobre a
casca. Sem prova no S25; 0.1 segue aberto.
