# Protótipo v14 peça×pelve — caminho distal segue centerline + patch ancorado boca — 2026-12-14 (scratch, sem commit/push/integração; protegidos/proj-hibana intocados; ROSE 0.0.10; Godot 4.7.2; render após prioridades na fila, 12 combos/134 prints/0 SCRIPT ERROR)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Hide normativo somente `dress_001*`+`panties_001*`: dress=1 oculto, panties=0 **ausente nesta fonte, declarado**, `body_010*` mantido. DIAG-T separado/rotulado (body_010 oculto, pele translúcida, masculino oculto), nunca normativo. H16 perfeito/tL rejeitado/vestido ok não tocados. Nenhum GLB novo/empilhado (pelve v14/costura/panties só receita/hash: pelve-v14 BRIEF `c781d9df…` sem RELATORIO fechado na leitura, costura-v13 stats `9c8147a8…`, panties-v11 RELATORIO `58603ed8…`), logo sem reimport. Base v13 RELATORIO `fee05440…`, pose_stage `b645b151…` intacto. Kit v3 gerador, `--validar . --estrito` ok, biblioteca única, checkpoint 01–06. Um Godot/projeto via /proc.

## 1. Protótipo
- **Distal segue centerline**: rotação arco (quaternion, slerp dose alpha 0/0,5/1 não decidida) em torno do pivô .002 (ponta da haste), da direção distal atual para ponta→ponto da centerline do canal v13 (288 tris, boca na âncora, capacidade 120 mm, R=gap·r_med·perfil) em s_alvo=clamp(s_ponta+comprimento_distal,−10,120). Aplicado via `set_bone_global_pose_override` em .002+descendentes (mesmo mecanismo do pose_stage; `set_bone_global_pose` sozinho não moveu o filho — probe end_disp 0, corrigido). **Raiz/ponta disp 0,00 mm em tudo: conexão dele intacta**; engajamento dela = estados distal. Sem colisão corpo inteiro; custo O(ossos da peça).
- **Patch ancorado boca**: falloff axial recentrado no s do vértice do patch mais próximo da âncora, deslocamento tangencial cap 8 mm. Patch é BoneAttachment sem skin (skin_null, parent PelvisPlaneAttachment) — hipótese "mundo skinado" refutada e declarada.
- **Desliza pele até abertura**: guia v13 mantida (lat ≤2,4 mm, resíduo 0); peça não transladada.
- Só então **dose gap** 1,0/1,185/1,35 em amazon alpha1 (não decidida).

## 2. Medido (resumo completo `out_v14/resumo.txt`)
| pose alpha1 gap1,185 | ângulo | distal dentro/cruza | radial distal | haste | patch |
|---|---|---|---|---|---|
| amazon | 78–101° | 0–1/4 · 3 | 105→0–10 mm | 1/5 (k1 0/5) | disp 30–441/1888, max cap 8, axial ≤1,9 |
| ass adv | 105–113° | **4/4 todos k** | 72→0 | 2/5 | sem patch (declarado) |
| ride | 18–40° | k1 4/4; k0/k2 0/4, k3 1/4 | 42→0–13 | 1/5 | disp 0 — offset 109–129 mm |
Alpha0,5 amazon: radial 16–79, distal 0/4 — meia dose não engaja. Gap pós-caminho amazon alpha1: 1,0 distal 0/4 (clear −10..−2), 1,185 0–1/4 (−7..0), 1,35 1–2/4 (−4..+3) — **agora a dose importa, mas não basta**: clearance intermediário negativo porque R usa r_med da haste e o distal/glande é mais grosso; próximo passo é R(s) pelo raio local do distal. Ride cruza fora do k1 porque distal reto × centerline curva (bend 0,65) desencontram no meio (radial 7–13). Patch ride `Plane_001` está a 109–129 mm da âncora (centroide 215–231) — não é falloff, é ancoragem/offset a coordenar com pelve v14 por receita; amazon patch offset 29–43 mm, disp ancorado atuou mas componente axial até 1,9 mm (tangencial à tangente do canal, não ao eixo da haste) — risco de leitura, julgar na folha. Regressão alpha0 vs v13 exata (max_diff 0,0000; `max_local` 2,44/0,34/0,75 idênticos).

## 3. Visual (2 folhas olhadas, `out/julgamento.md`)
Ass/ride alpha1: distal dentro/ao longo do tubo rosa no DIAG, sem protrusão nova no normativo. Amazon alpha1: distal no tubo, mas glande (malha além do .001) protrui acima do fim do canal e o normativo lê peça dobrada para cima fora do corpo — excesso comprimento/ângulo, não engajamento limpo. Amazon sem equivalente V30 neste enquadramento; ass V30 f_001 sem enquadramento exato; ride V30 f_018 família igual, jogo mais aberto — declarados nas folhas.

## Veredito honesto
Fechou: caminho distal seguir a centerline funciona como mecanismo (ass 4/4, ride k1 4/4, amazon radial→~0) sem mover conexão dele, regressão/`max_local` preservados, dose gap passou a importar e foi medida pós-caminho, offset do patch ride provado em mm. Não fechou: amazon alpha1 visual (glande além da capacidade/leitura dobrada), clearance distal amazon (R pelo raio local), ride meio do caminho × curva, abertura patch ride (ancoragem pelve v14), haste continua 1–2/5 dentro (posição, não distal). Alpha/gap/Pareto não decididos. Próximo: R(s) local + capacidade/comprimento distal amazon + ancoragem patch ride com pelve v14; só então dose alpha/gap fina. Nada integrado; PC/S25 portão final.

Pesquisa: Skeleton3D global pose override/conversão mundo→pose https://docs.godotengine.org/en/4.2/classes/class_skeleton3d.html ; SkeletonModifier mira osso a alvo mantendo origem https://godotengine.org/article/design-of-the-skeleton-modifier-3d/ ; path deform ao longo de spline (frame tangente/normal, offset) https://help.autodesk.com/cloudhelp/2025/ENU/3DSMax-Modifiers/files/GUID-04686194-95E7-4164-9EFF-B1248F320589.htm e https://prideout.net/blog/old/blog/index.html@p=56.html ; caminho penetração autorado+grossura (v13) https://github-wiki-see.page/m/CanInBad/KK_wiki/wiki/Setting_up_penetrative_VFX

## Aprendizado / armadilhas
- `set_bone_global_pose` não propagou ao filho neste stage (override do pose_stage manda); usar override .002+descendentes e provar end_disp>0 no probe antes do batch.
- Ângulo de correção é enorme (amazon/ass 78–113°): alpha é dose de verdade, 0,5 não engaja; o curl atual aponta o distal para fora por construção.
- Patch sem skin/BoneAttachment: medir offset à âncora antes de fórmula de abertura (ride 109–129 mm = disp 0 honesto).
- Batch via checkpoint morreu no timeout da chamada e retomou pulando 01/02 por hash — checkpoint funcionou; render em background.
- Folha com texto errado ("skinado") foi corrigida e só a etapa folha refez.

## Arquivos / hashes
Ver `MANIFESTO.md`. Código `game/tools_proto14/harness.gd`, `canal_v14.py` (selftest 10/10), `analyze_v14.py`, `make_sheet_v14.py`, `run_v14.sh`; prints/JSON/resumo/folhas em `out_v14/`; BRIEF/front/checkpoint/DONE kit v3 biblioteca única.
