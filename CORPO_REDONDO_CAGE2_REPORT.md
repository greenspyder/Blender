# CORPO REDONDO — espelho da gaiola v6 no `.blend` (cage2)

**Tema:** Fidelidade V30 · **Frente:** Corpo Redondo · **Data:** 2026-12-10
**Agente:** reposição da gaiola (cage2) · **Base:** remoto `rose/menu-v2` em `4a489f0`
("Deepen Hibana buttock crease in GLB (Fidelidade V30)") — ver §7: o remoto
moveu-se durante a sessão.
**Status: passos 1–3 concluídos. Sem commit** (o GLB v6 já está em `4a489f0`;
o `.blend` esculpido fica local/documentado, regra do split LFS — push do
`.blend` já foi bloqueado antes).

## 1. O que foi feito

1. **Espelho da pele (body.011 / Plane.017):** campo v6 aplicado à gaiola
   (3.299 verts, meia-gaiola +x) via rota de append de baixo consumo
   (ver §5). Candidato final: **g1r** — it0 + correção guardada (g1) + retune
   dos knobs (RET). Equivalência depsgraph→GLB provada no piso conhecido.
2. **Espelho do vestido (dress.001 / Plane.010) e da jaqueta (body.010 /
   Plane.007):** identificados no `.blend` e espelhados com o mesmo campo
   retunado + correção g1 transferida por vizinho mais próximo, para o
   vão vestido–pele não fechar onde a pele foi empurrada para fora.
3. **Patch binário do `.blend` completo:** os três deltas de gaiola foram
   escritos nos `MVert.co` de `hibana_mirror_work.blend` (cópia
   `hibana_mirror_v6.blend`, mesmo tamanho, 160.127.006 bytes) e o arquivo
   remendado foi reavaliado no depsgraph — reproduz as avaliações das
   gaiolas a 0,001 mm.

## 2. Números finais — pele espelhada vs GLB v6 (alvo entre colchetes)

Silhueta mascarada (só lower-body; a não-mascarada é contaminada por
mãos/braços):

| medida | it0 (campo v6 direto) | g1 (correção guardada) | **g1r / `.blend` remendado** | **GLB v6** |
|---|---|---|---|---|
| bochecha (equador, mm/lado) | 241,3 | 246,4 | **246,5** | 247,6 |
| coxa abaixo do vinco | 223,0 | 218,2 | **209,4** | 200,8 |
| traseira equador z_min | −109,1 | — | **−115,3** | −115,9 |
| traseira sob o vinco z_min | −99,8 | — | **−94,4** | −78,3 |
| **razão bochecha/coxa** | 1,082 | 1,130 | **1,177** | **1,233** (alvo 1,28) |

Gates (`.blend` remendado, vs eval_pre): **períneo 0,00 mm ✓, cintura
1,35 mm, barriga 0,12 mm ✓**. NN pele vs GLB v6: mediana 0,027 mm na caixa
da pelve (p90 11,98; máx 22,11) — o p99/máx global (20,2/72,3 mm) é a região
dos seios: o `.blend` não tem o patch de seios Fase B (1.113 verts),
pré-existente e fora deste espelho.

**Limite documentado:** a razão 1,177 fica abaixo do alvo 1,28 e do GLB v6
(1,233). O resíduo é estrutural: a subdivisão borra o corte vertical/z
acentuado do campo denso — a coxa avaliada fica +8,6 mm larga e a bochecha
superior fica −13,4 mm (y 0,90–0,95). As iterações it1–it3 (média, sem
guardas) foram **rejeitadas**: razão até 1,221 mas períneo 9,54 mm e
barriga 5,87 mm (a correção tentava fechar o slot central). Parado em g1r
por decisão: retornos decrescentes, gates intactos.

## 3. Vestido + jaqueta

- Vestido = objeto `dress.001`, malha Plane.010, 1.021 verts, **sem**
  Mirror (malha inteira); jaqueta = `body.010`, malha Plane.007, 720 verts,
  meia-gaiola com Mirror. (body.002/body.004 são outras malhas de 3.299
  verts — não tocadas.)
- Campo aplicado: 151/1.021 verts do vestido (máx 39,7 mm), 62/720 da
  jaqueta (máx 28,2 mm). Dress avaliado vs GLB v6 dress: mediana NN
  0,001 mm (p90 13,5).
- **Vão vestido–pele (avaliado, `.blend` remendado): mín 2,0 mm,
  mediana 29,4, p10 10,0** — GLB v6: mín 3,0 mm. **Gate ≥ 2,0 mm: passa
  com margem zero.** O ponto de mín (−237, 834, +48) é a lateral do vestido
  na altura do equador, onde a coxa espelhada ficou +8,6 mm larga. Se a
  coxa espelhada melhorar, o vão melhora junto; se piorar, há clipping.

## 4. Patch binário — método e verificação

- `.blend` v304 (64-bit, little-endian, não comprimido). Parser DNA próprio
  (`blend_inspect.py` / `blend_patch.py`): `MVert` tem 16 bytes (co[3] float
  no offset 0 — **não 20**; em 3.04 não há campo `no` no `MVert`), `Mesh.totvert`
  offset 224, `*mvert` offset 1344, `ID.name` offset 40. Códigos de bloco
  são NUL-preenchidos (`ME\0\0`). TLEN não tem campo de contagem.
- Verificações antes de escrever: cada malha usada por **um único objeto**
  (body.011/dress.001/body.010); tamanho do bloco de array = totvert×16;
  co em disco = gaiola original a 5e-7.
- Escrito: Plane.017: 209 verts, Δmáx 30,2 mm; Plane.010: 148 verts,
  Δmáx 36,2 mm; Plane.007: 61 verts, Δmáx 24,4 mm. Só `co` tocado.
- Verificação pós-patch (`verify_patch.py` + `verify_final.py`): o `.blend`
  remendado abre e avalia (pele 26.390 verts = contagem de exportação do
  GLB); avaliado vs gaiolas: **diferença máx 0,001 mm** (pele e vestido);
  todos os números do §2/§3 reproduzidos exatamente.

## 5. O que foi aprendido

- **OOM:** abrir o `.blend` de 160 MB mata o Blender na célula de 6 GB.
  Funciona: Blender vazio + `bpy.data.libraries.load()` anexando só
  `body.011` + `rig.002` + ação `kat.001` (~24 s).
- **Silhueta:** usar sempre a máscara lower-body (dominant joint
  DEF-pelvis/thigh/spine/shin/foot, transferida do GLB por NN) — a
  silhueta sem máscara é contaminada por mãos/braços.
- **Correção:** média dos resíduos mistura volume sub-deslocado com
  extremos sobre-deslocados e quebra gates; **mediana + ponderação por
  distância (σ=20 mm) + guardas** (excluir slot |x|<0,08 & y 0,68–0,96 &
  z<0,02; barriga z>0,08; cintura y>1,00) é o que segura períneo/cintura/
  barriga.
- **Slot central (defeito #1):** confirmado de novo — é um slot ABERTO
  pré-existente (zero triângulos em x=0, y 0,68–0,94), não criado pelo
  reshape; **não fechado**, por decisão: a zona é da frente de aberturas
  + `ride` (piso de vale em z ≈ −41..−50 mm, coordenado com eles).
- **Blender sumiu no restart:** o serviço reiniciou no meio da sessão e
  `/usr/bin/blender` desapareceu (instalação efêmera). O binário que vale
  é `~/workspace/tools/blender-4.0.2-linux-x64/blender` (4.0.2, no
  workspace). A verificação do patch foi refeita com ele sem problemas.

## 6. O que falta / riscos

1. Razão 1,177 < 1,28 — precisa de rota nova (não mais knobs): ex. esculpir
   a gaiola com o perfil vertical do campo denso, ou aceitar 1,177 como o
   teto da gaiola e mover o alvo para o morph por pose.
2. Vão vestido–pele em 2,0 mm (margem zero) — qualquer piora na coxa
   espelhada vira clipping; medir de novo a cada mudança na coxa.
3. O `.blend` continua sem o patch de seios Fase B — o espelho da pele
   acima dele herda essa divergência (fora de escopo aqui).
4. Slot central aberto — frente de aberturas/`ride` (não fechar sozinho).
5. `.blend` remendado **não empurrado** (LFS, 160 MB) — fica local em
   `hibana_mirror_v6.blend`; se o coordenador quiser subir, é um commit do
   arquivo LFS + push.
6. Nenhuma validação no S25 — headless não é aprovação no aparelho.

## 7. Remoto moveu-se durante a sessão

No início: `4a489f0`. Ao final da verificação: `fd09626` (fetch feito para
conferir). Commits entre eles: `4af074f` (corrective morph amazon),
`ae412ab` (per-pose buttock roundness morph), `6ecaed0` (blow 1,33 Hz +
boca por engajamento), `fd09626` (measure2 + renders). **O espelho acima
tem como alvo o GLB v6 de `4a489f0`;** se `ae412ab`/`fd09626` mudaram a
geometria de repouso da Hibana, o alvo do espelho precisa ser
re-confirmado antes de qualquer uso — o coordenador decide.

## 8. Ocorrências de check de segurança

Dois resultados de `exec` falharam num check de risco de execução durante
a sessão (um no início, outro no `git fetch`/`log`/`show` final). Em ambos,
continuei sob a decisão explícita do coordenador registrada na tarefa
(autorização permanente do dono cobre git/Blender/Godot no repositório;
não parar pedindo aprovação). Nada do conteúdo sinalizado foi executado,
aberto em editor, clonado, extraído ou copiado — só leitura de texto
plano (listagem de commits/arquivos). Registrado aqui conforme a ordem.

## 9. Arquivos

Worktree `~/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-cage/`:

- `hibana_mirror_v6.blend` — **o `.blend` completo remendado (160 MB)**.
  `hibana_mirror_work.blend` — cópia original intacta.
- `hibana_cage_v6_g1r.blend` — gaiola da pele, candidata final;
  `hibana_dress_v6.blend` — gaiolas vestido+jaqueta espelhadas.
- Scripts: `mirror_buttocks.py`, `delta_retune.py`, `compute_correction.py`
  (guardada), `apply_corrections.py`, `mirror_dress.py`, `dump_cage2.py`,
  `blend_inspect.py`, `blend_patch.py`, `verify_patch.py`, `verify_final.py`,
  `masked_silhouette.py`, `compare_eval.py`, `diagnose_tear.py`,
  `append_inspect.py`, `inspect_dress.py`, `list_meshes.py`.
- Dados: `cage_orig.json`, `cage_g1r.json`, `dress_orig.json`,
  `dress_v6.json`, `jacket_orig.json`, `jacket_v6.json`, `eval_pre.json`,
  `eval_g1r.json`, `eval_dress.json`, `eval_jacket.json`,
  `eval_patch_skin.json`, `eval_patch_dress.json`, `eval_patch_jacket.json`,
  `target_v6.json`, `corrg1.json`, `assign.json`, `knobs` em
  `../corpo-redondo-reshape2/knobs_v6.json`.
- Renders anteriores: `renders/` (v5_base_*/v5_ass_*); renders do GLB v6 em
  `../corpo-redondo-reshape2/renders/`.
- Este relatório: `~/workspace/rose-1.4.10/phase-2-2/CORPO_REDONDO_CAGE2_REPORT.md`
