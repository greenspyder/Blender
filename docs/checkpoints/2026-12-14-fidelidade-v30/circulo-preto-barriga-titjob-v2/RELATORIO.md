# Círculo preto barriga titjob v2 — re-medição no candidato unificado v11: o círculo não lê mais (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-v2-2026-12-14/`, sem integração/commit/push; proj-hibana/protegidos intocados, H16 perfeito não iterado, pré-tL, vestido ok. Nascimento checkpoint kit v3 (`gerar_frente_v3.py --validar --estrito` ok, plan/run, etapa manual de julgamento visual; checkpoint.json/DONE nunca editados à mão). Godot 4.7.2 Xvfb opengl3, projeto scratch próprio, um Godot neste projeto conferido via `/proc`, reimport exit 0 (`.scn` mtime posterior ao GLB), render exit 0, 24 renders, 0 SCRIPT ERROR.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Base coordenada (trio)

Na verificação de fontes, **trio incompleto nos dois**: corpo-unificado-v11 e barriga-umbigo-v9 sem `RELATORIO.md`, sem folha em `sheets/` e sem `MANIFESTO*`. Logo: nenhum GLB paralelo empilhado; o candidato v11 `f18f018a72d6ef445980e3f023794fbadf1b356cb989d43f0d526579c3df677f` (hash conferido na origem e na cópia local) foi usado **só como base de re-medição declarada** (offline/receita + render na cópia), não como fonte fechada. Barriga v9 (`zM` `dd2e392c…`) auditada offline, não empilhada. V1 verificada por hash (RELATORIO `8b924c93…`, folha_fix `277cbf30…`, folha_v30 `4fa2775b…`, MANIFESTO `50f0a7f5…`, cage `5d7bb3dd…`).

## Hide — equivalência declarada (ressalva da v1)

Nomes reais no GLB (cage, v11 e zM idênticos): `dress.001*` = 10, `panties.001*` = 1, `body.010*` = 10, `body.011*` = 1; padrões com underscore (`dress_001*`/`panties_001*`/`body_010*`) casam **0 no GLB cru**. O Godot sanitiza `.`→`_`: no probe, normativo ocultou `dress_001*` 10 + `panties_001*` 1 = **11** (+3 `pelve_decal_*` de outra pose), e `body_010*` 10 só na variante `diag_sem_body010` rotulada DIAG. Ou seja, o `dress.001*`/`panties.001*`/`body.010` escrito na v1 é o nome GLB do mesmo conjunto do normativo do ciclo (`dress_001*` + `panties_001*`, nunca `body_010*` normativo) — equivalência de conjunto, sem divergência; nada corrigido silenciosamente.

## Resultado: antes × depois no v11

Pose titjob OH, morphs/luzes/peça do `render_v11` (helper_domo 1, protoV6 1, protoV3 0, corr_torso 0), shader só da receita (`proj/navel_v2.gdshader`, sem campo squeeze): centro posado medido offline por skinning (0; 0,415; 0,093), sigma x42/y50 mm, gate z 30–70 mm e y<0,50–0,54 (peito posado y≥0,57 fora do gate).

| variante | px escuros zoom barriga (box umbigo) | px escuros frontal* | max_local barriga/frontal vs antes | metade superior frontal | perfil |
|---|---|---|---|---|---|
| antes (dose 0) | **0** (lum_min 200,1) | 794 | — | — | — |
| antes_material (sem override) | 0 | 663 | 0,062/0,056 | 0,048 | 0,034 |
| fill10 | 0 | 787 | 0,007/0,004 | 0,0000 | 0,000 |
| fill10 + flat0,5 | 0 | 716 | 0,019/0,012 | 0,0002 | 0,001 |
| fill7 + flat0,7 | 0 | 677 | 0,025/0,016 | 0,0002 | 0,000 |
| flat0,7 | 0 | 680 | 0,023/0,015 | 0,0002 | 0,001 |

*box frontal conta sombra de mãos/peça, não é métrica do círculo. Na v1 (cage) o zoom tinha 6438 px escuros e a receita mexia `max_local` 0,077–0,126; no v11 o antes já tem 0 px e a receita mexe ≤0,025 (gate 0,30). Folha olhada: barriga lisa no antes, umbigo só como sombra suave pequena, variantes indistinguíveis, peito/pelve/silhueta intactos; `diag_ambiente_so`/`diag_sem_body010` (DIAG) não revelam mancha escondida.

Por quê (offline): o unificado já preencheu a barriga — z central rest y1,10: cage 89,3 mm → v11 100,1 mm (zM v9: 107,1 mm); ângulo da normal da barriga vs +z mediana/p90: cage 16,4°/27,6° → v11 7,0°/11,3° (zM 7,6°/11,9°). O dent largo que sombreava como círculo na v1 não existe mais nessa forma no v11; `body.011` do v11 ganhou `COLOR_0` e prims sulco, sem textura de círculo.

V30 f_080/f_083: parcial forte (close de torso, umbigo não visível); zoom de barriga e perfil **sem equivalente direto** no V30, declarado na folha.

## Decisão exata para o Lucas (não presumida)

1. **Nenhuma dose** (recomendado pelos números se o v11 fechar assim): o círculo não lê no candidato; aplicar flat só apagaria o umbigo já fraco.
2. **flat0,5 como seguro** (fill10+flat0,5, `max_local` 0,019) se o círculo reaparecer nas condições finais da titjob (shader/luz squeeze, outra pose) — receita pronta e medida, re-conferir lá antes.
3. **flat0,7**: sem ganho medido sobre flat0,5 nesta base (0 px nos dois) e apaga mais o umbigo.
4. **Patch/fenda da barriga v9 no unificado**: continua decisão das frentes donas (dose zD/zM/zE e D2 abertos); por este defeito específico, não é necessário no v11.

Lucas/PC/S25 portão final. Limites: candidato não fechado (se o GLB final mudar a barriga, re-medir); condições ≠ v1 (pose OH, luzes do unificado, sem squeeze); perfil normativo com casaco `body_010` visível (D2 aberto); nada integrado, 0.1 não fecha por isto.

## Folha e hashes

- `sheets/folha_antes_depois_v30.png` sha256 `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f` — antes × 7 variantes barriga/frontal + perfil + V30 lado a lado (olhada).
- `BRIEF.json` `a1b44be1d20361330674873452f4de6535a173565f91f1b5f35ca024783bd8fa`; `front.json` `785b39cad5fb6717d0140e52a05091068fa53fc0aa9bbe3c3a55c5e7b956573b`; `out/fontes.json` `dd3d82a780af6903a9dcca6c991007e2a853d1ab615acfdbda821c9724645f07`; `out/diag_offline.json` `f3909da38209904204c2e3439c22bfdffa07d7ce0383e85f4f06c096490b44cc`; `out/metricas.json` `44f0273fac56ab168b06532f4990559c8f90fed48a1db1e48b3aecb35040c69e`; `out/probe.json` `7866dedf0f366d6ec9eeaeb5cca21c0d13a026e8c10b63f3565c13268f337783`; `out/julgamento.md` `41673ddd0c4346d6788c3e72c911ce332a034a6b88065b4ec218899a4b8ca5e3`; `proj/navel_v2.gdshader` `8be03a82ff112c5d8cb647e188994dce4d686987ec726db4ad5b8aa7c0993b25`; `proj/render_v2.gd` `642b24dbb3612a986c5da6bc5c94d0bc0b19f939cff55f8b135a68d9c94a0c4d`; antes frontal `5ee0a91490fb19f163db7164a435a885c0bdd68e1e2998020414f0ba3f7047a4`, barriga `c773c12eee7f58b02b2958398c1a811cb42bc85f094a879e28b2e2d8ed67cb8e`; fill10_flat05 barriga `5ae0ab6bda047d12bfb5a0eb78788db32f7cca60201928142eff72a500bf83a3`, fill7_flat07 barriga `20f2387fbad5f9c904559e80b312e30909a164b2e0368706524413ab05096d2f`. Manifesto completo em `MANIFESTO.sha256`.

Aprendizado: defeito de sombreamento de dent pode morrer na base nova antes da receita — re-medir o antes na base coordenada (0 px) evita aplicar dose que só apagaria o umbigo; e nome de nó GLB (ponto) ≠ nome Godot (underscore): contar padrão com `*` nos dois lados antes de declarar hide.
