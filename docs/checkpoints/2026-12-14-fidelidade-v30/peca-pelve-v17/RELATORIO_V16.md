# Protótipo v16 peça×pelve — capacidade/glande + métrica de verts — 2026-12-14 (scratch, sem commit/push/integração; protegidos/`proj-hibana` intocados; ROSE 0.0.10; Godot 4.7.2; 12 combos/134 prints/0 SCRIPT ERROR)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Hide normativo somente `dress_001*`+`panties_001*`: dress=1 oculto, panties presentes=0 **ausente nesta fonte, declarado** (hide_counts em todos os JSON), `body_010*` mantido no normativo (hidden=0) e oculto só no DIAG rotulado, nunca normativo. H16 perfeito/tL rejeitado/vestido ok não tocados; um Godot neste projeto via `/proc`, `nice -n 10`, sem competir além do necessário com perna/braços/mãos/rosto/círculo preto. Nenhum GLB novo/empilhado (pelve v15 viva sem RELATORIO fechado/costura v15/panties v12 só receita/hash em `out/fontes.json`); mtime `.scn` importado (2026-12-13) mais novo que GLB (2026-12-09/10), sem reimport. Base v15 conferida integral: RELATORIO `a81e28417c605632367a0aafe792b885e1ef67bde7b9d98346460dca28f727bf`, MANIFESTO `1cf75940b9408f5896a5a87f794ece1134e8126de2d543286f904ec7a12815dc`, RECEITA `421c93999da691ca99899f98c7a99037c5ae55e3a45fdee6edf1728436395ebb`, folhas `7479b52123ab6aba94fbb8c094b184b13c9e4844cc2b8f7fe5f926ff09a16790`/`59b4f9d7ece5f449936092df5c96ed72db10c4020e3b209640b5aaa39af2265d`, checkpoint `2e884b7d65a28a0697e17335313d34dce4f2bb32f30e21d5b095041e0e3f23b5`, DONE `87111ee740e4bd51bb81907347b8628c64426e9a1225d2c017192b2cf05e40a4`. Kit v3 gerador, `--validar . --estrito` ok, biblioteca única, checkpoint 01–06, julgamento visual manual após olhar as folhas.

## 1. Diagnóstico v15 → protótipo v16
Clearance local v15 negativo tinha três causas empilhadas, não dose: (1) taper do perfil (0,92@s90, 0,80@s120) fazia gap·perfil<1 no fundo — clearance negativo mesmo com radial 0 onde a glande está; (2) capacidade 120 mm < distal+glande (fade do bend 100–130 abandonava a glande); (3) perfil media ponto de osso, bend sem métrica de verts.
- **Capacidade 170 mm**, anéis s=−10..170 passo 10 (19 anéis, 864 tris), centerline até 170, fade do bend 155–180.
- **Perfil sem taper onde a peça ocupa**: flare boca 1,18/1,10 → 1,0 de s15 a s150, taper 0,85 só em s170 (fundo vazio). **R(s)=gap·r_env(s)·perfil(s)**, r_env = max r_local(u) em u(s)±16 mm (envelope do bojo, abertura guiada pela grossura).
- **Bend/align**: minimax corda 0,4→0,67 (ótimo minimax corda×arco), glande tangente cap 15°→25°, delta cap 15→25 mm, curva da centerline bend_w 0,65→0,45 (curva para a spine forte demais para a corda), 2 frames entre align e bend (override entra no `get_bone_global_pose`), u ancorado no osso dominante. Raiz/ponta .002 disp 0, conexão dele intacta, desliza pele lat≤2,4 resíduo 0, abertura patch tangencial cap 8 mm axial≤1,6, nunca cratera, O(verts+anéis) sem colisão pesada.
- **Métrica de verts** (nova): skinning CPU dos verts reais pós-bend (balls excluído, 2228 distal+glande + 470 haste por k, superfícies contadas como vêm), s/radial vs centerline, clearance=R(s)−radial, agregado + bins de u + glande_s_max. **Limitação medida, declarada**: dentro só ~7–27% e glande_s_max alpha1 173–236 (>170, além) contra alpha0 99–161 — o u por y raw mistura segmentos, o centroide da malha fica ~25 mm fora do eixo do osso e o writeback ×3 do bend infla o deslocamento na métrica; bend por centroide testado em probe distorceu e inflou R (63–101 mm), revertido. A métrica hoje prova o problema (centroide/u/writeback), **não é portão de clearance**; o portão segue o clearance local de ponto de osso + visual. Haste honesta: 0–2/5 pontos dentro, verts haste dentro ≤17/470 — posição, não vira canal.
- **Receita patch ride** (`RECEITA_PATCH_RIDE.md`): normativo disp 0/2844 honesto; reancora DIAG-simulada disp 18–22/2844 cap 8 axial 0. O que a pelve precisa aplicar de verdade = reancora estrutural na âncora + densidade/desenho perto dela; DIAG simulado ≠ aplicado.

## 2. Medido alpha1 gap1,185 (resumo completo `out_v16/resumo.txt`)
| pose | local distal por k (v15) | radial máx | clearance mín | haste |
|---|---|---|---|---|
| amazon | 4/4, 3/4, 4/4, 4/4 (0–1/4) | 3,5–4,7 mm | −0,4 mm (k1) | 0–1/5 |
| ass adv | **4/4 todos k** (4/4) | 0,2 mm | +3,1 mm | 2/5 |
| ride | 2/4, 4/4, 2/4, 3/4 (k1 4/4, demais 0/4) | 0,5–6,2 mm | −2,0 mm (k0/k2) | 1/5 |
Regressão alpha0 vs v15 exata (max_diff 0,0000; `max_local` 2,44/0,75 idênticos; ass `max_local` 0,34). Dose fina só comparação pós-caminho, **não decidida**: amazon gap1,10 = 3/2/3/4, gap1,25 = 4/4/4/4 (clearance mín +1,0); ride alpha0,75 = 2/3/2/4 vs alpha1 2/4/2/3 — alpha menor não fecha ride k0/k2, gap maior fecha amazon mas é dose, não caminho.

## 3. Visual (2 folhas olhadas, `out/julgamento.md`)
Amazon DIAG: tubo mais longo, .001 dentro, glande ainda protrui acima/atrás do fim do tubo; normativo sem engajamento limpo; **sem equivalente direto V30**, declarado. Ass/ride normativo sem protrusão nova; ride DIAG glande ainda protrui no topo além do tubo; ass V30 f_001 sem enquadramento exato, ride V30 f_018 família igual/jogo mais aberto — declarados. Reancora simulada: patch na boca no DIAG, normativo disp 0.

## Veredito honesto
Fechou/quase: amazon clearance local 15/16 pontos (v15: 0–1/4 por k), ass 4/4 mantido, conexão dele disp0, regressão alpha0 exata, `max_local` idêntico, sem cratera/colisão pesada, capacidade/perfil/envelope corrigidos na raiz. Não fechou: ride k0/k2 2/4 (clearance −2,0, radial residual da corda no meio do distal), glande visual ainda além do tubo em amazon/ride, métrica de verts não confiável como portão (centroide/u/writeback), haste 0–2/5, patch ride normativo disp 0 (depende da pelve). Alpha/gap não decididos — decisão pendente de Lucas com as folhas (dose fina é comparação, não presunção). Próximo: centroide/u do bend com writeback calibrado contra o render (métrica de verts virar portão), radial ride k0/k2, pelve aplicar reancora; só então dose. Nada integrado; PC/S25 portão final.

Pesquisa: path deform arc-length+frame https://docs.lightwave3d.com/2026/bend-to-curve.html ; parallel transport https://visgl.github.io/math.gl/next/docs/modules/geometry/curves/api-reference/sampling-and-frames ; Skeleton3D override https://docs.godotengine.org/en/4.2/classes/class_skeleton3d.html

## Aprendizado / armadilhas
- Taper de perfil abaixo de 1/gap torna clearance impossível por construção; canal não estreita onde a peça ocupa.
- Bend sem frames após align usa pose velha no skinning/writeback/métrica.
- u por y raw mistura segmentos e parte a seção da glande; centroide da malha ~25 mm fora do eixo do osso — delta a partir da reta do osso não centra a malha, e bend por centroide sem u certo distorce (probe revertido, `bend_v16.gd.txt` guardado como registro do teste).
- Métrica nova que discorda do print é achado, não portão: declarar e não fechar clearance por ela.
- Folha com nome de print errado lê "SEM PRINT": conferir célula a célula antes de julgar (corrigido e folha refeita pelo checkpoint, só etapa 04).

## Arquivos / hashes
Ver `MANIFESTO.md` (hashes integrais). Código `game/tools_proto16/harness.gd` (via `patch_harness_v16.py` com asserts sobre o harness v15), `canal_v16.py` (selftest 15/15), `analyze_v16.py`, `make_sheet_v16.py`, `run_v16.sh`, `RECEITA_PATCH_RIDE.md`; prints/JSON/resumo/folhas em `out_v16/`; BRIEF/front/checkpoint/DONE kit v3 biblioteca única; plano final no checkpoint (`plan .` tudo skip após 06).
