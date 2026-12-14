# Soft Contact Sandbox — RODADA 2: máscara do bojo com alcance original (Godot 4.7.2)

> **O Godot não está instalado neste ambiente** (`which godot` vazio). Nada foi executado no Godot.
> Todos os números vêm do espelho Python/C (`tools/mirror/`). Pela regra R4, isso não é o veredito do Godot. Os comandos estão na seção R2.6.
> A rodada 1 continua documentada a partir de "Rodada 1" mais abaixo.

## R2.0 Veredito pela letra (espelho)

| Objetivo | Config | Resultado |
|---|---|---|
| 1. Máscara com alcance original | **R2A** (Le = 2,0w) | Afundamento máx 0,07–0,17·r (limite 0,25: **passa**), folga mín +0,056·r (**passa**), interpenetração 0. **Reprova o conjunto**: C7 em D ≥ 0,09 (2,7–7,3%), C6 em D ≥ 0,09 (0,75 s / ∞), C9 (10 acionamentos do limite), C3 em D = 0,02, C5. |
| 2. Varredura do alcance | **R2S** (Le/w ∈ {2,0; 1,75; 1,5; 1,25; 1,0; 0,75}) | O afundamento fica plano (0,167–0,169·r) em todo o alcance; só a penetração muda. No nível 3 a folga cai de +0,056 para −0,40·r. No nível 4, Le = 1,0 e 0,75 não penetram (H1 confirmada: é corda de triângulo). **Ótimo pela regra (nível 3): Le = 2,0w**, ou seja, o alcance original. |
| 3. Retorno ao repouso e volume | **R2C** = R2A + ativação por proximidade + bojo por cúbica + limitador suave | D = 0,09 e 0,12: recuperação **0,000 s**, volume **0,63% / 1,08%** (limite 2%). |
| 4. Manter o resto | R2C | Canal aberto a 1,17–1,20·D, afundamento ≤ 0,13·r, folga ≥ +0,05·r, interpenetração 0, limite do jiggle 0, nos 60 s contínuos, nos níveis de malha 3 e 4. |

**R2C não passa tudo pela letra.** Restam duas reprovações, ambas nos critérios que a rodada 1 já apontou como mal especificados e que, por regra (R6), não foram afrouxados:

- **C3 em D = 0,02, v = 0,5** (lateral 0,738·r < 0,9·r): a folga da costura já é maior que o objeto, então não há nada a afastar.
- **C5**: inclinação 0,956 < 1,0 (R² = 0,989).

Em D = 0,04, 0,06, 0,09 e 0,12, o R2C passa todos os critérios por corrida. A ablação R2C_noact mostra que a ativação por proximidade é o que resolve a recuperação (sem ela, 0,73 s / ∞ em D = 0,09 / 0,12).

Detalhes: `results/mirror/REPORT_R2.md`, `r2_sweep.json`, `fig_r2_fronteira.png`, `fig_r2_volume_recuperacao.png`.

## R2.1 Pesquisa: o que outros sistemas fazem e o que mudou

| Fonte | O que diz | Como entrou |
|---|---|---|
| Maya Muscle, *cMuscleSmartCollide* — https://download.autodesk.com/us/Maya/2009help/files/Muscle_Nodes_cMuscleSmartCollide_node_.htm · *Smart Collision* — https://download.autodesk.com/us/maya/2011help/files/Collision_Smart_Collision.htm | Os pesos são pintados em volta do corpo inteiro, mas só são acionados na direção em que as partes se aproximam, com uma queda a partir dessa direção. | **Máscara direcional do bojo:** β·(1 − smoothstep(0; 0,5; N·p̂)). Faces voltadas para o avanço não incham. |
| Patente US 10.803.660, *Real-time collision deformation* — https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10803660 · https://Patents.justia.com/patent/10803660 | Usa uma fronteira inflada do objeto para suavizar a queda, um raio de bojo proporcional à profundidade de penetração e um decaimento por distância geodésica pré-calculada. A deformação é por quadro, independente do histórico. | **Ativação por proximidade**: o campo só existe dentro de uma fronteira inflada de 0,5w em volta do objeto, calculada no quadro atual. Isso eliminou a deformação residual com o objeto parado fora. |
| Brunel, Bénard, Guennebaud, *A time-independent deformer for elastic contacts* — https://history.siggraph.org/?p=121275 | O deformador processa cada quadro de forma independente, com preservação de volume e bojo espalhado de forma anisotrópica. | Confirma a escolha de ativação sem histórico. O espalhamento anisotrópico fica como próximo passo (não implementado). |
| Patente US 10.134.167, *Using curves to emulate soft body deformation* — https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10134167 | Limita a influência por distância geodésica máxima e por curvatura geodésica máxima (135° típico) para manter a deformação numa região do corpo. | Mesma ideia da máscara por orientação: limitar o bojo à parte da superfície que "vê" o contato. |
| Maya *Proximity Falloff* — https://help.autodesk.com/cloudhelp/2023/ENU/Maya-WhatsNewPR/files/GUID-022361E5-3964-4ACD-BCD2-FA14CABFFA5C.htm · *Soft Modification* — https://help.autodesk.com/cloudhelp/2025/ENU/Maya-Basics/files/GUID-A318703D-75E2-4F8D-AD87-EC813C8677C3.htm | A influência é controlada pela proximidade de outra geometria, e a queda pode ser restrita por eixo. | Ativação por proximidade em vez de alcance fixo ao longo do caminho. |
| Maya Muscle *MultiCollide* — https://download.autodesk.com/us/Maya/2009help/files/Muscle_Nodes_cMuscleMultiCollide_node_.htm | Depois da colisão, relaxamento e suavização da região de queda, com um controle para reter volume. | Armadilha registrada: suavizar depois do contato muda o volume. Por isso a compensação aqui é feita por último, com a cúbica. |

**Armadilhas confirmadas nesta rodada:**

- **Queda mais curta que a aresta da malha deixa o objeto atravessar a corda do triângulo** (R2S nível 3 vs nível 4). Na prática, o alcance mínimo é limitado pela densidade da malha, não só pelo tamanho do objeto.
- **Bojo grande (amplitude de 6 cm numa massa de 16 cm em D = 0,12) não é linear em volume.** A estimativa linear erra 3,9%; a cúbica exata, com coeficientes de repouso, erra ≤ 0,3%.
- **Ativação por proximidade cria um "salto" quando liga e desliga** (diagnóstico abaixo).

## R2.2 O que mudou no método (R2C)

```
(i)   A = 1 − smoothstep(0, 0.5·w, gap_min)           gap_min = min_{costura} |p − eixo| − r, posição só com jiggle; o campo inteiro × A
(ii)  amp: c1·a + c2·a² + c3·a³ = −ΔV̂_canal (4 Newton), c_k pré-calculados em repouso para a direção de avanço (exatos p/ malha triangular)
(iii) jiggle: aceleração extra −8K·(|o| − 0,6·L)·ô acima de 60% do limite L (limite duro mantido e contado no C9)
máscara: β_i ← β_i · (1 − smoothstep(0, 0.5, N_i·p̂));  alcance Le = 2,0·w (original, ótimo da varredura)
```

- **Godot:** `scripts/contact_sim.gd` aceita os métodos `R2A`, `R2A_Le<x>`, `R2C` e `R2C_noact`. O shader `contact_parting.gdshader` ganhou os uniforms `act`, `bulge_mask`, `mask_lo` e `mask_hi`.
- **Coeficientes da cúbica:** dependem da direção de avanço. No sandbox ela é fixa, então são calculados uma vez. Num caso geral, recalcule quando a direção mudar (um laço sobre os triângulos).

## R2.3 Custo

| Laço | Medido (C escalar −O2, Xeon 2,1 GHz) | Estimativa mobile (×6) | Onde roda |
|---|---|---|---|
| Campo R2C completo por vértice (afim + canal + ativação + bojo com máscara + normal) | 24,6–28 ns/vért. → 16–18 µs para 642 v | ~0,1 ms | **vertex shader** (GPU) |
| Estimativa de volume (407 v da costura) | 14–16 ns/vért. → 6 µs | ~0,04 ms | CPU |
| Ativação por proximidade (407 v) | 2,5 ns/vért. → 1 µs | ~0,006 ms | CPU |
| Amplitude cúbica | 4–6 ns por região | desprezível | CPU |

- **GPU:** **não medida** (sem GPU nem Godot aqui). A cena `scenes/bench_gpu.tscn` mede no aparelho: 64 instâncias × 2 regiões, 3 modos do shader, tempo de GPU do viewport, ns por vértice acima do modo só afim, gravado em `results/godot/bench_gpu.json`.
- **GDScript:** o laço da costura continua não medido aqui. `tests/run_all.gd` grava `amp_loop_us_per_region` e `step_us`.

## R2.4 Tetos honestos

1. **Salto de ativação** (diagnóstico, fora dos critérios declarados). Com o R2C, o maior salto do deslocamento num quadro chega a 1,07 cm (D = 0,12, v = 0,1), cerca de 6× o passo do objeto e 3× o da ablação sem ativação. Na tela isso pode aparecer como um "pop" quando o objeto encosta ou sai. Próximo passo: rampa temporal na ativação, ou fronteira inflada maior (com custo na recuperação). Não testado.
2. **C3 e C5 continuam reprovando pela letra.** O método não os resolve sem "inventar" afastamento quando a folga já existe, e não fiz isso.
3. **O limitador suave do jiggle foi dimensionado para o impulso máximo do cenário (0,6 un/s).** Impulsos maiores podem voltar a atingir o limite duro.
4. **Paridade shader × CPU** é por revisão de código. O GDScript novo não foi parseado por um Godot real.
5. **Escopo:** costura entre bandas, objeto entrando perpendicular ao próprio eixo, direção de avanço fixa por contato.

## R2.5 Recomendação

- **Usar o R2C** com o alcance original (Le = 2w).
- **Para mobile com malha grossa (nível 3), não encurtar o alcance**: a varredura mostra que encurtar não reduz o afundamento (que é plano) e só cria penetração. Em malha densa (nível 4), alcances até 0,75w são seguros.
- **Antes de produção, tratar o salto de ativação** (teto 1).

## R2.6 Como rodar

```bash
unzip soft_contact_sandbox_r2_patch.zip -d ~/sandbox && cd ~/sandbox/soft_contact_sandbox
godot --headless --path . --import
godot --headless --path . -s res://tests/run_all.gd          # rodada 2 (padrão): R2A_Le2.00..0.75, R2C, R2C_noact × 5 diâmetros, 60 s contínuos cada
godot --headless --path . -s res://tests/run_all.gd -- --contact --level=4 --methods=R2A_Le1.00,R2A_Le0.75,R2C --dump-every=30   # nível 4 (H1)
godot --path . res://scenes/bench_gpu.tscn                     # custo do shader na GPU (precisa de janela/GPU)
python3 tools/analyze_godot.py                                 # veredito pela letra + C5 + fronteira + paridade vs espelho -> results/godot/VERDICT.md
```

Espelho (já executado):

```bash
cd tools/mirror && gcc -O3 -shared -fPIC -o libwind.so wind.c -lm
python3 contact_sim.py --level 3 --methods R2A --tag _r2_Le2.00
for le in 1.75 1.50 1.25 1.00 0.75; do python3 contact_sim.py --level 3 --methods R2A --set Le_rel=$le --tag _r2_Le$le; done
for le in 1.00 0.75; do python3 contact_sim.py --level 4 --methods R2A --set Le_rel=$le --wind-every 30 --tag _r2_Le$le; done
python3 sweep_r2.py && python3 contact_sim.py --level 3 --methods R2C,R2C_noact --tag _r2C && python3 contact_sim.py --level 4 --methods R2C --wind-every 30 --tag _r2C
gcc -O2 -o bench bench.c -lm && ./bench > ../../results/mirror/bench_x86_r2.jsonl && python3 report_r2.py
```

O analisador foi testado aqui com saídas sintéticas no formato do Godot, incluindo nomes de método com sufixo. A paridade com o espelho deu diferença ≤ 5e-9.

---

# Rodada 1

## Soft Contact Sandbox — abertura de canal sob contato + silhueta redonda sob deformação (Godot 4.7.2)

Sandbox genérico com geometria 100% procedural (elipsoides e cápsulas). Não usa nenhum asset externo nem conteúdo de produto.

> **Godot não está instalado no ambiente onde isto foi construído.** Nada aqui foi executado no Godot.
> Todos os números abaixo vêm do **espelho Python/C** (`tools/mirror/`), que implementa a mesma matemática linha a linha.
> Pela regra R4 de `criteria/criteria.json`, eles **não** são o veredito Godot. O veredito Godot só existe depois que você roda
> o comando da seção 7.

---

## 0. Resumo do veredito (pela letra das regras, espelho)

| Cenário | Melhor método | Passa tudo? | O que reprova (resumo) |
|---|---|---|---|
| Contato (abertura de canal) | **M** (canal lateral varrido + bojo de volume) | **Não** (4–8 reprovações por diâmetro) | C2 (o bojo empurra a face de trás na direção do avanço, e a métrica conta isso como afundamento), C9 (o limite do jiggle é atingido nos impulsos do cenário, em todos os métodos), C3 em D=0.02, C6 em D≥0.09, C7 em D=0.12, C5 (inclinação 0.947 < 1.0) |
| Silhueta sob pose extrema | **IMP** (DQS + reprojeção na iso-superfície smin), malha T8 ou T4J | **Não** (6 reprovações em todas as configurações) | Dobra interna com triângulos invertidos a partir de 63–75° em **todos** os métodos; S2/S3 reprovam já na pose de repouso (piso de medição, ver §5.3) |
| Custo | campo de contato em vertex shader + laço de volume na CPU | estimativa: sim (em código nativo); GDScript: não medido | ver §5.4 |

O que funcionou claramente, mesmo reprovando pela letra:

- **Sem cratera no campo de abertura:** a componente do campo M ao longo do avanço é exatamente 0 (M_nb: afundamento 0.000·r em todos os diâmetros). As linhas de base B1 e B2 afundam 1.0–1.15·r.
- **Canal aberto até a boca:** a largura mínima ficou entre 1.17·D e 1.20·D. Nas linhas de base ficou entre 0.001·D e 0.11·D.
- **Folga positiva em relação ao objeto:** a folga mínima ficou entre +0.06·r e +0.14·r, contra cerca de −1.0·r (objeto inteiro dentro da massa) nas linhas de base.
- **Interpenetração zero** entre as massas, com jiggle acoplado e impulsos, nos 60 s contínuos.
- **Silhueta externa redonda:** com o IMP, a silhueta ficou a ≤ 0.04·R da referência até cerca de 100–119° (T8/T4J). LBS e DQS saem da tolerância a partir de cerca de 22°.

---

## 1. Pesquisa: como outros sistemas fazem e o que isso mudou no desenho

| Fonte | O que diz | Como entrou no desenho |
|---|---|---|
| Patente US 10,803,660, *Real-time collision deformation* — https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10803660 | Ao redor do contato, a malha recebe um bojo para preservar volume. A compensação decai com a distância geodésica, e as distâncias podem ser pré-calculadas. | Separamos o deslocamento de contato em dois termos: **campo de contato + bojo de compensação**. O peso do bojo é pré-calculado por vértice, como na patente. |
| Vaillant et al., *Implicit Skinning: Real-Time Skin Deformation with Contact Modeling*, SIGGRAPH 2013 — https://imagine.inrialpes.fr/people/Damien.Rohmer/documents/publications/13_siggraph_implicit_skinning/13_siggraph_implicit_skinning.html · https://researchportal.bath.ac.uk/en/publications/implicit-skinning-real-time-skin-deformation-with-contact-modelin/ | Método puramente geométrico para contato e bojo em tempo real. Funciona como pós-processo do skinning, reprojetando os vértices em superfícies implícitas. | É o método **IMP**: reprojeção de Newton numa iso-superfície smin das distâncias aos ossos. Primitivas analíticas, com custo de vertex shader. |
| Vaillant et al., *Robust Iso-Surface Tracking for Interactive Character Skinning*, SIGGRAPH Asia 2014 — https://history.siggraph.org/?p=209916 | Trata movimentos extremos, contato e deslizamento acompanhando a iso-superfície ao longo do tempo. | Armadilha confirmada aqui: sem esse tratamento, a dobra interna inverte triângulos (S6). Fica como próximo passo (§6). |
| Rohmer/Vaillant (blog técnico) — https://solaire.cs.csub.edu/aestus/implicit-skinning-part-1/ | Detalha o pipeline: segmentar por pesos, criar superfícies implícitas por segmento, unir, e então relaxar, suavizar e projetar. | Confirma que a relaxação tangencial faz parte do método completo. Nossa versão simplificada não a tem, e por isso o teto declarado. |
| Mancewicz et al., *Delta Mush*, SIGGRAPH Talks 2014 — https://unpaywall.org/10.1145%2F2633374.2633376 | Suaviza deformações arbitrárias sem perder o detalhe original. Permitiu binds mais simples e rigs mais leves. | Alternativa para a silhueta. **Não implementada** (teto). |
| Le & Lewis, *Direct Delta Mush Skinning and Variants*, 2019 — https://media.contentapi.ea.com/content/dam/ea/seed/presentations/direct-delta-mush-and-variants.pdf | A versão iterativa do Delta Mush impedia a adoção em engines de tempo real. A forma direta resolve isso. | Candidata para mobile, se o IMP não for corrigido. Não medida. |
| *Enhanced Direct Delta Mush* — https://arxiv.org/pdf/2101.02798 | DM/DDM falham com escala não uniforme (squash & stretch). | Motivo de o jiggle ser **afim com det = 1**, aplicado fora de qualquer suavização. |
| Patentes de *pose space deformation* / blendshapes corretivos — https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/11328467 · https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/11798215 | Blendshapes aplicados por peso e corretivos acionados pela pose. | É o método **PSD**: corretivos gravados do IMP_V em 50/100/150° sobre LBS (o caminho mais portátil no Godot). |
| Müller et al., *Meshless Deformations Based on Shape Matching*, 2005 — https://cg.informatik.uni-freiburg.de/publications/2005_SIGGRAPH_deformationShapeMatching.pdf · Henriques/Wünsche — https://www.cs.auckland.ac.nz/%7Eburkhard/Publications/journalCompAssisRadiologySurgery2007HenriquesWuenscheMarks.pdf | Rápido, simples e incondicionalmente estável. Não exige conectividade de malha. | Inspirou o jiggle **por região** (afim + mola) em vez de massa-mola por vértice. |
| Abu Rumman & Fratarcangeli, survey — https://publications.lib.chalmers.se/records/fulltext/251773/local_251773.pdf · Skinning PBD com volume — https://bura.brunel.ac.uk/bitstream/2438/21213/2/FullText.pdf | A física dá jiggle, preservação de volume e contato, mas custa caro. LBS é o padrão do tempo real. | Mantivemos uma solução geométrica e analítica (vertex shader), sem solver. |
| Galoppo et al., *Soft Articulated Characters with Fast Contact Handling*, 2007 — https://gamma.cs.unc.edu/ABDEFO/downloads/gotgl-eg07-abdefo.pdf | Colisões e deformação de superfície em tempo real são difíceis. | Referência de escopo: o nosso caso é cinemático, não dinâmico. |
| Godot docs, SoftBody3D — https://docs.godotengine.org/en/4.0/classes/class_softbody3d.html · https://docs.godotengine.org/es/4.x/tutorials/physics/soft_body.html | A doc avisa sobre bugs conhecidos e não recomenda SoftBody3D para personagem jogável. Recomenda Jolt para soft body. | **Não usamos SoftBody3D**: deformação por campo analítico no shader. |
| Kintzel, *Procedural Animations with SoftBody Physics in Godot* (2026) — https://chaotic-pan.github.io/images/MA/MA_Kintzel.pdf | Separa a malha em seções do corpo para uma simulação mais rápida e estável (massa-mola própria). | Reforça a divisão **por região** (cada massa com seu jiggle e seu acoplamento). |
| Maya Jiggle deformer — https://help.autodesk.com/cloudhelp/2016/ENU/Maya/files/GUID-A8AA6851-EF43-4ECE-8E63-12B0F277FB0A.htm | Rigidez, amortecimento e velocidade máxima são parâmetros de jiggle. | Parâmetros de mola por região, com **limite de amplitude** (o C9 mede quando ele é atingido). |
| Spring shaders (Godot) — https://lucasvanmol.github.io/posts/spring-shaders | Mola integrada no script e passada como uniform. | Mesmo padrão: estado na CPU, deformação no shader. |
| Vollmer et al., deformação em GPU para mobile — https://diglib7.eg.org/bitstream/handle/10.2312/cgvc20161303/097-104.pdf | Deformação na CPU é lenta e exige reenviar vértices. Em mobile isso pesa mais. | Divisão CPU/GPU da §4.4. |

Referências de **medição**, que não fazem parte do runtime e não foram pesquisadas nesta sessão: o número de enrolamento generalizado (Jacobson et al., 2013) para detectar interpenetração, e a distância ponto–triângulo de Ericson (*Real-Time Collision Detection*, §5.1.5).

**Armadilhas comuns que a pesquisa indicou e o sandbox confirmou:**

1. A resposta de colisão "projetar o vértice para fora do objeto" (B1) **produz exatamente a cratera**.
2. Um empurrão radial a partir do eixo atual (B2) **fecha o caminho atrás do objeto** (canal mínimo de 0.006–0.06·D).
3. A reprojeção implícita sem tratamento de contato **inverte triângulos** na dobra interna.
4. A compensação de volume por estimativa de 1ª ordem perde precisão com deslocamentos grandes (D/R0 ≥ 0.56).

---

## 2. O que o sandbox faz

```
scripts/soft_math.gd        núcleo matemático (porte 1:1 de tools/mirror/softcore.py)
scripts/contact_sim.gd      cenário de contato (caminho CPU medido; modo só-estado p/ o shader)
scripts/joint_sim.gd        cenário de silhueta (LBS, DQS, IMP, IMP_V, PSD)
shaders/contact_parting.gdshader  campo do canal + bojo + jiggle afim, normal exata (Sherman–Morrison)
shaders/joint_implicit.gdshader   LBS/DQS/implícito, normal = gradiente do campo
scripts/main.gd + scenes/main.tscn  demo interativo (1-5 diâmetro, M método, G GPU/CPU, J junta, T topologia, P pausa)
tests/run_all.gd            teste headless: 60 s contínuos por configuração -> results/godot/
tools/analyze_godot.py      aplica criteria.json aos dumps do Godot com o MESMO código de métrica + paridade vs espelho
tools/mirror/*              espelho Python/C (contact_sim.py, joint_sim.py, bench.c, wind.c, report.py)
criteria/criteria.json      critérios e regras de decisão declarados ANTES de rodar (sha256 em criteria.sha256)
criteria/CHANGELOG_pos_execucao.md  tudo o que mudou depois da 1ª execução
results/mirror/             medições do espelho (REPORT.md, *.json, *.npz, gráficos, silhuetas PNG)
```

### 2.1 Cenário de contato

- Duas massas elipsoidais de raios (0.16, 0.17, 0.15), com 4 mm de folga na costura. Malha icosférica de nível 3 (642 vértices por massa); o nível 4 (2562) foi usado como sensibilidade.
- Um cilindro (cápsula vertical, meia-altura 0.25) entra pela frente na costura até o plano central, fica 1 s, sai e espera 1.5 s.
- Velocidades na mesma corrida de 60 s: 2 ciclos a 0.1, 4 ciclos a 0.5 e 6 ciclos a 2.0 un/s.
- Diâmetros: 0.02, 0.04, 0.06, 0.09 e 0.12.
- Jiggle acoplado ligado o tempo todo: balanço da raiz (0.9 Hz e 1.8 Hz) e impulsos em 10, 30 e 52 s.
- Métodos comparados:

  | Método | O que faz |
  |---|---|
  | B0 | nada (o clipping) |
  | B1 | projeção radial para fora do objeto (colisão clássica) |
  | B2 | empurrão radial suave a partir do eixo atual |
  | M_nb | canal lateral, sem bojo |
  | M | canal lateral + bojo |

### 2.2 Cenário de silhueta

- Membro redondo: cápsula com R = 0.12 e dois ossos de 0.35, dobrando 0→150→0° com período de 10 s, durante 60 s.
- Silhueta amostrada a cada 0.25 s (240 amostras por corrida).
- Topologias:

  | Topologia | Descrição |
  |---|---|
  | T2 | 2 anéis por R |
  | T4 | 4 anéis por R |
  | T8 | 8 anéis por R |
  | T4J | 4 anéis por R, com 12 na zona da junta |
  | T4H | 4 anéis por R, com laços inclinados 30° (variante de **direção** de topologia) |

---

## 3. Funções e curvas

### 3.1 Campo de abertura lateral (método M)

O **núcleo do canal** é o paralelogramo varrido pelo eixo do objeto (direção â, meia-altura h) desde o ponto de entrada S0, ao longo da direção de avanço p̂, com comprimento Lp. Lp = profundidade do canal + w: o núcleo cobre a frente do objeto.

Para cada vértice p (já com o jiggle aplicado):

- **u**: coordenada ao longo de â, limitada a [−h, h].
- **t**: coordenada ao longo de p̂, limitada a [0, Lp].
- **e**: distância além do núcleo nessas duas direções (zero dentro do núcleo).
- **s**: coordenada lateral com sinal, s = (p − S0)·n̂·sgn_região, onde n̂ = â × p̂. O sinal é escolhido **por região**: cada massa sempre se afasta do canal para o seu próprio lado.

O deslocamento usa um perfil softplus de compressão monotônica:

```
d(p) = sgn · n̂ · m(s) · α(e)

m(s) = k · ln(1 + exp((w − s)/k))     com w = 1.1·r (meia-largura) e k = 0.5·w
α(e) = 1 − smoothstep(0, Le, e)       com Le = 2·w (onda de proa à frente e além das pontas)
```

Propriedades:

- **Folga garantida:** para s ≥ 0, s + m(s) ≥ w.
- **Material que cruzou o plano é comprimido para ~w, sem rasgar:** para s ≪ 0, s + m(s) ≈ w.
- **Sem dobra:** d/ds (s + m) = sigmoid((s − w)/k) > 0.
- **Sem cratera por construção:** d ⟂ p̂, então o campo não tem componente ao longo do avanço.
- **Recuperação:** o fim do canal acompanha o objeto instantaneamente quando ele avança. Quando ele recua, segue uma mola criticamente amortecida (ω = 30 rad/s), e o canal fecha suavemente atrás dele.

### 3.2 Bojo de volume

```
ΔV̂ = Σ_{i ∈ costura} d_i · (AV_i ⊘ S)            AV = vetor-área do vértice; S = squash do jiggle; costura = N·u_viz > −0.25
amp = clamp(−ΔV̂ / den0, 0, 0.5·R0)              den0 = Σ β_i (N_i·AV_i), pré-calculado em repouso
β_i = 16x²(1−x)²,  x = clamp((N_i·u_viz + 0.7)/0.9, 0, 1)   (borda ao redor da costura, nunca encarando a vizinha)
bojo_i = amp · β_i · N_i
```

### 3.3 Jiggle acoplado (por região, volume exato)

```
o'' = −K·o − C·o' − a_raiz − Kc·(o − o_viz)       K = (2π·2.5 Hz)², ζ = 0.12, Kc = 0.3·K; |o| ≤ 0.25·R0
S = diag(1/√s, s, 1/√s),  s = clamp(1 + o_y/R0, 0.85, 1.15)      ⇒ det S = 1
```

Restrição de não-interpenetração entre as massas: a separação em x deve ser ≥ soma das semilarguras com squash + 2 mm. A correção é dividida igualmente entre as duas massas, e a velocidade relativa de aproximação é zerada.

### 3.4 Silhueta (método IMP / IMP_V)

```
F(x) = smin_k(d1, d2) = min(d1,d2) − h²k/4,  h = max(k − |d1−d2|, 0)/k,  k(θ) = 0.8·R·(1−cos θ)/2   (k = 0 em pé: tubo exato)
p ← p − (F(p) − (R + ε(θ)·ζ)) · ∇F/|∇F|²     3 iterações, partindo do DQS; ζ = 1 − smoothstep(1.5R, 2.5R, |y_rest|)
normal = ∇F/|∇F|  (no shader)
```

- ε(θ) é uma LUT de volume, gerada por bisseção (`generated/joint_lut.gd`).
- **PSD:** Δ_k = M_v(θ_k)⁻¹·IMP_V(θ_k) − p_rest para as chaves 50/100/150°, interpoladas linearmente no ângulo sobre o LBS.

---

## 4. Critérios declarados antes de rodar

Os critérios estão em `criteria/criteria.json`, com sha256 `9747dc38b0ce8ae5a0bd6000e329367daffb23deb11f52adaff12ec027219166`, declarados em 2026-12-13T15:09:29Z, antes da primeira execução. Os limiares não foram alterados depois. Cada resultado grava o hash, e o analisador acusa se o arquivo mudou.

**Contato:**

| Critério | Limiar |
|---|---|
| C1 folga | ≥ −0.05·r |
| C2 afundamento ao longo do avanço | ≤ 0.25·r |
| C3 afastamento lateral na fase de segurar | ≥ 0.9·r |
| C4 canal aberto até a boca | ≥ 0.95·D |
| C5 largura × D | R² ≥ 0.98, inclinação entre 1.0 e 1.5 |
| C6 recuperação | ≤ 0.5 s |
| C7 volume | ≤ 2% |
| C8 interpenetração | ≤ 0.01·R0 |
| C9 limite do jiggle | 0 acionamentos |

**Silhueta:**

| Critério | Limiar |
|---|---|
| S1 desvio | ≤ 0.04·R |
| S2 sulco | ≤ 0.02·R |
| S3 pico de curvatura | ≤ 1.25 × o da referência + 0.5 |
| S4 volume | ≤ 3% |
| S5 diedro na junta | ≤ 30° |
| S6 triângulos invertidos | 0 |

**Custo:** CPU ≤ 0.5 ms e vertex shader ≤ 0.1 ms por região, em estimativa mobile.

**Regras de decisão:**

- **R1:** um único quadro fora do limiar reprova.
- **R2:** nenhum ajuste de limiar depois de rodar.
- **R3:** recomenda-se o método que passa tudo; se nenhum passar, o com menos reprovações.
- **R4:** espelho ≠ Godot.
- **R5:** custo mobile é estimativa até ser medido no aparelho.

**Protocolo:** cada configuração roda 60 s contínuos de tempo simulado desde t = 0 (3600 passos de 1/60 s), sem trials curtos.

**Mudanças depois da 1ª execução** (detalhes em `criteria/CHANGELOG_pos_execucao.md`):

- **Bug corrigido:** o bojo nunca era aplicado. O anel caía inteiro na zona mascarada, e o conjunto de estimativa cobria 57 de 275 vértices afetados.
- **Variante pós-hoc rotulada:** M_ph, que **não** entra no veredito.

---

## 5. Medições (espelho Python/C; detalhes em `results/mirror/REPORT.md`)

### 5.1 Contato — por diâmetro (pior caso entre as 3 velocidades)

| Método | D | Folga mín/r | Afundamento máx/r | Canal mín/D | Volume máx | Interpen./R0 | Recuperação máx |
|---|---|---|---|---|---|---|---|
| B0 | todos | ≈ −1.00 | 0 | 0.02–0.11 | 0 | 0 | — |
| B1 | todos | ≈ −1.00 | 1.01–1.08 | 0.001–0.04 | até 5.2% | até 0.032 | 0 |
| B2 | todos | ≈ −1.00 | 1.09–1.15 | 0.006–0.06 | até 7.4% | até 0.016 | até ∞ |
| M_nb | 0.02 / 0.06 / 0.12 | 0.056 / 0.128 / 0.144 | 0 / 0 / 0 | 1.20 / 1.18 / 1.17 | 1.5% / 6.8% / 20.7% | 0 | 0.02 / 0.32 / ∞ s |
| **M** | 0.02 / 0.06 / 0.12 | 0.056 / 0.128 / 0.144 | 0.32 / 0.48 / 0.74 | 1.20 / 1.18 / 1.17 | **0.04% / 0.48% / 3.8%** | 0 | 0.02 / 0.32 / ∞ s |
| M nível 4 | 0.02 / 0.06 / 0.12 | 0.104 / 0.128 / 0.144 | idem M | 1.19 / 1.18 / 1.17 | 0.04% / 0.51% / 4.1% | 0 | idem |

Por que o B0 tem folga ≈ −1.00·r: o objeto inteiro fica dentro da massa.

**Leitura:**

- A velocidade (0.1 a 2.0 un/s) **não altera** a folga, o canal nem a interpenetração do M. A abertura avança instantaneamente com o objeto; só o fechamento tem mola.
- O afundamento > 0 do **M** vem só do bojo nas faces de trás (normal ≈ −z). O M_nb mostra que a componente de abertura é exatamente 0.
- A variante pós-hoc M_ph (bojo sem faces voltadas para o avanço + Le = 1·w):
  - zera C2 em todos os diâmetros (afundamento máx 0.06–0.17·r) e recupera em ≤ 0.12 s até D = 0.06;
  - **mas** a folga do D = 0.02 cai para −0.25·r, porque a proa mais curta não abre a tempo;
  - **conclusão:** mascarar o bojo resolve C2, e encurtar a proa não é de graça. A combinação "máscara + Le = 2w" não foi rodada.
- **C6 em D ≥ 0.09:** o objeto "fora" fica parado em z = 0.30, a 0.09 da frente das massas, ainda dentro do alcance da proa (2·w = 0.13). A deformação de antecipação nunca zera. Isso é efeito de desenho, não ruído.
- **C3 em D = 0.02:** quando o squash do jiggle abre a costura acima do diâmetro do objeto, não é preciso afastar nada, mas o critério exige ≥ 0.9·r assim mesmo. O critério está mal especificado, e reprova pela letra.
- **C5:** largura = 0.947·D + 0.034, R² = 0.989. A inclinação fica abaixo de 1.0 porque, em z = 0.07, a curvatura frontal das massas já deixa uma folga de ~0.034. Reprova pela letra.
- **C9:** os impulsos de 0.6 un/s levam o jiggle ao limite de 0.25·R0 (10 acionamentos) em **todos** os métodos. É uma questão de parâmetro do cenário ou do jiggle, não do campo de contato.

Gráficos: `results/mirror/fig_canal_vs_D.png`, `fig_cratera.png` e `fig_volume.png`.

### 5.2 Silhueta — desvio máx/R por faixa de ângulo (T8)

| Método | 0–60° | 60–90° | 90–120° | 120–150° | 1º ângulo fora de S1 | Triângulos invertidos máx |
|---|---|---|---|---|---|---|
| LBS | 0.256 | 0.385 | 0.643 | 0.947 | 22° | 232 |
| DQS | 0.156 | 0.261 | 0.292 | 0.451 | 22° | 315 |
| PSD (3 chaves) | 0.073 | 0.193 | 0.551 | 0.457 | 8° | 244 |
| **IMP** | **0.020** | **0.020** | **0.043** | 0.281 | **119°** | 324 |
| IMP_V | 0.020 | 0.037 | 0.065 | 0.348 | 98° | 328 |

**Topologia (IMP, desvio máx/R entre 0° e 120°):**

| Topologia | Desvio máx/R (0–120°) | Leitura |
|---|---|---|
| T2 | 0.228 | densidade baixa: tesselação domina |
| T4 | 0.071 | |
| T8 | 0.043 | |
| T4J | 0.040 | mesma qualidade do T8 com menos vértices (anéis só na junta) |
| T4H | 0.072 | laços inclinados 30°: ≈ T4 (sem ganho mensurável); com IMP_V, ligeiramente pior que T4 (0.103 vs 0.101 em 90–120°) |

**Sombreamento:** o shader usa a normal analítica ∇F. Ela não foi medida em pixel, porque não há GPU neste ambiente.

Gráficos: `results/mirror/fig_silhueta_T4.png` e `fig_silhueta_T8.png`. Silhuetas sobrepostas em `results/mirror/sil_*.png` (vermelho = referência não coberta, isto é, sulco ou achatamento; verde = malha além da referência).

### 5.3 Pisos de medição (honestidade sobre os critérios)

- **S2 (sulco ≤ 0.02·R) e S3 (curvatura) reprovam já em θ = 0** em todos os métodos, inclusive com a malha em repouso. A causa é a soma de três efeitos:
  - a corda do polígono nas tampas (~0.009·R);
  - 1 px de raster (0.0067·R);
  - os cantos do polígono, que viram picos de curvatura mesmo com suavização σ = 3 px.
- Ou seja, **esses dois critérios não são mensuráveis com esta resolução e esta suavização**. Reprovam pela letra, mas não separam métodos.
- Proposta para a v2: suavização ligada ao comprimento de aresta, e limiar de sulco medido acima do piso em θ = 0.
- **Volume S4** nos métodos implícitos acima de ~120° não é confiável: a malha auto-intersecciona na dobra interna (S6 já reprova). Pelo mesmo motivo, a LUT ε(θ) satura em −0.1·R a partir de 135°.

### 5.4 Custo

C escalar, −O2, Xeon 2.1 GHz, mediana de 3 execuções (`results/mirror/bench_x86.jsonl`):

| Laço por quadro | Medido aqui | 642 vértices | Estimativa mobile (×6) | Onde roda |
|---|---|---|---|---|
| Campo de contato completo (afim + canal + bojo + normal) | 24.7 ns/vért. | 16 µs | ~0.10 ms | **vertex shader** (GPU) |
| Estimativa de volume do bojo (407 vértices da costura) | 16.5 ns/vért. | 6.7 µs | ~0.04 ms | **CPU** (é a única soma global) |
| Jiggle + mola do canal | escalar O(1) | — | desprezível | CPU |
| IMP (DQS + 3 iterações de Newton) | 122 ns/vért. | 78 µs | ~0.47 ms se em CPU | **vertex shader** |
| LBS 2 ossos | 2.7 ns/vért. | 1.7 µs | ~0.01 ms | skinning do motor |

- **K1** (CPU ≤ 0.5 ms por região) passa em estimativa **para código nativo**.
- O laço da costura em **GDScript** é ~50–100× mais lento que C: algo como 0.4–0.8 ms no desktop. Ele **não foi medido**, e é provável que reprove K1 no celular.
- O `tests/run_all.gd` mede isso (`amp_loop_us_per_region`, `step_ms`). Se reprovar, mova esse laço para GDExtension ou C#.
- **K2** (vertex shader): por contagem de ALU, o campo de contato custa ~4 avaliações do perfil por vértice (normal por diferenças finitas). Não foi medido. Medição real: demo em GPU + profiler no aparelho.

---

## 6. Recomendação e tetos honestos

### Contato — usar o canal lateral M no vertex shader, com 3 correções antes da próxima rodada

1. **Bojo não pode agir em faces voltadas para o avanço** (máscara por N·p̂). A variante pós-hoc mostrou que isso zera o C2.
2. **Alcance da proa limitado pela distância até a superfície, não só por w.** Senão o objeto parado perto nunca "sai" (C6 em D ≥ 0.09).
3. **Estimativa de volume de 2ª ordem ou com 1 iteração de correção para D/R0 ≥ 0.5.** O C7 reprova em D = 0.12 (3.8%).

Também revisar no próximo ciclo de critérios (v2): C3 (não exigir afastamento quando a folga já existe), C5 (medir a largura *a mais* em relação à folga de repouso) e os parâmetros de impulso/limite do jiggle (C9).

### Silhueta — o IMP preserva a silhueta externa redonda até ~100–120°, mas nenhum método passa

- **Malha:** T4J (anéis concentrados na junta) entrega a qualidade do T8 com menos vértices. Laços inclinados não ajudaram.
- **Teto 1:** a dobra interna inverte triângulos a partir de 63–75° em **todos** os métodos testados. Para corrigir, é preciso o tratamento de contato do skinning implícito completo: parada por ângulo do gradiente + relaxação tangencial (Vaillant 2013/2014), ou Delta Mush direto. Nenhum dos dois foi implementado.
- **Teto 2:** PSD com 3 chaves lineares reprova já a partir de 8° (a interpolação extrapola o corretivo). Precisa de mais chaves ou de interpolação RBF.
- **Teto 3:** a referência "redonda" é definida por nós (smin das distâncias aos ossos). Ela não é uma verdade anatômica.

### Gerais

- **Shaders:** a paridade shader × CPU é por revisão de código, não por medição (sem GPU neste ambiente).
- **GDScript:** escrito sem parser disponível neste ambiente. Pode haver erro de sintaxe que só o Godot vai acusar.
- **Escopo do campo M:** feito para **costura entre bandas**. Um objeto pressionando o meio de uma massa única abriria uma fenda artificial. Para esse caso, use um afundamento largo + bojo (não testado).

---

## 7. Como rodar

**Godot (não executado aqui):**

```bash
unzip soft_contact_sandbox_patch.zip -d ~/sandbox && cd ~/sandbox/soft_contact_sandbox
godot --headless --path . --import                 # 1x: importa o projeto (se seu build não tiver --import, abra o projeto uma vez no editor)
godot --headless --path . -s res://tests/run_all.gd # 60 s contínuos por configuração; saída em results/godot/ (dezenas de minutos)
python3 tools/analyze_godot.py                      # veredito pela letra + paridade vs espelho -> results/godot/VERDICT.md
```

- **Subconjuntos:**
  - `-- --contact --methods=M,M_nb --diameters=0.06`
  - `-- --joint --methods=IMP --topos=T4J`
- **Tamanho dos dumps:** com `--dump-every=6`, ~18 MB por corrida de contato. Use `--dump-every=30` para economizar disco, mas aí C4/C8 passam a ser amostrados a 2 Hz em vez dos 10 Hz declarados.
- **Demo interativo:** `godot --path .`

**Espelho (já executado; reproduz `results/mirror/`):**

```bash
cd tools/mirror && gcc -O3 -shared -fPIC -o libwind.so wind.c -lm
python3 contact_sim.py --level 3 && python3 contact_sim.py --level 4 --methods M --wind-every 30
python3 contact_sim.py --level 3 --methods M_ph --set Le_rel=1.0 --tag _posthoc
python3 joint_sim.py && gcc -O2 -o bench bench.c -lm && ./bench >> ../../results/mirror/bench_x86.jsonl && python3 report.py
```

O analisador do Godot foi testado aqui com saídas sintéticas no mesmo formato, geradas pelo espelho. A paridade de formato e de métricas deu diferenças ≤ 5e-9, e ±6 triângulos invertidos por causa do arredondamento em float32 na dobra degenerada.
