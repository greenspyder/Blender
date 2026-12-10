# Corpo Redondo — Ride atual + verificação no Godot (agente medida 2)

**Frente:** "Corpo Redondo" (bunda quadrada / proporções / jiggle) — tema geral "Fidelidade V30".
**Data:** 2026-12-10. **Agente:** medida 2 (reposição do 4/7). **Repo:** `greenspyder/Blender`, branch `rose/menu-v2`.
**HEAD medido:** `12a75ce` (remoto no início da sessão); **o remoto avançou durante a sessão para `2fd5d1d`** (reshape de nádegas, outro agente) — **medido também, pelo mesmo método** (§5). Este relatório cobre os dois HEADs; o commit é sobre `2fd5d1d`.
**Entrega:** durante a entrega o remoto `rose/menu-v2` foi **reescrito (sem ancestral comum com `2fd5d1d`)** e avançou para `ae412ab`, cujo `hibana.glb` é outro (md5 `547fe40b…`, 8.673.672 bytes, vs `e5073300…`, 9.561.492 bytes no `2fd5d1d`). Este commit aplica só os arquivos de medição sobre o HEAD remoto atual, sem alterar o jogo; **os números deste relatório valem para a árvore `2fd5d1d`** — re-medir no HEAD novo é follow-up (§8, item 9).
**Nenhum arquivo do jogo foi alterado por este agente** — só medição, renders e relatório.

## 0. Resumo executivo

1. **Ride atual medida (12a75ce), pela primeira vez a partir do palco real do Godot** — não de dump do Blender nem de BASE_POSE re-interpretada: as globais dos ossos foram despejadas do `pose_stage` (`dump_pose_bones.gd`) e a malha foi refeita por LBS com os IBMs/pesos do próprio GLB do HEAD. Validações: repouso reproduzido a 0,0001 mm (V1); pelve da ride a 0,428 m e mãos a +0,52/+0,47 m, exatamente os valores do commit do revert `2288025` (V2); base reproduz o repouso (V3). A tabela por pose no HEAD está em §3.
2. **Fase B confirmada em `c1e5cd9`** (a dúvida que o 4/7 deixou): o GLB de `12a75ce` tem md5 `4f55b3b5…`, idêntico ao GLB local da Fase B (`a3f1446`), e os números de repouso recomputados são idênticos aos do 4/7 até a 4ª casa decimal (§2). **Correção ao relatório 4/7:** o P-9 da tabela §2 dele (0,416) está errado — é o valor do GLB A; o JSON dele mesmo traz 0,444, que reproduzi exatamente. O gap de P-9 (pele) é +39%, não +30%.
3. **A `ass` é a `ride` espelhada.** As métricas das duas poses são idênticas até a 7ª casa decimal (ruído de float do Kabsch); os landmarks confirmam: mesma pelve (0,428 m), mesmas mãos (0,525/0,465 m), eixos X/Z espelhados. É a mesma configuração de corpo, virada 180° (§4).
4. **O reshape `2fd5d1d` ("Round Hibana buttocks") medido pelo mesmo método (§5): alargou as bochechas (155,4 → 167,0 mm, +7,6%) e o quadril (446,1 → 472,4 mm, +5,9%) — mas o P-1 região quase não se moveu (0,348 → 0,354).** O alargamento foi distribuído por toda a banda da pelve, não concentrado na pele traseira; o denominador cresceu junto com o numerador. O plateau melhorou (0,20 → 0,133) e a protrusão traseira cresceu 4,6 mm — ganho real de forma, mas o gap de P-1 continua +41% em mm. A afirmação do commit ("P-1 stays 0.50/0.50") usa a definição por silhueta, que o 4/7 provou ser 0,50 por construção e não detectar o defeito — não é uma medida do fix.
5. **Verificação visual no Godot (§6): o defeito está CONFIRMADO no HEAD, na pose de repouso** (`base_rear_off` / `base_rearclose_off`: topo plano, laterais retas, fenda rasa — exatamente plateau 0,20 / fenda 41 mm), **e NÃO aparece nas poses curvadas** (ride/ass/amazon/boner/cum/blow lêem redondas) — V-VAL-21 vale no HEAD. A leitura visual dos gaps medidos na malha confere: P-1, fenda e P-3 (§6).
6. **Alvos de reshape consolidados (§7), com os números novos:** P-1 +41% em mm (cada nádega 167 → 236 mm, crescimento todo para fora, fenda na linha média); P-3/P-4 se corrigem juntos estreitando ~12 mm a borda externa de cada seio; P-5/P-8/P-9 estão no alvo quando o denominador é a jaqueta (o que o V5 mediu, vestida) — não mexer em rosto/ombros; cabelo P-6 +70% (P-7 discorda em ~80 mm — usar P-6 como primário). Nada disto foi remodelado aqui (não duplicar o reshape em andamento).

## 1. Método — a ride a partir do palco real

Ferramenta nova: `dump_pose_bones.gd` + `skin_from_godot_dump.py` (nesta worktree). O `measure_whole_mesh.py` do 4/7 foi reutilizado sem alteração para as métricas (`analyze_rest` / `analyze_pose` / `buttock_metrics` — mesmo método, mesmo quadro, mesma região).

1. **Dump no Godot** (`dump_pose_bones.gd`, `--headless`, no diretório `DynamicInteraction/game/`): instancia o `pose_stage.tscn` via `PoseRegistry` para cada pose (`base`, `ride`, `ass`, `amazon`, `boner`, `cum`, `blow`) + o GLB direto para o repouso; motion OFF (`set_process(false)`); despeja por osso (927) `global_pose` + `global_rest` no espaço do esqueleto, a transform global do esqueleto e, no repouso, os bind poses do `Skin` e os primeiros vértices/pesos da superfície 0 do `body_011`. Saída: `measure2-out/bones/{rest,base,ride,ass,amazon,boner,cum,blow}.json`.
2. **LBS em Python** (`skin_from_godot_dump.py`): pele `skin.001` (`Plane.017`) skinnada com as globais posadas do dump e os IBMs/pesos do GLB do HEAD. **Achado de quadro (lição durável): as globais de repouso do Godot são NUMERICAMENTE IDÊNTICAS às do GLB** (resíduo mediano de rotação 2,9e-07, de translação 0,0001 mm) — sem rotação C, sem escala 1,0205. A conversão C/escala vive só na derivação da BASE_POSE a partir dos dumps do Blender; o palco já a contém. (A primeira versão do script assumiu a conversão e falhou ruidosamente no repouso — o assert a pegou antes de qualquer número sair.)
3. **Medição** com `analyze_pose` do 4/7 sobre `measure2-out/meshes_head_{tag}.npz` (chave `V_cn`, igual aos `meshes_cn_*` do agente 2) e `analyze_rest` sobre o GLB do HEAD.

**Validações (todas passam nos dois HEADs):**
- **V1** — LBS com as globais de repouso do Godot reproduz o `skinned_rest` Python: mediana **0,0001 mm**, p90 0,0002 mm, máx 0,0003 mm. A cadeia dump→conversão→LBS é exata.
- **V2** — landmarks da ride no palco (12a75ce): pelve **0,4277 m** (revert `2288025`: 0,428 m ✓); mãos **0,5247 / 0,4650 m** (revert: +0,53/+0,47 m ✓). O vão 3D entre as mãos é 0,332 m — o "0,55 m span" do commit do revert não se reproduz como distância 3D entre as mãos (outra definição de vão, não verificada; não bloqueia — pelve e alturas conferem).
- **V3** — a base no HEAD reproduz o repouso do GLB B (P-1 0,348; fenda Y 41,0; fenda Z 34,1; P-3 rob 0,951; P-4 rob 1,132), como a base cn do agente 2 reproduziu o repouso do GLB A.

**Ressalva herdada do 4/7 (§6 do relatório dele), mantida:** a largura de nádega por pose mede o espalhamento das pernas, não a largura da bochecha — P-1/P-2 por pose NÃO são P-1. Os sinais por pose que sobrevivem são a **fenda em Z** e o **P-3 robusto**.

## 2. Fase B confirmada em `c1e5cd9` — a dúvida do 4/7 resolvida

- O GLB em `12a75ce` (`DynamicInteraction/game/assets/hibana.glb`) tem **md5 `4f55b3b52160dbdf84d835d48bfcfbcf`**, idêntico ao GLB local da Fase B (`a3f1446`, `proj-hibana-v30fix`). O `.blend` espelho (objeto LFS `d9edca8c`) segue local, como o coordenador informou — mas o GLB da Fase B **está** no remoto desde `c1e5cd9`.
- `analyze_rest` sobre o GLB do HEAD reproduz os números de repouso B do 4/7 **exatamente** (P-1 0,348; P-3 1,077; P-4 1,152; vale −3,1 mm; mamilos 146,0 mm; cabelo 860,1 mm; P-6 0,853; P-7 1,546; quadril 446,1; cintura 156,0; ombros 383,6). O repouso B do 4/7 é o repouso do HEAD.
- **Correção ao relatório 4/7 (§2, tabela):** o P-9 (pele) lá é 0,416 — valor do GLB A. O próprio `whole_mesh_measure.json` dele traz **P-9 = 0,4443** (largura média 170,4 / ombros 383,6), que reproduzi exatamente (0,4443), junto com P-8 = 0,7952. O gap de P-9 (pele) é **+39%** (0,444 vs alvo 0,32), não +30%. P-5 (jaqueta) também difere do texto dele (0,459): com a largura do rosto 211,7 mm dá **0,474**; 0,459 usa o rosto na altura dos olhos (205,5 mm). Com qualquer das duas, P-5 (jaqueta) está a −1% / −4% do alvo 0,48 — no alvo (§7).

## 3. Por pose no HEAD 12a75ce (ride atual, válida)

Método/quadro/região do 4/7, malha do palco real do HEAD. `P1L/P1R` por pose = largura da região material / quadril de repouso — **contaminada pelo espalhamento das pernas** (§1, ressalva); os números firmes por pose são **fenda Z** e **P-3 robusto**.

| Pose | Quadril pose | P1L / P1R* | P-2* | Fenda Y | **Fenda Z** | Red. XY | Plateau | **P-3 rob** | P-4 rob | Pelve y | Alinh. pelve/peito (med.) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| base | 446,1 | 0,348 / 0,348 | 0,385 | 41,0 | **34,1** | 0,817 | 0,200 | **0,951** | 1,132 | 1,014 | 0,0 / 0,0 |
| **ride** | 639,3 | 0,656 / 0,575 | 0,770 | 21,4 | **15,0** | 0,502 | 0,034 | **0,932** | 1,151 | 0,428 | 17,7 / 9,3 |
| ass | 639,3 | 0,656 / 0,575 | 0,770 | 21,4 | **15,0** | 0,502 | 0,034 | **0,932** | 1,151 | 0,428 | 17,7 / 9,3 |
| amazon | 793,9 | 0,684 / 0,504 | 0,679 | 12,9 | **20,7** | 0,622 | 0,125 | **0,898** | 1,245 | 0,480 | 33,3 / 6,4 |
| boner | 743,8 | 0,666 / 0,608 | 0,763 | 7,1 | **9,9** | 0,438 | 0,034 | **0,922** | 1,223 | 0,469 | 17,9 / 7,5 |
| cum | 837,8 | 0,688 / 0,438 | 0,627 | 53,3 | **53,9** | 0,656 | 0,043 | **0,838** | 0,950 | 0,228 | 38,1 / 39,0 |
| blow | 763,4 | 0,699 / 0,529 | 0,656 | 7,4 | **38,5** | 0,648 | 0,080 | **0,877** | 1,185 | 0,370 | 25,3 / 34,7 |

\* contaminado pelo espalhamento das pernas (§1) — não é P-1/P-2 intrínseco.

Leitura:
- **Fenda Z (o sinal por pose):** base 34,1; ride/ass 15,0 (mais rasa — as bochechas se abrem sobre o parceiro); amazon 20,7; boner 9,9 (a mais rasa); cum 53,9 (a mais profunda — a pose abre a fenda); blow 38,5.
- **P-3 robusto estável entre poses: 0,84–0,95** (repouso 0,951) — P-3 é intrínseco ✓. **P-4 robusto varia 0,95–1,25** — quadro do peito ainda sensível; reportar como faixa.
- **Ride nova vs ride cn antiga [INVÁLIDA]:** a antiga (pré-revert) tinha quadril 622,3, fenda Y 6,8, fenda Z 25,9, P-3r 0,842, P-4r 1,110. Os números antigos não são base de antes/depois (o próprio agente 2 declarou o arquivo errado) — a linha válida da ride é esta.
- **Ass antiga (cn) vs HEAD:** quadril 526,9 → 639,3 — a `ass` cn era outra pose (pré-`6981d0c` ou export errado); a `ass` do HEAD é a `ride` espelhada (§4).
- Resíduo de alinhamento Kabsch: pelve pior na `cum` (38,1 mm med; p90 58,7) e na `amazon` (33,3); peito pior na `cum` (39,0; p90 65,7) e no `blow` (34,7; p90 57,3) — os blocos dobram nessas poses; os números de fenda Z e P-3r não dependem do bloco do peito.
- Ride: nádegas da região 292,5 / 256,4 mm (L/R — assimétricas, uma coxa à frente), centros separados 343,6 mm; traseiro máx. −46,7 mm (base −62,1: na ride as bochechas ficam menos traseiras — achatadas ao sentar); piso da fenda −31,7 mm (base −28,1).

## 4. A `ass` é a `ride` espelhada (achado)

Todos os 40 campos numéricos de `analyze_pose` da `ass` e da `ride` diferem em <1e-8 relativo (ruído de float do Kabsch). Landmarks no palco: pelve idêntica (0,4277 m), mãos com as mesmas alturas (0,5247/0,4650 m) e X/Z espelhados, `DEF-spine.006` (−0,451 → +0,467 em X). A malha posada difere (mediana 865 mm — está virada 180°), mas a configuração do corpo é a mesma. Consequência para o reshape: **validar a `ride` valida a `ass`** (e vice-versa); e qualquer assimetria L/R medida na ride se espelha na ass. A `ass` tem 178 ossos na base (ride 177) — um osso a mais posado, sem efeito nas métricas.

## 5. O reshape `2fd5d1d` medido pelo mesmo método (12a75ce → 2fd5d1d)

O remoto avançou durante a sessão (`2fd5d1d`, "Round Hibana buttocks in GLB", só `hibana.glb`, md5 `e5073300…`). Re-medi com o mesmo método (dump novo no HEAD novo; V1/V2/V3 passam de novo; `measure2-out-12a75ce/` preserva os números antigos).

| Medida (repouso) | 12a75ce | 2fd5d1d | Δ |
|---|---|---|---|
| Quadril (banda da pelve) | 446,1 | 472,4 | **+26,3 (+5,9%)** |
| Nádega traseira L / R | 155,4 / 155,4 | 167,0 / 167,0 | **+11,6 (+7,5%)** |
| **P-1 região** | **0,348** | **0,354** | **+0,005 (≈0)** |
| P-2 (centros 171,8 → 181,9 mm) | 0,385 | 0,385 | 0,000 |
| Fenda Y / Z | 41,0 / 34,1 | 40,8 / 35,6 | −0,2 / +1,5 |
| Plateau | 0,200 | 0,133 | **−0,067** |
| Redondeza XY | 0,817 | 0,762 | −0,055 |
| Traseiro máximo | −62,1 | −66,8 | −4,6 (mais protrusão) |
| Cintura / ombros / P-3 / P-4 | 156,0 / 383,6 / 1,077 / 1,152 | idênticos | 0,000 |
| Cintura/quadril | 0,350 | 0,330 | −0,020 |
| Quadril/ombros | 1,163 | 1,231 | +0,068 |

Fenda Z por pose: base 34,1→35,6; ride/ass 15,0→16,2; amazon 20,7→21,8; boner 9,9→10,9; cum 53,9→58,9 (+5,0); blow 38,5→42,2 (+3,7). P-3 robusto inalterado em todas as poses. Malha de repouso: 1.155 verts >1 mm, 408 >10 mm, máx 23,0 mm; deslocamento máx. X ±22 mm (para fora), Z −15,9 mm (para trás); mediana 0.

Leitura honesta do reshape:
- **O ganho é real mas é de forma, não de razão:** o topo ficou menos plano (plateau −33%) e a protrusão traseira cresceu 4,6 mm; a fenda Z aprofundou em todas as poses. É um passo na direção certa.
- **Mas o P-1 região não se moveu** (0,348→0,354) porque o alargamento foi distribuído por toda a banda da pelve: o quadril cresceu 26 mm junto com as bochechas (+12 mm). O gap de P-1 continua **+41% em mm** (167 → 236 mm por nádega, no quadril novo de 472 mm). O próximo reshape precisa concentrar o alargamento na **pele traseira** (z<−20 mm), não na banda inteira — ver §7.1.
- **A afirmação "P-1 stays 0.50/0.50" do commit usa a silhueta** (0,50 por construção, §0.3 do 4/7) — não mede o fix. Os "231→245 mm por lado" e "quadril 462→490 mm" dele são a definição por silhueta (metade da largura total na banda); na definição por região os números são 155→167 mm e 446→472 mm. As duas definições concordam na direção (+12–14 mm por lado), discordam no que é P-1.
- A redondeza XY caiu (0,817→0,762): o alargamento achatou o fecho convexo — esperado quando se alarga sem aprofundar a fenda; o 4/7 já avisou que circularidade XY não é a medida do defeito (a Hibana já tinha mais que a BUBUROSTO). O plateau é o sinal de forma que importa, e ele melhorou.

## 6. Verificação visual no Godot (HEAD 12a75ce; 2fd5d1d em §6.2)

Script `render_measure2.gd` (baseado no `render_pose_check.gd`): caminho real do palco, motion OFF, **câmeras ancoradas no quadro da pelve** (X = ombros, Y = tronco, Z = X×Y) — frente/traseira/lado + close traseiro; roupa ON e OFF (toggle próprio do palco); affordances 3D escondidas nos renders (o rótulo segue "ON"). 36 renders em `measure2-out/renders/` (+ os de 12a75ce preservados em `measure2-out-12a75ce/renders/`).

**Correção de rota no meio da sessão (registrada):** a primeira passada usou os eixos do palco (±Z/±X) como frente/traseira — na `ride` isso é o lado dela, não a traseira (a câmera "rear" mostrava o par de lado). A segunda passada ancora a câmera no quadro da pelve, e os nomes passam a significar o que dizem. A passada 1 foi descartada (sobrescrita), não usada no relatório.

### 6.1 O que vi (12a75ce) — todos os renders olhados

- **`base_rear_off` / `base_rearclose_off` — o defeito, confirmado:** topo das nádegas quase reto (uma linha horizontal), laterais externas retas/verticais, fenda rasa em fenda reta — as bochechas lêem como dois retângulos de topo arredondado, não como globos. É exatamente plateau 0,20 + fenda 41 mm + P-1 0,348. O cabelo lilás traseiro longo até o meio das costas ✓ (Fase B visível). Cintura muito pinçada, coxas cilíndricas retas.
- **`ride_rear_off` / `ride_rearclose_off` — redondas:** de trás, as bochechas se espalham largas e convexas sobre o parceiro, massa dominante do quadro, fenda ocupada; o close mostra bordas externas convexas. O defeito não aparece aqui — V-VAL-21 no HEAD.
- **`ass_rear_off`** — espelho da ride (como medido em §4): costas/cabelo, bochechas largas e redondas sobre ele, pernas dele emoldurando. ✓
- **`amazon_rear_off`** — curvada sobre ele, bochechas redondas e cheias, peça visível na fenda. ✓
- **`boner_rear_off`** — de pé curvada sobre ele, bochechas largas, pernas abertas. ✓
- **`cum_rear_off`** — supina/de lado sobre ele; vista traseira oblíqua, bochechas redondas. ✓
- **`blow_rear_off`** — curvada, bochechas redondas à direita do quadro, ele à esquerda. ✓
- **`base_front_off`** — o vão dos seios está **fechado** (seios encontram-se na linha média, sem vão — Fase B confirmada no visual); seios largos de topo algo plano (P-4 1,15, abaixo do piso 1,24); cintura extremamente fina; rosto/ombros proporcionais ao olho.
- **`base_rear_on`** — roupa ON funciona: jaqueta escura de listras azul-claras + vestido branco; o toggle ON/OFF funcionou em todas as poses (rótulo "Roupa: ON/OFF" confere com a imagem).
- **Não julgado aqui (fora do escopo):** o engajamento da peça na ride — no close traseiro a peça rosa aparece abaixo dela, entre as pernas dele, mas o engajamento é ao longo do eixo frontal e pertence ao agente da ride/clipping; não concluo nada a partir desta vista.

### 6.2 O que vi (2fd5d1d) — renders refeitos no HEAD novo (verdadeiro)

**Atenção de processo (lição §9.9):** a primeira passada de renders no `2fd5d1d` saiu **byte-idêntica** à do `12a75ce` — o `.godot/imported/hibana.glb-*.scn` estava datado de 12:54 (GLB velho) e o `hibana.glb` de 13:26; o `.md5` guardava `source_md5="4f55b3b5…"`. Runs `--script` não reimportam. Forçado `godot --headless --import --quit`: `source_md5="e5073300…"`, `.scn` 4.480.112 → 4.482.082 bytes. Re-renderizados os 36 (base/ride/amazon + ass/boner/cum/blow) — todos DIFF do `12a75ce` por md5. Os renders abaixo são do GLB novo de verdade.

- `base_rear_off`: as nádegas estão **visivelmente mais largas e redondas** que no `12a75ce` — o ganho do reshape aparece; o topo continua razoavelmente reto, mas menos; a fenda é contínua, **sem rasgo visível**.
- `base_rearclose_off`: fenda contínua, bochechas mais cheias; nenhum triângulo esticado atravessando a fenda; o cabelo cobre o topo da fenda.
- `ride_rear_off` / `ride_rearclose_off`: bochechas redondas e cheias; a peça rosa aparece abaixo dela entre as pernas dele (engajamento não julgado aqui — agente da ride/clipping).
- `ass_rear_off`: igual à ride (espelhada), sem rasgo.
- `amazon_rear_off` / `cum_rear_off`: redondas; o enquadramento do cum é frouxo (quadro da pelve).
- `base_rear_on` / `ride_rear_on`: roupa ON sem rasgo visível (o vestido cobre a bunda na base; na ride ele sobe e a bunda aparece embaixo, contínua).
- 4 fases do ciclo da ride em movimento (0,6 Hz, `ride_motion_f00–f03_rearclose_off`): **sem rasgo visível, mas o enquadramento ficou frouxo** (o quadro da pelve se move no ciclo; a personagem sai pequena) — inconclusivo na fenda. Ver §6.3.

### 6.3 O rasgo central do `2fd5d1d` — relato do Lucas no PC e investigação

**Relato (Lucas, 2026-12-10 10:41, testando no PC):** "ela ta rasgada na regiao central tipo vertices se conectando de longe" — a bunda rasgada na região central, como vértices distantes conectados, triângulos esticados através da fenda. Defeito novo do reshape `2fd5d1d`. Ordem: prosseguir com os ajustes da bunda e todos os outros.

**Investigação (esta sessão, `measure_tear.py` + renders verdadeiros do §6.2):**

- **Arestas (pele `Plane.017`/`skin.001`, 51.956 tris, banda da nádega no quadro da pelve):** repouso — aresta máx. 27,0 → 29,8 mm; **0 arestas > 30 mm; 0 arestas cruzando a linha média** em qualquer HEAD. Ride — máx. 32,3 → 41,2 mm (> 30 mm: 4 → 13; > 40 mm: 0 → 2, pontos médios em x ≈ −222,6/−203,9 mm — **borda externa da coxa, não central**). Amazon — máx. 45,9 → 48,0 mm (> 40 mm: 4 → 14, incluindo duas perto do centro em x ≈ +15,3/+39,3 mm, y ≈ −13/−25, z ≈ −29 — alto da fenda; **o máx. 45,9 mm já existia no `12a75ce`**). Cum — máx. 51,3 → 52,1 mm (> 40 mm: 34 → 52; arestas longas pré-existentes no `12a75ce`).
- **Triângulos cruzando x = 0 (sem filtro de z, banda y ±120 mm):** todos os cruzamentos estão na **frente** (z > +115, barriga/peito) ou no topo da banda; **nenhum triângulo atravessa a fenda traseira (z < −20 mm) em nenhuma pose** (base/ride/amazon/cum). Não há rasgo de triangulação na malha da pele por este método.
- **Normais:** as normais armazenadas do GLB novo concordam com as normais geométricas suaves recalculadas (mediana 0,00°, p90 0,01°, máx. 5,1°) — o patch **recalculou as normais**; não há artefato de normal desatualizada. (Controle GLB A: mediana 0,51°, p99 25,7°, máx. 148,7° — normais custom do Blender.)
- **Renders:** nenhum dos 36 estáticos nem as 4 fases de movimento mostram o rasgo (§6.2).

**Conclusão: NÃO REPRODUZIDO headless.** O que foi descartado: rasgo de triangulação na pele em repouso e nas bases de pose; normais desatualizadas. O que fica em aberto: (a) uma fase/ângulo/zoom específico do ciclo que não acertei (os close-ups em movimento ficaram frouxos); (b) o vestido ou o patch da pelve, não a pele; (c) diferença só do build do PC. **O ganho de redondeza do `2fd5d1d` não pode ser mantido como está até o rasgo ser visto e corrigido** — a próxima rodada de reshape precisa reproduzir o rasgo primeiro (close em movimento bem enquadrado, roupa ON/OFF, poses ride/amazon/cum) e depois aplicar os alvos do §7.

## 7. Alvos de reshape consolidados (deltas corrigidos por região)

Para os agentes de reshape trabalharem — **sem remodelar aqui**. Valores de repouso, definição por região do 4/7, HEAD `2fd5d1d` como base (quadril 472,4 mm). Alvos numéricos do V5 (spec §2.5.10); o V30 não ancora números (§7 do 4/7).

### 7.1 Nádegas — o gap principal (P-1 / P-2 / forma)

| Item | Atual (2fd5d1d) | Alvo | Delta |
|---|---|---|---|
| P-1 região (cada nádega / quadril) | 0,354 (167,0 mm) | 0,50 | **+41% em mm: 167 → 236 mm por nádega (+69 mm)** |
| P-2 (centros / quadril) | 0,385 (181,9 mm) | 0,50 | +30%: 182 → 236 mm (+54 mm) |
| Fenda Y | 40,8 mm | ~60–65 mm (ref. BUBUROSTO 65,0, mesmo método) | +20–24 mm mais profunda |
| Fenda Z | 35,6 mm | direção: mais profunda (sem alvo V5) | acompanhar a fenda Y |
| Plateau | 0,133 | ~0,07 (BUBUROSTO 0,067) | −0,06 |
| Traseiro máximo | −66,8 mm | direção: mais protrusão (sem alvo V5) | — |

**Como aplicar (a lição do 2fd5d1d):** o crescimento é **quase todo para fora (lateral)** — a borda interna de cada nádega já está na linha média (fenda fechada) e os centros devem ir de ±91 para ±118 mm; alargar a banda inteira da pelve não move o P-1 (o denominador acompanha). Concentrar o deslocamento na **pele traseira** (z < −20 mm no quadro da pelve, peso dominante `DEF-thigh`), zero na linha média e fora da banda da bochecha — o padrão que o `2fd5d1d` já usa, mas com ~6× a amplitude lateral (+69 mm em vez de +12 mm) e aprofundando a fenda junto. P-1 e P-2 são a mesma mudança em duas expressões — não somar os dois deltas. Validar por pose com a fenda Z (§3): nenhum retrocesso em nenhuma pose.

### 7.2 Seios — P-3/P-4 se corrigem juntos (Fase B passou do alvo)

| Item | Atual (2fd5d1d) | Alvo | Delta |
|---|---|---|---|
| P-3 AABB (largura / separação) | 1,077 (170,4 / 158,3 mm) | 1,00 | **−12 mm na largura de cada seio (borda externa), separação igual** |
| P-3 robusto p2/p98 | 0,951 | 1,00 | −5% (mesma direção) |
| P-4 AABB (altura / largura) | 1,152 (196,3 / 170,4 mm) | 1,24–1,54 | o mesmo −12 mm leva a 1,24 (piso) ✓ |
| P-4 robusto | 1,132 | 1,24–1,54 | idem |
| Vale medial | −3,1 mm (fechado com 3,1 mm de excesso) | ≤ 0 (fechado) | manter fechado ao estreitar |

**Rota recomendada:** estreitar cada seio ~12 mm pela **borda externa** (altura 196,3 mm igual, separação 158,3 mm igual, vale fechado) — corrige P-3 AABB (1,077→1,00) e P-4 AABB (1,152→1,24, o piso) ao mesmo tempo. Rota alternativa (não preferida): subir a altura 196→211 mm (+15 mm) sem estreitar — corrige P-4 mas deixa P-3 em 1,077. **Caveat:** o P-4 visual verdadeiro está no intervalo [0,78 (cap) – 1,23 (região)] (§4.3 do 4/7); o alvo AABB 1,24 pode sobrepassar visualmente — conferir contra os inserts R0/R1 do V5 antes de fechar.

### 7.3 Rosto / ombros / cabelo — o denominador decide (não mexer sem ele)

| Item | Pele | Jaqueta | Alvo | Leitura |
|---|---|---|---|---|
| P-5 (rosto / ombros) | 0,552 | **0,474** (0,460 na altura dos olhos) | 0,48 | **No alvo com a jaqueta** (−1%/−4%); +15% só com a pele |
| P-6 (cabelo / ombros) | 0,853 | 0,732 | ~1,45 | −41% / −50% — cabelo precisa ser ~70% mais largo |
| P-7 (cabelo / rosto) | 1,546 | — | ~3,0 | −48% |
| P-8 (vão dos seios / ombros) | 0,795 | 0,682 | 0,65 | +22% / +5% |
| P-9 (cada seio / ombros) | **0,444** (corrigido, §2) | 0,381 | 0,32 | +39% / +19% |

**Decisão de denominador (para os agentes de reshape):** os inserts R0/R1 do V5 mostram a personagem **vestida** (camisa justa) — o "ombros" que o V5 mediu é o ombro vestido, comparável à **jaqueta** da Hibana (447,0 mm), não à pele nua (383,6 mm). Com a jaqueta, **P-5, P-8 e P-9 estão no alvo (dentro de ~5–19%) e rosto/ombros não precisam mudar**; o trabalho fica em P-6/P-7 (cabelo) e P-3/P-4 (seios). Com a pele, tudo pareceria 15–39% fora — seria um reshape errado.
**Tensão P-6 × P-7:** com rosto 211,7 mm e ombros (jaqueta) 447,0 mm, os dois alvos pedem larguras de cabelo diferentes — 556 mm (P-6: 1,45×383,6 pele; 648 mm pela jaqueta) vs 635 mm (P-7: 3,0×211,7). Usar **P-6 como primário** (inserts frontais, mesma profundidade) e P-7 como checagem: cabelo ~556–650 mm de largura (+70–98% sobre 327,4 mm). **Ressalva:** o V30 não ancora P-6/P-7 e o cabelo da Hibana é outro estilo (liso, longo, traseiro) vs o do V5 (volumoso, ondulado, até os ombros) — confirmar com o dono se o alvo V5 de cabelo se aplica à Hibana antes de alargar 70%.

### 7.4 Cintura (Q-1) — sem alvo firme

Cintura 156,0 mm; cintura/quadril 0,350 (12a75ce) → 0,330 (2fd5d1d, o quadril cresceu). Sem alvo intrínseco no V5 ([NÃO OBSERVÁVEL], spec §2.5.10 Tabela B). Não é alvo de reshape; registrar apenas.

## 8. O que falta

1. **§6.2 visual do 2fd5d1d — FEITO** (renders verdadeiros após reimport forçado; base/ride/ass/amazon/cum/blow olhados, roupa ON/OFF, 4 fases de movimento da ride).
2. **Rasgo central do `2fd5d1d` — NÃO REPRODUZIDO headless (§6.3).** Falta reproduzi-lo para corrigir: close em movimento bem enquadrado (o meu ficou frouxo), roupa ON/OFF, ride/amazon/cum, e checar vestido + patch da pelve como suspeitos. Até lá, o ganho de redondeza do `2fd5d1d` fica em suspenso.
2. **Validação no S25** — nada aqui é aprovação no aparelho (regra permanente); o PC confirma a forma, o S25 homologa.
3. **P-4 visual** — falta a definição de contorno do montículo por curvatura para fixar o número visual (§8.5 do 4/7); o intervalo [0,78–1,23] segue valendo.
4. **BUBUROSTO rosto/cabelo (P-5–P-7)** não medidos — malhas diferentes, fora do escopo (§8.2 do 4/7).
5. **V30 sem números** — P-6/P-7 e cintura seguem sem alvo no vídeo da Hibana; os alvos são todos V5 (§7.3, ressalva).
6. **Os 5 arquivos do 4/7 seguem aguardando commit** na worktree dele (`scratch/corpo-redondo-measure/`, outro repo — não tocados aqui); o bloqueio de segurança daquela sessão segue para arbitragem do pai.
7. **`.blend` espelho do reshape 2fd5d1d** — follow-up declarado no commit dele (como `c1e5cd9`); o GLB novo está no remoto, o espelho `.blend` (LFS) não.
8. **Engajamento da peça na ride no HEAD novo** — escopo do agente da ride/clipping, não deste; a pelve da ride segue 0,428 m e as mãos +0,52/+0,47 m (§1, V2).
9. **Re-medir no HEAD reescrito (`ae412ab`, GLB md5 `547fe40b…`, 8.673.672 bytes).** Os números deste relatório valem para a árvore `2fd5d1d` (GLB `e5073300…`); o remoto foi reescrito durante a entrega e o GLB mudou — a tabela por pose, o P-1 e a fenda Z precisam ser re-medidos no HEAD novo com o mesmo método (`dump_pose_bones.gd` + `skin_from_godot_dump.py`), e o rasgo central (§6.3) re-investigado lá.

## 9. O que aprendi

1. **As globais do Godot são o GLB, número por número.** A conversão C + escala 1,0205 vive só na derivação da BASE_POSE a partir dos dumps do Blender; medir a partir do palco dispensa re-interpretar a pose — e a V1 (0,0001 mm) prova a cadeia. Próxima medição: dumpar o palco primeiro, perguntar depois.
2. **"Traseira" no palco não é −Z.** A personagem encara direções diferentes por pose (na ride, −X); câmera de verificação tem que ser ancorada no quadro da pelve, não nos eixos do palco. A primeira passada de renders foi descartada por isso.
3. **A `ass` é a `ride` espelhada** — métricas idênticas a 1e-8. Validar uma valida a outra; não gastar duas sessões no mesmo corpo.
4. **Alargar a banda inteira não move o P-1.** O 2fd5d1d provou na prática: +26 mm de quadril e +12 mm de bochecha = P-1 parado. O delta tem que ser concentrado na pele traseira, para fora.
5. **O denominador de ombros muda o trabalho inteiro.** Pele vs jaqueta decide se rosto/seios estão 15–39% fora do alvo ou dentro dele. O V5 mediu vestida — o denominador certo é a jaqueta.
6. **O relatório 4/7 tem um erro de transcrição (P-9 0,416, valor do GLB A)** — o JSON dele está certo (0,444). Conferir o texto contra o JSON, não só o JSON contra a malha.
7. **O remoto anda durante a sessão.** O HEAD mudou de 12a75ce para 2fd5d1d no meio do trabalho; preservar os outputs do HEAD antigo antes de re-medir (`measure2-out-12a75ce/`) e re-confirmar o HEAD com `ls-remote` antes de commitar.
8. **O `2fd5d1d` declara o próprio limite honestamente** ("the spine-frame pelvis metric is blind to this change") — e o método por região (4/7) enxerga a mudança onde o dele não enxerga. Métricas diferentes medem coisas diferentes; a região traseira é a operativa para o P-1.
9. **Runs `--script` não reimportam o GLB.** Depois de um checkout que troca o `hibana.glb`, rodar `--import --quit` e conferir `source_md5` + data/tamanho do `.scn` antes de renderizar — senão os renders "novos" são os velhos, byte a byte, e ninguém percebe.
10. **O patch do `2fd5d1d` recalculou as normais** (concordam com as geométricas a 0,01°) — descartar a hipótese de normal desatualizada levou um comando, não um dia de reshape.
11. **Um rasgo visto no PC pode não reproduzir headless.** Aresta + triangulação + normais + 40 renders não o acharam; registrar exatamente o que foi checado e o que não foi (fases de movimento frouxas, vestido/patch não medidos) em vez de declarar ausência.

## Arquivos (nesta worktree, HEAD `2fd5d1d`)

- `CORPO_REDONDO_MEASURE2_REPORT.md` (este relatório)
- `dump_pose_bones.gd` — dump das globais dos ossos no palco real (Godot)
- `skin_from_godot_dump.py` — LBS a partir do dump + medição por pose (reutiliza `measure_whole_mesh.py` do 4/7)
- `render_measure2.gd` — renders no palco real, câmeras no quadro da pelve, roupa ON/OFF
- `render_motion_check.gd` — close traseiro em 4 fases do ciclo (0,6 Hz) para caçar o rasgo em movimento
- `measure_tear.py` — análise de arestas/triangulação da pele (rasgo central do `2fd5d1d`)
- `measure2-out/ride_current_measure.json` — repouso B + tabela por pose no HEAD `2fd5d1d` (com landmarks no palco)
- `measure2-out/meshes_head_{base,ride,ass,amazon,boner,cum,blow}.npz` — malhas absolutas no HEAD `2fd5d1d` (chave `V_cn`)
- `measure2-out/bones/{rest,base,ride,ass,amazon,boner,cum,blow}.json` — globais dos ossos no palco (HEAD `2fd5d1d`)
- `measure2-out/renders/*.png` (40) — frente/traseira/lado/close, roupa ON/OFF, HEAD `2fd5d1d` (36 estáticos + 4 fases de movimento da ride)
- `measure2-out-12a75ce/` — os mesmos outputs no HEAD `12a75ce` (JSON + 7 npz + 8 dumps + 36 renders), preservados para o antes/depois
- GLB medido (12a75ce): md5 `4f55b3b52160dbdf84d835d48bfcfbcf`; GLB medido (2fd5d1d): md5 `e50733003ff17caf8dce6809c6737a44`
