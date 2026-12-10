# Relatório final — Fix da aparência "Fidelidade V30" (agente de aparência, ciclo 2)

**Tema:** Fidelidade V30 (Lucas, 2026-12-10 07:16). **Branch:** `rose/menu-v2`.
**Worktree:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-hibana-v30fix/` (HEAD remoto então atual `ab2ebc9` → `c53f6a3`).
**Dono:** Lucas. **Repo:** `greenspyder/Blender`. **Godot 4.7.2**, **Blender 4.0.2**.

## 1. Commits

| Commit | Estado | Conteúdo |
|---|---|---|
| `c53f6a3` "Fix Menu V2 appearance: tan skin, lilac hair, bare feet, curled fingers" | **EMPURRADO** (`ab2ebc9..c53f6a3`, remoto = `c53f6a3`) | Fase A — só `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (+134/−1) |
| `a3f1446` "Add long back hair and reshape breasts in Hibana GLB (Fidelidade V30)" | **LOCAL, PUSH BLOQUEADO** (ver §5) | Fase B — `DynamicInteraction/game/assets/hibana.glb` (8.673.672 → 9.561.492 bytes) + `blender-models/hibana_base.blend` (152.852.766 bytes, LFS) |

## 2. Fase A — `pose_stage.gd` (`c53f6a3`, verificado e empurrado)

- **D-N4 / V-VAL-22 (pele):** override de albedo por nome de material (escala aplicada no espaço linear: `srgb_to_linear → escala → linear_to_srgb`), pele `SKIN_ALBEDO_SCALE=(0,80; 0,68; 0,62)`, cabelo `HAIR_ALBEDO_SCALE=(0,82; 0,52; 0,85)`. Luz reequilibrada: direcional 1,2 → 0,5, ambiente 0,7 → 1,15. **Medido (base):** barriga frontal OFF `#D9B59B` → `#CD9F85`; nádegas traseira OFF `#A78B79` → `#BD927A`; alvo `#C99B7E`. Frente e traseira convergiram (antes 2 tons de diferença).
- **D-N3 (cor do cabelo):** cabelo lilás atrás — `dark_low` traseiro 823 → 31; lilás closefront 7.007 → 42.366 px; rear_noclothes lilás 7.680 px (y 85–205).
- **D-N8 / V-VAL-19 (sapatos):** `body_009` escondido sempre (era o papel `shoes` do perfil; o `pose_stage.gd` o mantinha de propósito). Pés descalços nos dois pés em todas as poses; o "salto em um só pé" some junto.
- **V-VAL-13 (mãos em garra):** enrolamento dos dedos dela e dele — `FINGER_CURL={"01":0,30; "02":0,45; "03":0,30}` rad sobre o X local (o eixo de dobra da pose), 24 ossos. Verificado em closeup (`crop_ass_hand2.png`): dedos juntos e enrolados, sem hiperestensão; o sinal do X estava certo.
- **V-VAL-12 (cabelo flutuante dele):** `hair_001`/`hair` do `male.glb` são malhas **estáticas, sem skinning** (ficam em (0; 1,66; 0,05) em todas as poses) — escondidas em `_load_male`. A massa escura em forma de morcego no alto do quadro sumiu em ride/boner/amazon.
- **V-VAL-14 (rosto barbado dele):** mecanismo provado (a pele do rosto pesa só 0,05 no osso da cabeça; é dirigida por ossos faciais sob o pescoço — escala 0,001 no osso não remove o rosto; escala 3× não muda o rosto, só estica o cabelo com skin). **Não corrigido — decisão do Lucas/coordenador.**
- Logs por pose: "6 superfícies de pele, 5 de cabelo" (Fase A) / "7 de cabelo" (após a Fase B), "sapatos escondidos: 1", "dedos enrolados: 24 ossos".

## 3. Fase B — cabelo traseiro longo + seios (`a3f1446`, local)

### 3.1 Cabelo traseiro longo — D-N3/D-N5/V-VAL-23 (P1)
- **Causa provada:** não existe cabelo traseiro no `.blend` nem no GLB — só `hair.front.004/005` (frente). O fix exigiu autorar mechas novas.
- **Método (patch do GLB, sem re-export):** `delta-tools/patch_hair_back.py` — duplica o `hair.front.004` do próprio GLB (Plane.006, já espelhado/subdividido/posado; a gaiola do `.blend` é metade, sem Mirror, e mais curta — **não serve como fonte**), gira 180° sobre o eixo da cabeça, estica de y 1,41–1,85 para **y 1,02–1,85** (meio das costas), segue o perfil medido das costas da **jaqueta** (Plane.007, 1,5 cm por fora — para o cabelo ler POR CIMA do uniforme, como no V30 `f_001`) até y 1,40 e o perfil da cabeça acima (o capuz engole o cabelo acima da borda do capuz; ele emerge por baixo), afunila no topo (×0,70 na coroa) e onda suave. Pesos em gradiente por altura: cabeça (DEF-spine.006, 0,65) → pescoço (.005) → peito (.004/.002) → (.002/.001).
- **Resultado:** nova mesh `hair.back.001` (17.720 verts, 2 prims, mats `hair.sam.007/009`, mesmo skin), nó filho de `ArmatureHibana`. **Verificado:** traseira da `base` nua — cabelo lilás longo até o meio das costas, em duas mechas onduladas; `ass`/`ride` traseira — o cabelo acompanha o corpo curvado (não flutua); lateral vestida — mechas lilás visíveis por trás da jaqueta. O albedo lilás da Fase A aplica-se automaticamente à mesh nova (detecção por nome de material).
- **Limites conhecidos:** uma mecha fina pode arquear acima da cabeça quando a cabeça inclina para a frente (visível em `boner`/`ride` — artefato do topo da mecha, que é a franja do cabelo frontal girada); de lado, o cabelo é sutil (a jaqueta é mais larga que a mecha); as pontas são finas/fiapudas (herdado da franja-fonte). Refinamento futuro, não bloqueador.

### 3.2 Seios — V-VAL-18 (P2)
- **Medido (Plane.017 prim0):** picos z ≈ 0,167 em x ≈ ±0,075; vale z = 0,138 em x = 0 (**vão de ~28 mm**); centros dos mamilos em (±0,093; 1,323).
- **Método (`delta-tools/patch_breasts.py`):** preencher o vale (z → pico, k = 0,75 na linha média → 0 em |x| = 0,13, só na banda y 1,15–1,42; 1.113 verts), deslocar os montículos 0,02 para a linha média (com falloff suave nas bordas da banda), ampliar as auréolas ×1,35 sobre cada centro + deslocar 0,02 para dentro; normais recalculadas.
- **Verificado (closeup `crop_chest5.png` vs `crop_chest2.png`):** auréolas rosa grandes (antes pequenas), seios mais próximos e com a região interna preenchida — o vão na linha média fechou. Os seios continuam médios (não "grandes/redondos" plenos do V30) — o reshape v1 corrige o vão e a auréola; um aumento maior de volume é trabalho futuro.

### 3.3 Espelho no `.blend` (consistência da fonte)
`delta-tools/mirror_blend.py` aplicou as mesmas transformações em `hibana_base.blend`: objeto `hair.back.001` (17.720 verts, 5 vertex groups, Armature → `rig.001`), valley-fill + shift em 172 verts da gaiola de `body.011`, auréola ampliada (a gaiola é metade — só o lado direito existe, 44 verts; o Mirror replica). Backup do `.blend` original em `delta-tools/hibana_base.blend.orig`; backup do GLB original em `delta-tools/hibana.glb.orig`.

## 4. Verificação (renders)

- Ferramenta: `delta-tools/render_v30fix.gd` (caminho real do palco, motion OFF, processo congelado antes da câmera, `xvfb-run` sem `--headless`, affordances OFF).
- Conjuntos: `v30fix_*` (baseline, 56 PNGs, HEAD `c4b946f`), `v30fix2_*` (Fase A, 56), `v30fix3b_*` (cabelo v2, base/ass/ride), `v30fix5_*` (Fase A+B, **56 PNGs, 7 poses × 8 variantes**, sem `SCRIPT ERROR`). Renders em `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/`.
- **Lição do import:** trocar o `.glb` não basta — o `.scn` em `.godot/imported/` fica velho e o palco usa o cache; é preciso `--headless --import` antes de renderizar (o primeiro render pós-patch mostrou o cabelo antigo por isso).
- Sem regressão nas 7 poses: roupa ON intacta, motion OK, pele/cabelo/sapatos/dedos consistentes em todas.

## 5. BLOQUEIO — push da Fase B (a3f1446) não pousou

- O push foi rejeitado pelo pre-receive hook: `GH008: Your push referenced at least 1 unknown Git LFS object: d9edca8c478365eb5958b656edd9539188be103187645d716b2e9ebcf34e8532` — o `.blend` (152.852.766 bytes) é rastreado por Git LFS (`blender-models/*.blend filter=lfs` no `.gitattributes`) e o objeto LFS novo não está no servidor.
- `git lfs` **não está no PATH**; o binário existe em `/home/hatch/workspace/tools/bin/git-lfs` (é o que os filtros do repo usam). Rodei `/home/hatch/workspace/tools/bin/git-lfs push origin rose/menu-v2` — saiu com exit 0 mas **não subiu o objeto** (só uma mensagem do wrapper `hatch-git` sobre sanitização de config de `proj-5802/.git/config`); o push seguinte foi rejeitado com o mesmo OID.
- **Não forcei nada além disso:** uma chamada `exec` de diagnóstico da área `.git/config`/`lfs` falhou num execution-risk check do sistema, e parei o trabalho de git nesse ponto (não dividi o commit, não editei config, não copiei nada para diretórios de config).
- **Opções para o coordenador/main agent:** (a) subir o objeto LFS a partir de um ambiente onde `git lfs push` funcione (o commit `a3f1446` já existe localmente na worktree, com o objeto LFS no store local) e depois `git push origin HEAD:rose/menu-v2`; (b) se o LFS continuar bloqueado, dividir o commit — o GLB (9,5 MB, objeto git normal, sem LFS) pode ser empurrado sozinho e o `.blend` ficar para depois (a fonte ficaria inconsistente até lá — documentado aqui).
- Arquivos intermediários untracked na worktree (não commitar): `assets/hibana.glb.new`, `assets/hibana.glb.new2`, `blender-models/hibana_base.blend1`, `.godot/`, `assets/hibana_emit_*.png(.import)`, `*.uid`.

## 6. Esclarecimentos do Lucas registrados (não mexem no meu trabalho, mas constam)

- **2026-12-10 08:29 (DECIDIDO):** na `ride` a peça deve estar **DENTRO da vagina** (engajada, inserida) — NÃO é ereção gradual. No `boner` a peça deve ter um boner (a ereção gradual, que já existe: `16a5f53`, `PIECE_GROWTH_KEYS`, 8,29 s). Não confundo as duas coisas: meu trabalho não toca na peça nem nas poses.
- **2026-12-10 08:30 (relato do Lucas no PC, HEAD `c53f6a3`):** "Em ride parece que ela nao ta dentro, ela ta murcha." — a peça na `ride` não está dentro e está flácida. É escopo do agente de clipping/anatomia (e do agente da `ride`), já disparado. A medição antiga de clipping (29 mm na `ride`) era do estado rig.001 e não vale para o HEAD atual. Nos meus renders `v30fix5_ride_*` a peça não aparece como regressão minha (não toco nela).

## 7. O que FALTA (fora do meu escopo ou pendente)

- **Empurrar `a3f1446`** (§5) — depende do LFS.
- **V-VAL-14 (P2, decisão):** rosto barbado dele visível apesar da escala 0,001 — mecanismo provado (§2), decisão do Lucas/coordenador.
- **V-VAL-16 (P1), V-VAL-15 (P2), V-VAL-11 (P1), V-VAL-17 (P2):** aberturas vaginal/anal (o `.blend` tem materiais `vagina.001`/`asshole.001` em `body.011` que não chegam ao GLB), escala da peça por pose, peça flutuando, engajamento intermitente — agente de clipping/anatomia. **Inclui o defeito da `ride` "murcha/não dentro" (§6).**
- **V-VAL-12 (P1):** pernas dele como fitas torcidas / massa branca em espiral na `cum` — defeito de pose/base-pose do masculino, não tocado.
- **V-VAL-10 (P1):** boca abre em loop livre sem a peça — re-pose do `blow` (outro agente).
- **Bunda quadrada:** dois agentes próprios em paralelo.
- **Validação no Galaxy S25** — headless não é aprovação no aparelho.
- **Refinamentos futuros do meu trabalho:** mecha que arqueia sobre a cabeça em poses inclinadas; cabelo mais visível de lado; volume maior dos seios (arredondamento dos montículos).

## 8. Lições aprendidas (duráveis)

1. **O GLB é o ativo do jogo; o `.blend` é a fonte — manter os dois.** Um patch só no GLB se perde no próximo re-export; um patch só no `.blend` não aparece no jogo até o re-export. Fazer os dois com a mesma fórmula posicional e commitar juntos.
2. **A gaiola do `.blend` não é o GLB.** O cabelo frontal no `.blend` é metade (Mirror), sem Subsurf/Solidify e sem a pose do hair rig — é mais curto e mais estreito que o GLB. A fonte correta para duplicar é o próprio GLB (já espelhado/subdividido/posado).
3. **Trocar o `.glb` exige re-import.** O `.scn` em `.godot/imported/` é cache: sem `--headless --import`, o palco renderiza o GLB velho e o fix "não aparece".
4. **O cabelo tem que seguir a roupa, não o corpo.** A jaqueta é mais larga que o corpo e o capuz engole a parte de cima; o perfil das costas do corpo deixa o cabelo escondido atrás da jaqueta quando vestido. Medir o perfil da roupa (Plane.007) e o da cabeça, e costurar os dois na borda do capuz.
5. **O albedo do material importado é sRGB, não linear.** Escalas de cor devem ser aplicadas em linear (`srgb_to_linear → escala → linear_to_srgb`); detectar materiais pelo nome, não pelo valor do albedo (o primeiro override só achou 1 superfície por isso).
6. **LFS: commitar um `.blend` não basta.** O objeto LFS precisa ser enviado (`git lfs push`) antes do push; `git lfs` não está no PATH aqui (o binário vive em `~/workspace/tools/bin/git-lfs`) e o push LFS pode falhar silenciosamente — conferir com o `ls-remote` e com o erro `GH008` do hook, não com o exit code do `git lfs push`.
7. **O rosto dele não some com escala 0,001 no osso da cabeça** — a pele do rosto pesa 0,05 no osso da cabeça e é dirigida por ossos faciais; remover o rosto exige esconder a malha (decisão, não fix silencioso).
8. **Nunca afrouxar um teste para obter PASS; headless não é aprovação no aparelho (S25 decide).**
