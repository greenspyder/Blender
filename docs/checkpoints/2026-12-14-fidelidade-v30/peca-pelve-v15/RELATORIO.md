# Protótipo v15 peça×pelve — R(s) local incl. glande + bend curvatura + receita patch ride — 2026-12-14 (scratch, sem commit/push/integração; protegidos/proj-hibana intocados; ROSE 0.0.10; Godot 4.7.2; 11 combos/122 prints/0 SCRIPT ERROR)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Hide normativo somente `dress_001*`+`panties_001*`: dress=1 oculto, panties=0 **ausente nesta fonte, declarado**, `body_010*` mantido. DIAG-T separado/rotulado (body_010 oculto, pele translúcida, masculino oculto), nunca normativo. H16 perfeito/tL rejeitado/vestido ok não tocados; render sem competir com prioridades (batch retomado pós-reinício VM via checkpoint, 01/02 puladas por hash). Nenhum GLB novo/empilhado (pelve v14/costura v14/panties v12 só receita/hash em `out/fontes.json`, sem RELATORIO fechado na leitura), logo sem reimport. Base v14 RELATORIO `15b1e5ab…`, MANIFESTO `1e6c7ec5…`, folhas `94a2f427…`/`9f40a501…`, checkpoint `3a8358b7…`, DONE `3563dd5e…` conferidos; pose_stage `b645b151…` intacto. Kit v3 gerador, `--validar . --estrito` ok, biblioteca única, checkpoint 01–06.

## 1. Protótipo
- **R(s) local**: verts da peça (balls excluído) binados por arco u root→.002→.001→glande (y raw normalizado × shaft+distal+40), r_local(u)=√(mediana×p95 suavizado) do bin × escala do osso dominante. Canal R(s)=gap·r_local(u(s))·perfil(s), anéis s=−10..120 passo 10 (624 tris), boca na âncora, capacidade 120 mm. Clearance local = R(s)−radial−r_local(u). O(verts peça+anéis), sem colisão corpo inteiro.
- **Bend curvatura**: (a) corda minimax — alvo do align v14 deslocado 0,4×desvio do meio p/ interior da curva; (b) glande segue tangente — .001 roda em torno do fim p/ tangente da centerline, cap 15°; (c) path-deform CPU dos verts distais p/ centerline (blend no pivô, fade além da capacidade, delta cap 15 mm, writeback raw calibrado ×3 por probe visual). Raiz/ponta .002 disp 0: conexão dele intacta. Desliza pele até abertura (guia v13, lat ≤2,4 mm, resíduo 0); abertura patch tangencial cap 8 mm, nunca cratera.
- **Receita patch ride** (`RECEITA_PATCH_RIDE.md`): vetor reancora mundo/local-pai medido por k + prova DIAG-only simulada; normativo disp 0 honesto até a pelve aplicar. Alpha/gap doses não decididas.

## 2. Medido (resumo completo `out_v15/resumo.txt`)
| pose alpha1 gap1,185 | radial distal | local dentro | R boca / bojo glande | patch |
|---|---|---|---|---|
| amazon | 1–8 mm (v14 0–10) | 0–1/4 (g1,0 0/4; g1,35 2–3/4) | 22,3–24,8 / R26–28 s100–120 | disp 34–546/1888 cap8 axial≤2,2 |
| ass adv | 0 | **4/4 todos k** | 18,1–20,0 | sem patch (declarado) |
| ride | k1 0–1; k0/k2/k3 3–10 (v14 até 13) | k1 4/4; demais 0/4 | 22,5–22,7 / R28–29 s90–100 | normativo disp0; reancora DIAG disp 16–22/2844 cap8 axial0 |
r_local_max: amazon 27,2–27,9 @u215–225 (glande), ride 26,5 @u175, ass 19,8 @u165 — o bojo do canal segue a glande, não r_med global. Clearance local amazon ainda −2..−4 mm em gap1,185 (margem 0,185·r_local < radial residual); só gap1,35 fecha 2–3/4 — dose continua aberta, agora com R honesto. Regressão alpha0 vs v14 exata (max_diff 0,0000; `max_local` 2,44/0,34/0,75 idênticos). Bend delta: amazon ≤7,8 mm, ride ≤15 (cap), ass ≤0,3 (reta, não quebrou).

## 3. Visual (2 folhas olhadas, `out/julgamento.md`)
Ass/ride alpha1: distal dentro/ao longo do tubo rosa no DIAG, sem protrusão nova no normativo; ride glande ainda na borda superior do tubo em k2. Amazon alpha1: glande protrui acima do fim do canal, normativo não lê engajamento limpo. Reancora simulada: patch rosa na boca, receita provada em DIAG. Amazon sem equivalente V30; ass V30 f_001 sem enquadramento exato; ride V30 f_018 família igual, jogo mais aberto — declarados nas folhas.

## Veredito honesto
Fechou: R(s) pelo raio local incluindo glande (bojo medido segue a glande), bend de curvatura sem quebrar ass 4/4/conexão/regressão/`max_local`, radial máximo ride 13→10 e amazon 10→8, receita de reancora do patch ride com vetor medido e prova DIAG. Não fechou: clearance local amazon/ride k0/k2/k3 em gap1,185 (radial residual da corda + comprimento distal/glande além da capacidade), abertura patch ride no normativo (depende da pelve aplicar a receita), haste continua 1–2/5 dentro (posição, não distal). Alpha/gap não decididos. Próximo: comprimento/capacidade distal+glande e/ou bend de malha com métrica de verts (hoje perfil é ponto de osso, bend de malha só prova visual), pelve aplicar reancora; só então dose alpha/gap fina. Nada integrado; PC/S25 portão final.

Pesquisa: path deform arc-length+frame/RMF https://docs.lightwave3d.com/2026/bend-to-curve.html ; parallel transport https://visgl.github.io/math.gl/next/docs/modules/geometry/curves/api-reference/sampling-and-frames ; twist Frenet https://mattdesl.svbtle.com/shaping-curves-with-parametric-equations ; Skeleton3D override (v14) https://docs.godotengine.org/en/4.2/classes/class_skeleton3d.html

## Aprendizado / armadilhas
- r_local por p95 puro do bin infla (R_boca 36 mm): seção não é círculo centrado no centroide; √(mediana×p95) deu R_boca ~23 e bojo de glande discriminado.
- Glande tangente sem cap roda 28–38° e joga a glande fora; cap 15° mantém leitura.
- Writeback de malha sub-aplica ~3× (escala armature/pose): probe visual mult1×mult3 calibrou; sem olhar o print, delta numérico mente.
- Reancora simulada com falloff no s antigo = disp ~0; recentrar falloff na boca após transladar.
- Batch morreu no reinício da VM (10/11 combos) e retomou pelo checkpoint sem refazer 01/02 — kit funcionou; render refeito por etapa não concluída.
- Patch reancorado ainda disp só 16–22 verts: patch esparso perto da âncora; abertura real pede densidade/desenho da pelve, não só translação.

## Arquivos / hashes
Ver `MANIFESTO.md`. Código `game/tools_proto15/harness.gd` (+`probe.gd`), `canal_v15.py` (selftest 12/12), `analyze_v15.py`, `make_sheet_v15.py`, `run_v15.sh`, `RECEITA_PATCH_RIDE.md`; prints/JSON/resumo/folhas em `out_v15/`; BRIEF/front/checkpoint/DONE kit v3 biblioteca única.
