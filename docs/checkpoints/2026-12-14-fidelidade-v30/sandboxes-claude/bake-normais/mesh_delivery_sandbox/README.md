# mesh_delivery_sandbox — bake para glTF com verificação + normais para leitura redonda

Sandbox genérico em duas frentes, com uma entrega só. Toda a geometria e os materiais são procedurais:
nenhum asset externo e nenhum dado de projeto real.

**O que rodou de verdade e o que não rodou**

| Parte | Estado |
|---|---|
| `sim/` — simulação de referência (Python + rasterizador em C) | **RODOU** aqui. Todos os números deste README saem dela (`results/`). |
| Leitor/escritor glTF 2.0 de `sim/gltf_io.py` | Rodou. É um escritor mínimo próprio, **não** o exportador do Godot. |
| Perdas do exportador (shader não-PBR vira material padrão, slot vazio some, morph/normal desligados) | **SIMULADAS**, modeladas a partir de relatos públicos (fontes abaixo). Não foram medidas no Godot. |
| Compressão do importador do Godot (posição 16 bits na AABB, normal octaédrica 16 bits) | **SIMULADA** com a mesma codificação descrita pelo motor. |
| LOD automático | **SIMULADO** como subconjunto de vértices da grade. Não é o meshoptimizer. |
| `godot_sandbox/` (GDScript, Godot 4.7.x) | **NÃO EXECUTADO.** Não havia Godot no ambiente. O código nunca foi parseado por um Godot real. |
| Custo em celular | **NÃO MEDIDO.** Só há estimativa analítica (contagem de ALU, vértices, draw calls e bytes). |

Não há simulação temporal (física), então a regra de 60 s contínuos não se aplica. As medições são de
renders estáticos e de poses.

## Como rodar

```bash
unzip mesh_delivery_sandbox.zip && cd mesh_delivery_sandbox
python3 tools/lock_criteria.py        # já travado; recusa sobrescrever
python3 sim/run_all.py                # ~70 s em 2 núcleos; requer numpy, scipy, opencv-python, gcc
# Godot (precisa de GPU/janela; em servidor: xvfb-run):
GODOT=/caminho/godot ./run_godot.sh   # checklist -> --import (LOD do editor) -> checklist de novo
```

Saídas: `results/checklist.{md,json}` (veredito por item), `results/medicoes.json` (tudo),
`results/*.png` (comparativos), `results/criteria_issues.md` (critérios ambíguos registrados) e
`results/godot/` (só depois de rodar no Godot). Os `.gltf` de teste vão para `results/gltf/` e são
regenerados a cada execução; não vêm no zip.

## Regras da rodada
- Os critérios numéricos (`criteria/criteria.json`) e as definições das métricas (`criteria/CRITERIA.md`)
  foram escritos **antes** da primeira execução. O sha256 foi travado em `results/criteria_lock.json`
  (2026-12-14 20:20 UTC). O runner confere o hash e marcaria `CRITERIO_ALTERADO`; o lock continua OK.
- O veredito segue a letra da regra. Seis critérios se mostraram ambíguos ou mal especificados. Estão em
  `results/criteria_issues.md`, com diagnóstico ao lado, e **não foram reescritos**.

## Resultado: 16/24 PASSA

| Item | Veredito | Medido | Regra |
|---|---|---|---|
| A1a bake: procedural (SS4) vs assado | **FALHA** | p99 19, max_local8 18,3 (diagnóstico com o mesmo SS: 2 / 2,94) | p99≤4, local≤3 |
| A1b costura (padding 16 px, mips 0–4) | PASSA | contaminação 0 (mip 5: 3,5%) | ≤1% |
| A1c espaço de cor | PASSA | sRGB8: 0,5/255; linear8: 6,4/255 → reprovado | ≤1/255 |
| A1d memória (1024 RGBA8 + mips) | PASSA | 5,3 MiB | ≤8 MiB |
| A2a inventário no caminho limpo | PASSA | nada perdido | 100% |
| A2b recall de perdas injetadas | PASSA | 1,0 (shader, slot, morph, NORMAL, tudo junto) | 1,0 |
| A2c autorado vs exportado+importado | **FALHA** | max_local8 18,3 (diagnóstico com o mesmo SS: 2,94) | ≤3 |
| A3t detalhe em textura (1024) | PASSA | 2 mm | ≤4 mm |
| A3g detalhe geométrico (grade 5 mm) | **FALHA** | 16 mm | ≤8 mm |
| A4 round-trip, 6 poses × morph | PASSA | pior local 0,56; pesos 3e-8; ossos, morphs e materiais iguais | ≤3 |
| B1a silhueta independe da normal | PASSA | IoU 1,000 | ≥0,999 |
| B1b redondeza na geometria-prateleira | PASSA | R 0,978 | ≥0,95 |
| B1c platô na geometria-prateleira | PASSA | 2,9% | ≤5% |
| B2 transferência sob pose e skinning | PASSA | pior p95 5,7° (torção 90°) | ≤10° |
| B3 sulco: suavizar sem apagar | **FALHA** | Cg 0,090 ok; gradiente 0,155 > 0,05 | ver issue #2 |
| B4 toon (redonda / prateleira) | **FALHA** ×2 | 6 e 4 ilhas (≥4 px: 2); serrilhado ≤1,05; 0 rachaduras | ilhas≤1 |
| C1 normal sobrevive (oct16) + LOD1, por técnica | smooth ✓, flat ✗, sphere ✓, capsule ✓, **region ✗** | region: oct16 0,0034° máx, mas LOD1 p95 5,9° | p95≤5° |
| C2 detecção | PASSA | FP 0/20; rotação ≥0,5°; edição perdida ≥0,1% | FP=0, ≤1°, ≤1% |
| C3 checklist em um comando | PASSA | `python3 sim/run_all.py` | — |

## Medições por parte

### Parte A — bake com verificação
- **Resolução por região**: a frente (onde ficam as massas) recebe 62% da largura do atlas, o que dá
  1,18 texel/mm. As costas ficam com 0,93 texel/mm.
- **Custo do bake** (CPU, simulação): 0,23 s em 512, 1,2 s em 1024 e 5,0 s em 2048. A memória com mips é
  de 1,3, 5,3 e 21,3 MiB.
- **Margem/padding**: a contaminação some até o mip k quando o padding é ≥ 2^k px. Com 2 px, o mip 2 já
  tem 25% de fundo. Com 16 px, os mips 0–4 ficam limpos e o mip 5 tem 3,5%. Com 32 px ou infinito, tudo
  limpo. Isso bate com a regra de "1 px por nível de mip" da lista de discussão do Blender.
- **Espaço de cor**: albedo guardado em sRGB 8 bits erra no máximo 0,5 código. Guardado linear em 8 bits,
  erra 6,4 códigos nos escuros (bandas visíveis).
- **Verificação**: o inventário (materiais e tipo, morphs, ossos, atributo NORMAL) mais o render
  comparativo pegaram 100% das perdas injetadas. Shader não assado vira cinza (local 198/255). Normais não
  exportadas viram planas pela regra da especificação (local 43/255).
- **Tetos de detalhe pequeno** (sobrevive se reter ≥50% do contraste):
  - Textura: 256 → 4 mm, 512 → 3 mm, 1024 → 2 mm, 2048 → 2 mm. Regra prática: o detalhe precisa de
    cerca de 2–3 texels de diâmetro.
  - Geometria (bump): grade de 1,25 mm → 4 mm, 2,5 mm → 8 mm, 5 mm → 16 mm, 10 mm → 32 mm, 20 mm → nada.
    Regra prática: o detalhe precisa de cerca de 3 espaçamentos de vértice. O LOD1 piora 5 mm → 24 mm, e o
    LOD2 apaga tudo até 32 mm.
  - Quantização (posição 8 ou 16 bits numa AABB de 1 m, normal snorm8 ou oct16) **não** mudou o teto neste
    retalho. Ela pesa em sombreamento facetado (ver C1-flat).

### Parte B — forma vs luz
- **Separação forma × luz** (decomposição por soma de quadrados, 2 geometrias × 5 técnicas de normal):
  - Redondeza R: **94% vem da normal**, 3,6% da geometria e 2,8% da interação.
  - Fração de platô ("prateleira"): 95% vem da normal.
  - A silhueta é 100% geometria: IoU entre técnicas = 1,000. Entre a geometria redonda e a prateleira,
    IoU = 0,966.
- **Geometria-prateleira com normais suaves**: R 0,80 e platô 13,7%. A mesma geometria com a técnica
  escolhida (`region_sphere`: esfera-proxy com peso suave por região e queda junto ao sulco) dá R 0,978 e
  platô 2,9%. As normais planas são as piores (platô 33–39%).
- **Pose e skinning**: transferir em repouso e depois aplicar LBS é exato em flexão. Na torção, o p95 vai a
  2,8° (45°) e 5,7° (90°), com máximo de 15,5°. Com a proxy presa ao osso em runtime, o p95 cai para
  2,0° e 4,1°. Recalcular as normais suaves na pose perde a edição (≈26°).
- **Sulco central** (sem AO/sombra): o contraste de luz no sulco vem **100% da normal**. A geometria entra
  pelo vinco de profundidade (linha de contorno), que nenhuma técnica de normal altera.
  - Normais suaves: Cg vai de 0,064 (G=0) a 0,26 (G=0,02).
  - Esfera com máscara dura: cria um vinco de luz (Cg 0,31–0,40).
  - Cápsula: apaga o gradiente (0,016), mas perde redondeza.
  - `region_sphere` com faixa 0,06: Cg 0,09 em G=0,01.
- **Toon**:
  - Normais planas: até 6 ilhas por banda e serrilhado ×1,8 na prateleira (2–3 ilhas e ×1,12 na redonda),
    além de 18.624 vértices com rachadura no contorno por casco invertido.
  - Normais soldadas (suave ou transferida): 0 rachaduras e 0 byte extra por vértice; com normal de contorno
    separada, seriam +4 bytes (oct16).
  - Custo: estimativa analítica de ~4–6 ALU por fragmento para cel. O contorno custa +1 draw call e 2× os
    vértices. Nada disso foi medido em celular.

### Parte C — a junção
- **Exportação + importação com compressão oct16**: as normais editadas sobrevivem em todas as técnicas,
  com máximo de 0,0035° e luminância ≤1/255.
  - Exceção — normais **planas**: 11/255. A quantização da posição desloca as arestas entre faces de normal
    diferente.
  - snorm8 (KHR_mesh_quantization): máximo de 0,37°, que fica **abaixo** do limiar de 0,5° do detector.
    Uma degradação de 8 bits passa sem alarme, com efeito visual de 1/255.
- **LOD1** (por pixel, nas massas): sphere 0,8°, capsule 1,0°, smooth 3,5°, region 5,9° (falha) e flat
  6,4°. A faixa estreita que preserva o sulco é o que o LOD serrilha.
- **Exportador sem normais** (normais planas pela especificação): p99 de 8–46° e erro de 58–108/255.
- **Detecção**:
  - O detector por vértice (>0,5°) mais o inventário pegaram rotações de ≥0,5° em 0,1% dos vértices e
    edições perdidas em ≥0,1% dos cantos editados.
  - Zero falso positivo em 20 round-trips limpos.
  - O detector **só por render** (local >3/255) não pegou nem 5° em 10% dos vértices; só pegou 10°.
    Conclusão: a verificação precisa comparar o canal de normal, não só a imagem.
- **Checklist único**: `python3 sim/run_all.py`. No Godot: `run_godot.sh`, que grava
  `results/godot/godot_checklist.md` com os mesmos critérios.

## O que o projeto Godot faz (quando rodado)
`godot_sandbox/sandbox/run_checklist.gd`:
1. Constrói o personagem (ArrayMesh, Skeleton3D, Skin, blend shape "respira" e três materiais nomeados).
2. Faz o bake em espaço UV num SubViewport, com dois **autotestes** antes:
   - lê linear 0,5 e espera 188 em sRGB;
   - escolhe a orientação do eixo Y pelo ponto de 16 mm.
3. Aplica padding por passes de dilatação.
4. Exporta e reimporta com `GLTFDocument`, com e sem `IMPORT_FLAG_FORCE_DISABLE_MESH_COMPRESSION` (64).
5. Mede inventário, desvio de normal (chave posição+UV), render comparativo, 6 poses × morph, C1 por
   técnica e C2.
6. O LOD só é medido depois de `--import` (importador do editor).

**Riscos conhecidos** (por isso "não executado" importa):
- semântica dos arrays de blend shape em `BLEND_SHAPE_MODE_NORMALIZED`;
- o que o `GLTFDocument` 4.7.2 faz com `ShaderMaterial` (é exatamente o que A2b vai medir);
- valor do flag 64 tirado da documentação;
- comparar `mesh_lod_threshold` 0 contra 1000 como forma de forçar o LOD;
- desempenho dos laços de `get_pixel` em GDScript (alguns segundos por imagem).

## Fontes consultadas (e onde foram usadas)
- Shaders não-Principled ficam brancos ou sem textura no Godot (→ perda modelada em A2):
  https://forum.godotengine.org/t/cant-import-stylized-shader-from-blender/81428 ·
  https://forum.godotengine.org/t/no-textures-with-gltf-2-0-export-from-blender/91283 ·
  https://gamineai.com/help/blender-4-2-glb-export-loses-materials-godot-4-metallic-roughness-import-fix
- Bake de procedural para GLB com validador pré-exportação (→ preflight + inventário):
  https://superhivemarket.com/products/kiln · https://github.com/Radivarig/godot-material-baker
- Padding/dilatação e mips (→ A1b): https://experienceleague.adobe.com/en/docs/substance-3d-painter/using/technical-support/workflow-issues/export-issues/texture-dilation-or-padding ·
  https://experienceleague.adobe.com/en/docs/substance-3d/bakers/bakers-settings/common-parameters ·
  https://lists.blender.org/pipermail/bf-committers/2013-February/039288.html ·
  https://lists.blender.org/pipermail/bf-committers/2013-February/039290.html ·
  margem × padding × bleed: https://developer.blender.org/T37426
- Espaço de cor por slot glTF (baseColor sRGB, normal linear) (→ A1c): https://luma.gl/docs/api-reference/gltf/gltf-materials ·
  especificação: https://registry.khronos.org/glTF/specs/2.0/glTF-2.0.html ·
  quantização: https://wallabyway.github.io/Khronos-glTF-repo-GHPages-test/extensions/2.0/Khronos/KHR_mesh_quantization
- Validador não garante normais nem skin; render de referência (→ verificação por render + canal):
  https://docs.vulkan.org/tutorial/latest/Advanced_glTF/Tooling_Production_Pipeline/04_gltf_viewer_audit.html ·
  https://www.khronos.org/Gltf · https://github.khronos.org/glTF-Render-Fidelity
- Métrica de diferença de imagem (alternativa perceptual ao erro local): https://research.nvidia.com/publication/flip
- LOD automático (meshoptimizer; problemas em malha com skin): https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html
- Opções do importador (generate_lods, force_disable_compression, ensure_tangents):
  https://docs.godotengine.org/en/4.4/classes/class_resourceimporterscene.html
- Compressão de atributos e normais octaédricas no Godot (→ caminho oct16):
  https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.2.html ·
  https://github.com/godotengine/godot/pull/46800 ·
  https://forum.godotengine.org/t/how-are-normals-tangents-stored-when-using-renderingserver-mesh-surface-update-vertex-region/140374
- API GLTFDocument: https://docs.godotengine.org/en/4.7/classes/class_gltfdocument.html
- Normais transferidas de proxy (esfera/cápsula) para cel-shading (→ Parte B):
  https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf · https://polycount.com/discussion/comment/2099538 ·
  https://polycount.com/discussion/comment/2344470 · https://docswell.com/s/ASW_Academy/5LVY67-GG-Toonline-Eng ·
  https://80.lv/articles/get-clean-normals-for-stylized-shading-with-this-free-blender-tool ·
  https://blenderartists.org/t/customizing-normals-tutorial-series/1369038 ·
  normal de esfera em runtime: https://forums.unrealengine.com/t/toon-shading-model/30226/384 ·
  normais em espaço de mundo precisam acompanhar a rotação: https://forums.unrealengine.com/t/cel-shader-using-world-space-normals/2846185
- Precisão de atributos em celular: https://developer.android.com/games/optimize/vertex-data-management
