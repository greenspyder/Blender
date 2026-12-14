# Verificação — sandbox bake+normais (2026-12-14)

Extraído para `~/workspace/claude-sandbox/bake-normais/mesh_delivery_sandbox/` (upload intacto; resultados do autor preservados em `results_autor/`). README, `results/checklist.md` e `results/criteria_issues.md` originais lidos antes de rodar. Sem commit/push/integração.

## Contexto de execução aqui
- Contenção extrema o tempo todo (loadavg até ~23 em 4 núcleos; dezenas de frentes/Godots). `sim/run_all.py` completo estourou timeout de 900 s e depois de 2400 s (autor: 71 s). Rodei as partes separadas, todas completas: B 85,6 s, C 881 s, A 1255 s — tempos não comparáveis aos do autor; correção funcional sim.
- Ambiente sem opencv: usei shim mínimo só de IO de imagem (imwrite/imread/cvtColor/putText via PIL); nenhuma medição passa por ele.
- VM reiniciou no meio (parte B tinha acabado de gravar o JSON; retomado do disco).
- Godot rodado com `nice -n 19` para não bloquear a prioridade de render do dono.

## Simulação — achados-chave confirmados, números idênticos aos do autor
- **Normal responde por ~94% da leitura redonda**: decomposição soma de quadrados aqui — redondeza R: normal 0,9362, geometria 0,0356, interação 0,0282; platô/prateleira: normal 0,9515, geometria 0,0067.
- **Normal de esfera por região corrige a prateleira**: geometria shelf com normais suaves R 0,801/platô 13,7% → `region_sphere` R 0,978/platô 2,9% (critérios B1b ≥0,95, B1c ≤5%: PASSA).
- **Normais editadas sobrevivem ao round-trip glTF (simulado oct16)**: máx 0,0034° em todas as técnicas, luminância ≤1/255 (exceção flat: 11/255).
- **LOD derruba a técnica do sulco**: LOD1 p95 por pixel nas massas — region_sphere 5,94° (limite 5°: FALHA), sphere 0,78°, capsule 0,96°, smooth 3,52°, flat 6,39°.
- **Verificação detecta perdas sem falso positivo**: recall 1,0 nas perdas injetadas (A2); C2 FP 0/20, detecta rotação ≥0,5° em 0,1% dos vértices e edição perdida ≥0,1%; detector só por render não pega 5° em 10% dos vértices.
- Parte A reproduziu: A1 oficial FALHA pela letra (p99 19, max_local8 18,31; diagnóstico mesmo SS: p99 2, local 2,94 — issue #1 do autor), A4 pior local 0,5625, pesos 3,3e-8.
- Veredito da simulação segue 16/24 PASSA pela letra, com os 6 critérios mal especificados registrados e não reescritos.

## Godot real 4.7.2 — o que só aqui se soube
- **Primeira execução falhou no parse** (89 erros): `class_name` (MeshPipeline/Baker/ProcChar) não registrado porque o projeto nunca foi importado. `run_godot.sh` não faz import antes do primeiro checklist — bug de ordem do script. Após `--headless --import`, classes registradas e checklist rodou (xvfb, OpenGL/llvmpipe): **10/14 PASSA**; após import do `_import/limpo.gltf` e nova rodada: **10/15 PASSA**.
- **Normais editadas sobrevivem no Godot real**: C1 todas as técnicas PASSA, p99 ~0,0036°, máx 0,0062°, 0 vértices sem correspondência (flags=0, com compressão). Inclusive `region_sphere` e `flat` (flat não falhou aqui como na simulação).
- **C2 no Godot real**: FP 0/10 ensaios limpos, detecta rotação ≥0,5°.
- **A2 no Godot real**: inventário limpo nada perdido; sem bake, os 2 materiais procedurais viram cor e são detectados (recall 2/2) — a perda modelada na simulação acontece de verdade no GLTFDocument.
- **Bake no Godot real tem bug de espaço de cor**: autoteste A1c FALHA — linear 0,5 lido como 128 (esperado 188 em sRGB). Consequência: A2c e A4 falham no render (max_local8 22,2/19,45, p99 38) apesar de inventário/normais/pesos corretos. É o lado Godot do baker que está errado, não a técnica.
- **LOD real**: C1-LOD FALHA com p95 34,5° — mas é corpo inteiro sem máscara de massas e `lod_threshold` 0 vs 1000 (força LOD extremo; silhueta muda), não comparável aos 5,94° da simulação. Confirma direção (LOD machuca), não o número.
- A1a no Godot: oficial FALHA (p99 5, local 16,64), diagnóstico mesmo SS p99 3/local 2,70 — mesmo padrão da simulação.

## O que transfere
- **Nádegas/barriga/coxas achatadas**: se a silhueta está certa e a leitura está prateleira, a causa provável é normal, não geometria (94–95%). Normal de esfera/cápsula por região com máscara suave (faixa junto ao sulco) é a técnica a testar nessas massas — barata, sem remalhar. Silhueta não muda: não corrige contorno errado, só luz.
- **Sulco entre massas** (nádegas, peito): contraste de luz do sulco é 100% normal sem AO; máscara dura cria vinco de luz, cápsula apaga separação. Faixa suave é o meio-termo medido.
- **Verificação de entrega de malha**: inventário + comparação do canal de normal (não só imagem) detecta perda de bake/material/normal sem falso positivo — adotável já como checklist em um comando.
- **LOD automático é risco** para normal editada com faixa estreita: ou desliga LOD nas massas, ou usa técnica larga (esfera/cápsula puras, p95 <1° na simulação).
- **Detalhe pequeno**: textura 2 mm em 1024; geometria precisa ~3 espaçamentos de vértice (16 mm em grade 5 mm) — grade fina onde há detalhe autorado.

## Plano de adoção (por ganho)
1. Checklist de verificação (inventário + canal de normal) em toda entrega de malha — ganho certo, já provado aqui e no Godot real.
2. Teste de normal por região (esfera/cápsula com máscara) em nádegas/barriga/coxas em scratch, render sem roupa afastado/perfil lado a lado com a referência — antes de mais iteração de geometria nessas massas.
3. Corrigir o baker Godot (espaço de cor sRGB do atlas) e o `run_godot.sh` (import antes do primeiro checklist); revalidar A1c/A2c/A4.
4. Decidir LOD: desligar nas massas com normal editada ou trocar a técnica por esfera/cápsula larga; medir LOD real com máscara de massas, não corpo inteiro.
5. Critérios mal especificados (A1a/A2c SS, B3 gradiente, B4 ilhas) só se reescrevem em rodada nova, registrados.
