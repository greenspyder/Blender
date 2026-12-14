# Panties/pele v11 — pesos do painel idênticos/blendados aos da pele em vez de offset (scratch, sem commit/integração, D2/dose/família não decididas)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Versão 0.0.10 (não 0.1/0.2), antes de cloth, frente de baixa prioridade de
render (offline primeiro). Checkpoint kit v3 (gerar_frente_v3, validar
--estrito ok, biblioteca única via PYTHONPATH infra-checkpoint-frentes;
plan/run executou 01_fontes→04_folha, 05/06 manuais marcados após olhar).
Nada commitado/pushado/integrado; `proj-hibana`/protegidos intocados; um
Godot por projeto via /proc; reimport conferido (.scn v11h 17:17 UTC >
GLB 17:07 UTC). Base v10 verificada por hash (RELATORIO
`0b9c46d92776598b0337345af8b4d615de22bcacf0005bec577599164a033163`, folha
`2596e1d163471b9c3bbf0b60cc8a64e76d96e81b10ed78c76a279927fa949ef4`,
manifesto `ce12d3b387b97dba68f310e5c58cc391ce028a9897fe620c8c2326690e9156b0`
472/472): offset painel v10j mancha rear 1341→951 sem estreitar cunha
16488→16459, furos below persistem (2968→4123), painel ruga/bainha, duas
massas não leem, D2 limite. Coordenação: pelve-v13 sem RELATORIO_V13
(último V12), nadegas-costura-v13 sem relatório, corpo-unificado-v11 só
checkpoint.json — nada empilhado; base segue cadeia v8h/v8i/v9a/v10j.

Referências profissionais:
- Roupa que senta no corpo copia pesos com Data Transfer, mapping Nearest
  Face Interpolated (evita pesos espetados), limite 4 influências +
  normalize: https://wiki.divineskins.gg/en/docs/genshin-impact/models/weight-painting
- Alinhar influências da roupa às do corpo sob ela p/ mover em uníssono;
  transferência Nearest Face Interpolated; blur da linha central onde a
  roupa pende solta: https://github-wiki-see.page/m/rgd87/XIVGuide/wiki/Weight-Painting
- Nearest-surface acerta onde toca e erra onde pende; difusão de pesos faz
  bainha pendurada seguir a perna sob ela sem trocar de lado:
  https://jessyleite.dev/posts/voxel-weight-transfer/
- Transferência robusta: closest point na superfície + interpolação
  baricêntrica + limiares de distância/normal + inpainting laplaciano p/
  regiões sem match: https://deepwiki.com/sentfromspacevr/robust-weight-transfer
- Surface (nearest point + interpolação do triângulo) é o método inicial
  p/ roupa próxima ao corpo; partes soltas (bainha) fora do shrinkwrap:
  https://superhivemarket.com/products/weight-transfer-addon/docs e
  https://whiteoakstables.net/share/blender-clothing-skill.txt

## Veredito (olhado folha rear/below sem+com, DIAG, zoom, titjob/base)

**NÃO FECHA no normativo — pesos substituem o offset no below e igualam no
rear sem estreitar a cunha, mas furos persistem e duas massas não leem.**
Sem roupa (hide só `dress_001*`+`panties_001*`, 11 nós, `body_010*`
presente): v11h (base v8h pré-offset, alpha 1, bainha blend, centro
preservado) mancha lateral rear **1038 px** (v9a 1341, v10j offset 951) com
cunha central 16365 ≈ v10j 16459 — pesos sem nenhum offset quase igualam o
offset de painel de 55 mm no rear. No **below**, onde o offset piorava,
pesos ganham claro: lateral **1531 px** (v9a 2968, v10j 4123) e a
ruga/bainha ciano levantada do v10j some no zoom; furos triangulares
persistem menores. Bainha blend é decisiva: v11i (bainha idêntica, sem
fade) below 2358 vs v11h 1531. Blend parcial v11j (alpha 0,55) below 1520 /
rear 1062 ≈ v11h com edge menor (1,94). Outra família v11k (v8i) pior
(rear 1289). Sobre offset: v11l (v9a+pesos) rear 1122/below 1657;
**v11m (v10j+pesos, empilhado declarado) é o menor nos dois: rear 924,
below 1344**, edge 2,93 — offset+pesos somam, mas é empilhar as duas rotas.
Sem preservar o centro, v11n rear cai a 737 mas a cunha estreita
(central 15205, −7%) e o below explode (5108): a borda central do painel
seguindo o domo abre embaixo. Com roupa (complemento): dress ainda fura;
DIAG dress lateral below v11h 20482 / v11m 23211 vs v10j 33376 (o casaco
segue p/ perto do dress mesmo sem pesos no dress; v11o com dress alpha
0,55 não muda o sem-roupa e não foi o gargalo). DIAG pele v11h rotulado:
dois lobos+sulco intactos. Regressão titjob/base (pesos são globais):
visual quase idêntico à ref v9a, IoU silhueta 0,993/0,998, erro médio
0,0052/0,0003, `max_local` 0,5001/0,1513 localizado na bainha — não quebra,
mas não é t=0 como morph. **Limite D2 inalterado:** painel seguindo a pele
continua lendo saia; duas massas não fecham por pesos nem offset sem
critério do que `body_010*` é no normativo. Não integrar; família/dose
(v11h puro × v11j blend × v11m empilhado) é julgamento do Lucas no print.

Folha: `folha_ass_antes_v9a_v10j_v11_semroupa_comroupa_diag_titjob_base_v30.png`
(4320×3818, quadros 540px, sha256
`9292640261ca1547ff70bacca7415cb8e7a31fb86a7fa01ce36da7a133d1d9b5`,
cláusula literal em linha única) + zoom
`zoom_painel_bainha_v10j_v11hbe_rear_below.png`
(`e77be54b0275e94d0532b348a5a51778f289072769a9be82b8b2e1f715c11e84`).
V30 f_077/f_020 **sem equivalente direto** da `ass` (rotulado). Renders 40
+ DIAG 6; referências antes/v9a/v10j copiadas p/ `ref_v10/` (mesma
câmera/luz, declaradas).

## O que o v11 tentou (antes de cloth)

Transferência de pesos pele→painel no bind: nearest-face interpolated
(triângulo mais próximo da pele posterior + baricêntrico, top-4,
normalize), alpha função só do bind (posterior, y 0,74–1,20, |x|≤0,26),
bainha blend suave (alpha→0 em y 0,80–0,92, borda solta volta ao original),
centro preservado (alpha→0 |x|<0,03–0,07, cunha por construção),
correspondência **restrita ao lado dominante** do vértice (ver aprendizado
1). Pele/panties intactas; dress só v11o. Iteração 1 ingênua (v11a–g, sem
lado/centro, janela larga) ficou só offline como evidência negativa: edge
p95 10,5–16,4, disp. máx 234 mm — não renderizada. Iteração 2 (v11h–o)
renderizada. Diagnóstico prévio: painel a 43–95 mm (mediana por prim) da
pele no bind — bainha/painel solto, não shell justo; divergência de pesos
wL1 mediana 0,45 no painel (0,34–0,84 por prim).

## Métricas (build_v11.json/metricas_render.json)

- Pesos: wL1 painel mediano 0,45 → v11h 0,189 (p90 0,898: centro/bainha/
  bordas de janela por construção), v11i 0,105, v11j 0,299, v11n 0,134.
  Distância painel→pele fonte mediana 69,2 mm.
- Casaco sulco/edge p95: v11h −10,6/2,01, v11j +4,9/1,94, v11k −0,5/2,07,
  v11l +25,9/2,30, v11m +137,3/2,93, v11n +42,4/2,07 (v9a +52,9/2,26,
  v10j +142,3/2,99). Pele intacta (sulco/edge das bases).
- Costura: 2728 pares coincidentes, separação med/p90/máx **0,0/0,0/0,0
  mm** em todas as variantes (alpha/correspondência função do bind).
- Disp. casaco vs base: ass p95 v11h 28,6 / v11j 15,3 / v11m 22,3 mm;
  base p95 3,4 / titjob p95 5,7 mm (v11h; máx 13,4/18,6) — regressão
  pequena mas real, declarada. Render `max_local` vs v10j rear
  0,34–0,43, below 0,52–0,65 (mudança localizada real, não leitura).
- Manchas laterais px rear: antes 187, v9a 1341, v10j 951, v11h/i/o 1038,
  v11j 1062, v11k 1289, v11l 1122, v11m 924, v11n 737. Below: antes 541,
  v9a 2968, v10j 4123, v11h/o 1531, v11i 2358, v11j 1520, v11k 1913,
  v11l 1657, v11m 1344, v11n 5108 (métrica fraca, inclui coxa; olho
  confirma furos menores). Central rear: v11h 16365, v11n 15205.
- Poke assinado segue fraco como portão (47–87 nas variantes sem correlação
  com px); olho + px mandam. Portão `max_local` acima.

## Estados de roupa / hide (probe_v11.json)

Sem roupa = hide só `dress_001*`+`panties_001*` (11 nós/variante), nenhum
`body_010*` normativo. DIAG pele v11h oculta `body_010*` (9 nós) só no
diagnóstico rotulado; DIAG camadas dress=vermelho/panties=verde/pele=azul/
casaco=amarelo. Câmeras hip rear 1,05 m / below post 0,85/up −0,65, mesmas
do v7–v10.

## Aprendizado / resíduo (sem decidir D2/dose/família)

1. **Nearest-face ingênuo cruza o sulco:** a borda central de cada painel
   (x≈±2 mm) carrega pesos do seu lado (ass.R no painel direito), mas o
   triângulo de pele mais próximo pode ser do domo oposto — copiar troca o
   lado, disp. 165–234 mm, edge 15,66. Correspondência tem de ser
   restrita ao lado dominante (ou difundida, voxel/laplaciano); é o
   análogo local do "perna troca de lado" das referências.
2. **Pesos ≈ offset no rear, pesos ≫ offset no below:** o fechamento do
   integral/offset deslocava o painel 70–130 mm e estreitava a cunha;
   seguir a pele fecha o below (4123→1531) preservando a cunha
   (16459→16365) porque o painel passa a acompanhar a dobra em vez de ser
   empurrado contra ela. Mancha rear residual (~1000 px) não é mais
   divergência de pesos: é o painel dentro da pele posada em região larga
   (bind 43–95 mm de distância, morph `corr_hip_flex_ass` da pele sem
   equivalente no painel) — clearance local não resolve, como no v10.
3. **Bainha idêntica é pior que bainha blendada** (below 2358 vs 1531):
   borda solta seguindo a coxa 1:1 abre furo; fade p/ o original na borda
   é a rota profissional (parte solta blendada do que toca o corpo).
4. **Centro é tradeoff estrutural:** copiar até a borda central melhora o
   rear (737) e destrói below/cunha (5108/15205). Preservar centro é
   decisão de cunha, não detalhe de janela.
5. Pesos são globais: regressão base/titjob pequena (p95 3,4/5,7 mm) mas
   não-zero — diferente de morph t=0; qualquer integração tem de julgar as
   outras poses, não só a `ass`.
6. Próximo passo honesto segue decisão: D2 + família/dose do Lucas
   (v11h pesos puros × v11j blend × v11m offset+pesos); depois cloth.
   Se seguir sem D2, o resíduo rear pede morph da pele espelhado no painel
   (`corr_hip_flex_ass` transferido como shape key, rota das referências
   de shape-key transfer) — não mais offset nem mais alpha.

Hashes integrais dos GLB renderizados: v11h
`cda86c66c58bbbc4ceb73cdded2eca03711af34d1e78f363cab96d7f3f766380`, v11i
`b867c6b39bd95ca1c81b1e292c3aec2c19fdb79a7f987c9b98aa8185852edc3f`, v11j
`464aab3839e2c0e897ad374dd283970ba02bf3bcb1707d0904cf1fdc8a6006c1`, v11k
`b9995137b98cd41c71368e059c6d25e70c2b30b40b743b171b022611ac04cbd4`, v11l
`180120c6ff78c527850a04bc25f98f2c930a4fb3fd73478629fbe74761ef631a`, v11m
`f4f1ad250bc9725f024ad64d51c93857ed3defae836773c1b65d54509093e66e`, v11n
`341417b2a4930e9da4e95e4e4ab536331763edb177ff768b44862f9cec60c70a`, v11o
`b9b3a73ee09954791bbee0a9800ca7685364e225d6f782201ff1bdcaa1a64b2b`
(ingênuas v11a–g só offline, hashes no build_v11.json). Manifesto integral:
`MANIFESTO_SHA256.txt` (não se inclui; cache `.godot` regenerável
excluído). Checkpoint não commitado.
