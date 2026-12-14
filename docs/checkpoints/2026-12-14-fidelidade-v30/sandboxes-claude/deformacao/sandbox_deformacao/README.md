# sandbox_deformacao — topologia de deformação, helpers e corretivos PSD, com medição

Sandbox genérico em **Godot 4.7.2**, só com geometria procedural (tubos de seção elíptica com
massas). Nenhum asset externo e nenhuma referência a projeto específico. O valor está no **método
medido**, não na arte.

> **STATUS: NÃO EXECUTADO.** O ambiente de autoria não tem Godot. Nenhum número de resultado
> aparece neste README. Os critérios e limiares abaixo foram escritos **antes** de qualquer
> execução (`criterios.json`). A rodada gera `results/RESULTADOS.md` com as tabelas preenchidas e
> o veredito pela letra da regra.
>
> Só a **matemática** do núcleo foi conferida fora do Godot (`check/mathcheck.py`, numpy — `python3 check/mathcheck.py`):
> referência contínua nas bordas da zona de dobra, volume da zona preservado antes do contato,
> inversão do skinning exata na amostra e leitura do azimute do swing. Isso valida as fórmulas,
> não o GDScript, e não é resultado.

---

## 1. Como rodar (comando exato)

```bash
unzip sandbox_deformacao_patch.zip -d ~/sandbox
cd ~/sandbox/sandbox_deformacao
godot --headless --path . --import                       # 1ª vez (inofensivo)
godot --headless --path . -s res://harness/run_all.gd    # RODADA OFICIAL
```

Opções (depois de `--`):

* `--out=/caminho` muda a saída (padrão `res://results` → `./results/`).
* `--rapido` roda a 5 Hz com N=160. **Não é oficial** e serve só para ver se o script roda.
* `--so=joelho` roda um corpo de prova só (`joelho`, `cotovelo`, `ombro_quadril`,
  `antebraco_torcao`, `tronco_massas`).

O renderizador é de CPU, ortográfico e determinístico. Por isso **funciona em `--headless`**, que
no Godot usa um renderer fictício sem GPU. Duração: não medida, porque o Godot não estava
disponível. O harness imprime o progresso a cada segundo simulado.

### Saídas em `results/`

| arquivo | conteúdo |
|---|---|
| `RESULTADOS.md` | todas as tabelas e vereditos |
| `veredito.json` | veredito por corpo de prova, validade do detector, bind escolhido, glTF |
| `criterios_usados.json` | cópia exata dos critérios usados na rodada |
| `frames.csv` | todas as métricas geométricas por quadro (60 s contínuos) |
| `raster.csv` | comparação de render por checkpoint × vista × variante |
| `tetos.csv` | teto (°) por variante e por ciclo + piores valores |
| `detector.csv` | autoteste do detector (vincos injetados) |
| `bind.csv`, `bind_curva_ombro.csv` | análise de pose de bind |
| `detalhe.csv`, `detalhe_lod.csv` | detalhe pequeno: tesselação, quantização, LOD, pixel |
| `legibilidade.csv` | mão sobre a barriga e braço atrás do tronco |
| `gltf_roundtrip.json`, `roundtrip_joelho.glb` | export/import glTF com pesos e corretivos |
| `img/*.png` | render sombreado, referência e mapa de erro de normal nos picos (t = 10/30/50 s) |

---

## 2. Critérios (pré-declarados — `criterios.json` v1.0)

**Regra:** um quadro passa só se **todos** os critérios aplicáveis passam. O **teto** de uma
variante é a maior amplitude A em que todo quadro com amplitude ≤ A passa, em todos os ciclos.
Um corpo de prova **passa** se a variante principal tem teto ≥ amplitude-alvo na geometria **e**
no render. Para mudar um limiar é preciso criar uma nova versão do arquivo e fazer uma nova rodada
completa.

| grupo | critério | limiar |
|---|---|---|
| geometria | volume da região (vs referência) | 0,95 – 1,05 |
| | excesso de diedro (pose − referência, mesma aresta) | ≤ 15° |
| | erro de forma, **janela local** (média no 1-anel, componente normal) | ≤ 2,0 mm |
| | erro de torção da seção (meio e fim do segmento) | ≤ 3° |
| | sulco entre massas (profundidade pose/ref) | ≥ 0,85 |
| | altura de massa (pose/ref, pior massa) | ≥ 0,90 |
| | isolamento: deslocamento da região distante por corretivos | ≤ 0,05 mm |
| render (N=320, janela 5×5 px) | IoU de silhueta (cada vista) | ≥ 0,98 |
| | **máximo da média em janela** do erro de profundidade | ≤ 3,0 mm |
| | **máximo da média em janela** do erro de normal | ≤ 12° |
| detector | precisa reprovar um vinco de 2 mm (σ 3 mm) e **não** reprovar referência quantizada em 16 bits | se falhar, o render fica INVÁLIDO |
| detalhe | contraste de sombreamento ≥ 0,08 em ≥ 9 px **e** retenção de altura ≥ 0,7 | — |
| legibilidade | parte visível ≥ 50 % **e** ≥ 60 % da borda com contraste ≥ 0,08 ou degrau ≥ 5 mm | — |
| glTF | posição ≤ 0,1 mm · delta de corretivo ≤ 0,1 mm · soma de pesos ±0,001 | — |

**Amostragem:** 60 s contínuos desde t = 0, sem reinício, a 20 Hz. São 3 ciclos de 20 s: a
amplitude sobe de 0 a 1 em 10 s e desce em 10 s. As variantes de varredura, bind e isolamento são
avaliadas a cada 4 quadros (5 Hz) **na mesma rodada**. Nos checkpoints (0, 5, 10, 25, 30, 45, 50 s)
todas as variantes são avaliadas e renderizadas. A deformação não tem estado, então o passo menor
afeta só a resolução do teto: ±0,8° a 20 Hz e ±3,2° a 5 Hz.

---

## 3. Fontes pesquisadas e o que cada uma decidiu no desenho

**PSD e corretivos**
- Lewis, Cordner & Fong, *Pose Space Deformation*, SIGGRAPH 2000 — https://doi.org/10.1145/344779.344862 · notas de implementação de J.P. Lewis — https://www.scribblethink.org/Work/PSD/PSD_WEBNOTES/PSDwebnotes.pdf → o corretivo é um deslocamento em função da pose, interpolado no espaço de pose.
- Lee & Hanner, *Practical Experiences with Pose Space Deformation* (Disney, *Bolt*), SIGGRAPH Asia 2009 — https://disneyanimation.com/publications/practical-experiences-with-pose-space-deformation
- Wikipedia, *Pose space deformation* (é o "Pose Deformer" do Maya e as "Corrective Shape Keys" do Blender) — https://en.wikipedia.org/wiki/Pose_space_deformation
- Patente US 10950024 (o corretivo é relativo à deformação **já aplicada**, não ao neutro, e existe o problema de "combo"/dupla transformação) — https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10950024 → **ordem de autoria: helpers primeiro, corretivo sobre o resíduo.**
- Patente US 9665955 (o RBF cresce mal com a dimensão, por isso na prática o espaço de pose é dividido por domínios de 1–2 juntas) — https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/9665955 → **um solver por junta, nunca global.**
- Unreal *Pose Driver* (RBF sobre a orientação do osso; distância por ângulo de swing/twist; avaliar a partir da pose de referência) — https://docs.unrealengine.com/4.27/AnimatingObjects/SkeletalMeshAnimation/AnimPose/PoseDriverNode/ · https://dev.epicgames.com/documentation/en-us/unreal-engine/pose-driver-in-unreal-engine · API — https://dev.epicgames.com/documentation/en-us/unreal-engine/python-api/class/AnimNode_PoseDriver
- MetaHuman, *Authoring RBF in Maya* (o RBF dirige **juntas**, como os helpers deste sandbox) — https://dev.epicgames.com/documentation/en-us/metahuman/authoring-rbf-in-maya · *Pose Driver Connect* — https://www.unrealengine.com/en-US/blog/create-more-realistic-animation-in-less-time-with-pose-driver-connect
- Blender, *Corrective Shape Keys* (esculpe na pose e converte para o espaço de repouso) — https://docs.blender.org/manual/en/4.1/addons/animation/corrective_shape_keys.html

**Ordem blend shape → skinning (glTF / motores)**
- Unity Discussions (o corretivo é autorado na pose, o skinning é **subtraído** e o resultado é aplicado antes do skinning) — https://discussions.unity.com/t/blendshapes-morph-targets-on-whole-body-working-with-skeletal-animation/1603597/7
- Vulkan Tutorial, glTF morph targets (o morph é aplicado na pose de bind, antes do skinning) — https://docs.vulkan.org/tutorial/latest/Advanced_glTF/Morph_Targets_Facial_Animation/04_conclusion.html
- Fórum Unreal (o morph é diferença em espaço de objeto aplicada antes do skinning) — https://forums.unrealengine.com/t/morph-deformer-graph/2663211.md
→ **Todo corretivo autorado no espaço de pose precisa passar pela inversa da parte linear do skinning (d = A⁻¹·r) antes de virar blend shape.** A armadilha é medida na variante `*_espacoErrado`.

**Skinning, helpers e torção**
- Kavan et al., *Elasticity-Inspired Deformers* (separar dobra de torção evita o candy-wrapper do LBS e o bulge do DQS) — https://www-old.cs.utah.edu/~ladislav/kavan12elasticity/kavan12elasticity.pdf
- Disney Research, *Skinning with Optimized Centers of Rotation* (colapso do cotovelo e candy-wrapper no LBS, bulge no DQS) — https://la.disneyresearch.com/wp-content/uploads/Real-time-Skeletal-Skinning-with-Optimized-Centers-of-Rotation-Paper.pdf
- Autodesk Maya, *Smooth skinning methods* — https://download.autodesk.com/us/maya/2011help/files/WS1a9193826455f5ff-72a156fc122ce7955e0-7e69.htm
- *Spring Rigs for Skinning* (juntas de suporte reduzem a perda de volume) — https://www.cs.ucdavis.edu/~neff/papers/mig19-springs.pdf
- Arise, *Helper joints* (helper que gira parcialmente, 50 % por padrão) — https://newaccount1619350932681.freshdesk.com/support/solutions/articles/69000835122-helperjoints → **helper de meia-rotação.**
- Polycount: dois loops completos, um por osso; twist bones para tirar eixos; mais loops ao longo da torção — https://polycount.com/discussion/comment/1354546

**Pose de bind**
- Reallusion CC3+ (bind em A-pose) — https://manual.reallusion.com/Character-Creator-4/Content/ENU/4.0/05_Character/Skin-Rigging-Improvements.htm
- Wikipedia, *T-pose* — https://en.wikipedia.org/wiki/T-pose · Fórum Unreal (A-pose fica pronto mais rápido) — https://forums.unrealengine.com/t/inside-unreal-animating-with-the-control-rig-sample-project/147978/35 · (A-pose bom na faixa padrão; T-pose pede corretivo para quase tudo) — https://forums.unrealengine.com/t/character-customizer-version-4/107564/138
- Blender Studio (modela em A, rig em T) — https://studio.blender.org/training/realistic-human-research/chapter/clothing-shapes-rotation
- Rigify, *Bone Positioning* (leve dobra no membro; coluna centrada e um pouco para trás) — https://docs.blender.org/manual/en/2.82/addons/rigging/rigify/bone_positioning.html

**Topologia**
- Packt, *3D Character Rigging in Blender* (a topologia governa a deformação; cotovelo e joelho são os pontos críticos) — https://www.packtpub.com/en-au/product/d-character-rigging-in-blender-11-9781803238807/chapter/chapter-8-beyond-the-basics/topology-in-deformation
- Polycount, topologia do ombro (loop extra entre axila/ombro e bíceps; loop da base do peitoral até o deltoide) — https://polycount.com/discussion/comment/1210451 · https://polycount.com/discussion/comment/685810
- Renderosity (polo na borda de um loop de massa vira calombo ou buraco) — https://api.renderosity.com/forums/comments/3276200/permalink
- GameDev.net (vértices insuficientes na área de deformação) — https://gamedev.net/forums/topic/306283-to-avoid-shoulderarmpitleg-cracks/2954315/

**Validação de imagem**
- Métricas aplicadas por regiões, não globalmente (distorção varia no espaço) — https://arxiv.org/pdf/2206.03033
- Nilsson & Akenine-Möller, *Understanding SSIM* (a média agregada esconde casos) — https://arxiv.org/pdf/2006.13846v1
- MIT, capítulo de métricas de imagem — https://people.csail.mit.edu/fredo/comp-photo-book/03-basic-image-processing-and-isp-10-image-metrics.html
→ **média e p95 não são critério; o critério é o máximo da média em janela pequena** (e o harness prova isso com um autoteste).

**Godot e glTF**
- Godot, *Mesh LOD* (gerado **automaticamente no import** de glTF; pode dar problema em malhas com skin; limiar padrão de 1 px) — https://docs.godotengine.org/en/4.7/tutorials/3d/mesh_lod.html · https://docs.godotengine.org/en/4.2/tutorials/3d/mesh_lod.html
- Godot, `ImporterMesh.generate_lods` — https://docs.godotengine.org/en/latest/classes/class_importermesh.html
- Fórum Godot (blend shapes custam para **todos** os vértices da malha) — https://forum.godotengine.org/t/extreme-vram-use-for-meshes-with-blendshapes/128808 → máscara e poucos corretivos bem escolhidos.
- Fórum Godot (exportar só ossos de deformação quando há shape keys) — https://caioraphael1.github.io/studies/Godot%20Engine/Godot/Godot-importing.html

---

## 4. O modelo do sandbox

### 4.1 Corpos de prova (procedurais)

Cada corpo de prova é um tubo com eixo em +X, junta em s = 0 (segmento A em s < 0, segmento B em
s > 0) e seção elíptica `y = a·cosφ, z = b·sinφ`. φ = 0 aponta para o lado interno da dobra.
As massas são gaussianas somadas ao longo da normal da seção.

| corpo | representa | dimensões (m) | movimento (3 ciclos) | amostras do corretivo | alvo |
|---|---|---|---|---|---|
| `joelho` | joelho, perna em ajoelhar | a=b=0,055 · d=0,11 | dobra plana | 75°, 150° | 160° |
| `cotovelo` | cotovelo | a=b=0,036 · d=0,072 | dobra plana | 70°, 140° | 150° |
| `ombro_quadril` | ombro/axila e quadril/virilha | a=0,048 b=0,042 · d=0,085 | swing α=0° · **α=45° não amostrado** · α=90° + torção 60° | 60°,120° × α{0°,90°} | 120° |
| `antebraco_torcao` | antebraço/canela (torção) | a=0,034 b=0,024 | torção + · torção − · torção + dobra 60° | ±80°, ±160° | 160° |
| `tronco_massas` | peito, barriga, nádegas, cintura | a=0,115 b=0,15 · d=0,10 · 5 massas | flexão (agachar/de quatro) · **flexão α=35° não amostrada** · flexão + torção 40° | 50°, 100° | 100° |

### 4.2 Referência ("escultura ideal") — analítica, declarada antes de rodar

```
  A (fixo)            zona de dobra s∈[-d,d]                 B (rígido no osso B)
 ─────────────────(arco tangente às duas retas, raio ρ = d·cot(θ/2))─────────────
                    seção ⟂ linha central, escala σ(f)=1+κ·sin²(πf)
                    κ tal que ∫σ² = 2d/comprimento_do_arco   → volume da zona = repouso
  contato: material de A que cruza o plano de simetria A|B é projetado nele
           (achatamento coxa/panturrilha; barriga dobrada).  θ_contato = 2·atan(d/a)
  torção: linear de s=0 até s_hand, rígida além (mão/pé)
```
Todas as métricas comparam com a referência **da mesma topologia**, ou seja, mede-se o erro de
deformação. O render compara com uma referência **densa** (aresta 4 mm, 72–96 lados), que mede
também a falta de resolução da topologia.

### 4.3 Técnicas medidas (variantes)

| variante | topologia | pesos | helper | torção | PSD |
|---|---|---|---|---|---|
| `esparsa_LBS` | 3 loops na zona, 12 lados | rampa A→B | — | — | — |
| `deform_LBS` | loops a d/4 na zona (9), 24 lados | rampa | — | — | — |
| `deform_helper` | idem | rampa + helper | meia-rotação + translação dirigida | cadeia de 3 (ombro/tronco) | — |
| `deform_psd_semHelper` | idem | rampa | — | — | sim |
| **`deform_helper_psd`** (principal) | idem | rampa + helper | sim | cadeia de 3 (ombro/tronco) | in-between (dobradiça) / cone swing-twist (esférica) |
| `deform_helper_psdRBF` | idem | idem | sim | idem | RBF gaussiano |
| `*_espacoErrado` | idem | idem | sim | idem | delta gravado em espaço de pose (armadilha) |
| `deform_LBS_pesoLargo`, `*_pesoLargo` | idem | rampa 2,2× mais larga (vaza para as massas) | — / sim | | — / sim |
| `massas_helper_psd` | loops concentrados em volta das massas (adaptativo) | rampa + helper | sim | 3 | cone |
| `deform_torcaoN` (antebraço) | | B→E distribuído em N ossos de torção | | N = 1, 3, 5 | — |
| `iso_semMascara` / `iso_comMascara` | | | sim | | autorado de escultura **com ruído** + deslocamento acidental na região distante |
| `pivo_{fora,dentro,axial}_*` | | pivô deslocado 0,25·a | | | com/sem |
| `eixo_{5,10}graus_*` | | eixo da dobradiça girado (roll errado) | | | com/sem |
| `n{2..13}_a{12,24}_{LBS,full}` | varredura: loops na zona × lados | | | | com/sem |

**Autoria (em todas as variantes com PSD), na ordem:** (1) avalia a referência na pose de
amostra; (2) ajusta a translação do helper por mínimos quadrados; (3) calcula o resíduo
pós-skinning; (4) converte para delta de repouso com d = A⁻¹·r, onde A = Σ wᵢRᵢ (exato para LBS);
(5) aplica a máscara; (6) o driver lê **as matrizes dos ossos** (decomposição swing-twist), nunca
os parâmetros da pose.

---

## 5. Desenho por região (diagramas em texto)

Legenda: ✅ = **medido** no sandbox · 📐 = **proposto** a partir das fontes, sem medição aqui
(o tubo não representa a anatomia real).

### Joelho / cotovelo (✅ densidade e distribuição; 📐 losango posterior)
```
  A                 zona de dobra (2d ≈ 4a)                B
 |    |    |    | | | | | | | | | |    |    |    |
 ~0,8a           loops a ≤ d/4 (N mínimo = varredura)      ~0,8a
                 ↑ dois loops completos nas bordas (um por osso)
 posterior (lado interno):   ◇ losango/cunha para a pele comprimir sem cruzar loops
 anterior (patela):          anel em volta da patela, polos FORA da zona de dobra
```
* Pivô no centro geométrico do anel de loops (✅ `pivo_*`) e eixo alinhado com o eixo real da
  dobradiça (✅ `eixo_*`). Um roll errado do osso faz canela/antebraço **saírem do plano** em
  dobra alta. É o sintoma "canela torce para fora ao ajoelhar".
* Acima de θ_contato = 2·atan(d/a), cerca de 127° no joelho, a pele precisa **achatar** no
  contato. Nenhum skinning faz isso; só o corretivo, com máscara que cubra |s| < d + a·tan(θ/2).

### Ombro / axila — quadril / virilha (✅ swing direcional, RBF × cone, torção; 📐 fluxo)
```
            clavícula
     ______/‾‾‾‾‾‾‾\______        loop do peitoral sobe e termina no deltoide
    /   deltoide  ( (  ●  ) )     2 loops em volta da raiz do braço
   |  axila ── loop extra entre axila e bíceps (vértice para pesar braço/tronco)
    \___ polo de 5 arestas no canto peitoral/axila (canto, não na reta)
 quadril: anel da raiz da coxa alinhado à prega inguinal (diagonal), polo na frente do osso do quadril
```
* Bind em **A-pose ~45°**. A escolha é medida pela regra (§9), com a ressalva de simetria do tubo.
* Torção do braço/coxa em cadeia de ≥ 3 ossos (✅ `ombro_quadril` ciclo 3).

### Peito — duas massas separadas (✅ sulco, altura das massas, vazamento de pesos, loops adaptativos; 📐 fluxo)
```
        ___________ esterno: loop VERTICAL contínuo na linha média ___________
       /    ( ( ( ● ) ) )      |      ( ( ( ● ) ) )    \    ● ápice
      |      2–3 anéis          |       2–3 anéis       |   ( ) anéis concêntricos
       \_____________ loop inframamário contínuo até as costas _____________/
   polos (5 arestas) nas junções axila/esterno — FORA da zona de mistura da coluna
   pesos: cada massa rígida no osso do tórax (ou osso próprio); a rampa coluna-tórax
          termina ABAIXO do loop inframamário (✅ pesoLargo mostra o vazamento)
```
* Sintoma "prateleira fundida com sulco": no sandbox ele vem de (a) rampa de pesos atravessando
  a massa (`*_pesoLargo`) e (b) falta de loops entre as massas (`esparsa`, `deform`
  uniforme × `massas`). As métricas são `sulco_razao` e `massa_razao_min`.

### Barriga e nádegas (✅ volume, diedro, contato frontal; 📐 fluxo)
```
 barriga:  loops HORIZONTAIS paralelos à prega da cintura, ≤ d/5 na zona de flexão
           umbigo = polo, fora da prega
 nádega:   anel em volta da massa + loop da prega glútea alinhado ao eixo de flexão do quadril
           a rampa de pesos do quadril NÃO cruza o centro da massa
```
* "Dobra horizontal marcada" = `diedro_excesso` > 15° na zona de flexão.

### Mãos sobre a barriga e braços atrás do tronco (✅ legibilidade)
Isso não se resolve com topologia. É pose, câmera e separação no render. A suíte mede a
fração visível e a borda legível (contraste ou degrau de profundidade) para mão afundada, mão
encostada e mão afastada.

---

## 6. Corretivos PSD — fluxo completo

1. **Poses extremas primeiro.** Liste as poses-alvo e, para cada junta, as amostras (ex.: 50 % e
   100 % da amplitude). As poses intermediárias não são esculpidas; são medidas (in-betweens).
2. **Bind e pesos estáveis antes de tudo.** O corretivo autorado sobre pesos que ainda mudam
   vira lixo.
3. **Helpers e cadeias de torção antes do corretivo** (o corretivo corrige o resíduo; patente
   US 10950024).
4. **Esculpir na pose** e salvar o **delta pós-skinning convertido para o repouso** (d = A⁻¹·r).
   Gravar o delta da pose direto é a armadilha medida em `*_espacoErrado`.
   Perto de A singular (torção ≈ 180°) o delta explode. O harness conta os vértices singulares
   e o delta máximo (`autoria_*` em `tetos.csv`). Isso pede ossos de torção, não corretivo.
5. **Driver:**
   - 1 grau de liberdade (joelho, cotovelo, torção): **in-between swing-twist** sobre o ângulo
     de swing ou de twist.
   - 2–3 graus de liberdade (ombro, quadril, coluna): **RBF por junta** (domínio local) ou cone
     swing-twist. Os dois são medidos no α=45° **não amostrado**.
   - Driver lido das **matrizes dos ossos** em relação à pose de referência (`eval_from_ref_pose`
     do Unreal).
6. **Máscara por corretivo:** zona da junta + faixa de contato, e zero absoluto em regiões
   protegidas (rosto, mãos). O teste isolado (`iso_*`) autora a partir de uma escultura com ruído
   e com deslocamento acidental na região distante. Com máscara, a região distante precisa ficar
   em ≤ 0,05 mm.
7. **Ordem de aplicação em runtime (Godot/glTF):** soma dos blend shapes no repouso → skinning.
   Pesos dos corretivos calculados a partir do esqueleto na pose.
8. **Teste isolado de cada corretivo:** o harness avalia cada variante contra a referência em
   60 s contínuos, inclusive fora das amostras e acima da última.

---

## 7. Helpers e torção — posicionamento e pesos

| junta | helper | posição | peso | o que resolve (medido) |
|---|---|---|---|---|
| joelho, cotovelo | meia-rotação (50 % do swing) + translação dirigida por in-between | pivô da junta | sin²(πf)·0,85 na zona, o resto proporcional a A/B | perda de volume de LBS (fator cos(θ/2) no meio da zona) |
| ombro, quadril | meia-rotação **só de swing** (sem torção) + translação dirigida (cone/RBF) | pivô | idem | volume da axila/virilha |
| braço, coxa, antebraço | cadeia de torção N = 3 | distribuída de 0 a s_hand | linear entre nós vizinhos | candy-wrapper, erro de torção |
| coluna | cadeia de 3 | idem | idem | tronco torcido |

"Resíduo com helper × sem" = colunas `deform_LBS` → `deform_helper` → `deform_helper_psd` em
`RESULTADOS.md` (volume, diedro, janela, teto).

---

## 8. Validação visual automatizada

* Raster ortográfico em CPU com 3 vistas (frente = plano da dobra, lado, topo), N = 320 e
  sombreamento com normais suaves interpoladas, como no motor.
* Por pixel: |Δprofundidade| e ângulo entre normais. Pixel coberto só de um lado conta como
  silhueta (20 mm, 90°).
* **Estatística:** máximo da **média em janela 5×5** (imagem integral). Média e p95 são
  registradas para mostrar que não pegam o defeito, mas **não são critério**.
* **Autoteste (pré-condição):** vincos de 0,5 / 1 / 2 / 4 mm (σ 3 mm) injetados na referência do
  joelho a 90°. O de 2 mm tem que reprovar e a referência quantizada em 16 bits não pode reprovar.
  Se não for assim, os vereditos de render ficam inválidos. O menor vinco detectado é o **teto do
  detector**.

---

## 9. Bind limpo

* **Recomendação a confirmar pela rodada:** bind na **pose média das poses que o personagem
  usa**, não na pose "bonita". Para braço, a literatura converge em A-pose ~45°. O harness escolhe
  entre 0°, 45° e 90° pela regra declarada: o menor **pior** erro de janela sobre as elevações de
  braço das poses extremas (`criterios.json → bind`).
* **Como o bind errado aparece depois:**
  - pivô fora do centro do anel → um lado da junta incha e o outro afunda (`pivo_*`);
  - eixo da dobradiça girado → o segmento distal sai do plano em dobra alta (`eixo_*`);
  - bind longe da pose de uso → toda pose usada fica em rotação grande, onde o LBS piora
    (`bind.csv`);
  - massas modeladas já "caídas" no bind → ficam erradas em qualquer orientação nova (📐, sem
    medição: o tubo não tem gravidade).

---

## 10. Detalhe pequeno que "some" no render

A perda é medida etapa por etapa (`detalhe.csv`), com projeção de 3 mm e σ de 1,5 / 3 / 6 mm:
1. **Tesselação:** com aresta ≥ σ o pico cai entre vértices (centro posto no pior caso).
2. **Quantização** de posição: 16 bits sobre 1,8 m (passo de ~0,03 mm) contra 8 bits (passo de ~7 mm).
3. **LOD automático do Godot** no import (`ImporterMesh.generate_lods`, o mesmo do importador):
   retenção por nível.
4. **Pixel:** contraste de sombreamento a 0,5 / 1 / 2 / 4 mm por pixel.

Regra prática a confirmar: um detalhe só lê se **aresta ≤ σ e pixel ≤ σ**. Se não, ele vai para o
**normal map** ou é exagerado na escultura. E o LOD automático deve ser desligado ou ajustado para
a malha do personagem (a própria documentação avisa sobre malhas com skin).

---

## 11. Ordem recomendada de construção

```
1 poses-alvo e amplitudes  →  2 esqueleto: pivôs e eixos no centro dos loops  →  3 bind (pose média de uso)
→ 4 topologia: loops por região (densidade da varredura) e polos fora das zonas de dobra
→ 5 pesos: rampas estreitas que não atravessam massas  →  6 helpers e cadeias de torção
→ 7 corretivos nas poses extremas (delta de repouso, máscara)  →  8 drivers (in-between/RBF)
→ 9 harness de 60 s com limiares fixos  →  10 export glTF + round-trip  →  11 só então detalhe e roupa
```
Mudar um passo anterior **invalida** os corretivos (passo 7).

---

## 12. Armadilhas e erros

1. Gravar o delta em espaço de pose (corretivo "funciona" na pose esculpida e quebra quando outro
   osso entra).
2. Corretivo sem máscara (ruído de escultura vaza para rosto e mãos). Godot paga o blend shape
   em todos os vértices de qualquer jeito.
3. Rampa de pesos larga atravessando massa → prateleira, sulco cheio.
4. Pivô fora do centro do anel, ou roll do osso errado.
5. Corretivo usado para consertar candy-wrapper perto de 180° (A quase singular) em vez de
   ossos de torção.
6. Driver RBF gaussiano **some** longe das amostras (extrapolação: o peso cai para 0). Se a pose
   passa da última amostra, use in-between que segura em 1, ou amostre a pose máxima.
7. Julgar pela média ou p95 da imagem.
8. Detalhe de poucos mm na geometria com aresta maior que o detalhe, ou com LOD automático
   ligado.
9. Exportar ossos que não deformam junto com shape keys (sombreamento incorreto no Godot).
10. Confiar no skinning para contato (coxa/panturrilha, barriga dobrada): acima de θ_contato só o
    corretivo, com máscara cobrindo a faixa de contato.

---

## 13. Hipóteses pré-registradas (direção esperada, sem números)

H1 LBS puro perde volume na zona já em dobras moderadas. · H2 O helper recupera a maior parte do
volume, mas sobra erro de janela em dobra alta. · H3 O PSD zera o erro nas amostras; o pior erro
fica nos in-betweens e acima da última amostra. · H4 RBF × cone no α=45°: **sem previsão**. ·
H5 `espacoErrado` falha logo que a rotação deixa de ser pequena. · H6 Mais ossos de torção reduzem
o candy-wrapper de forma monotônica. · H7 `pesoLargo` derruba sulco e altura das massas.
· H8 `esparsa` reprova o render já no bind. · H9 O joelho principal tem teto perto ou abaixo do
alvo por causa do contato. · H10 Média e p95 não pegam o vinco de 2 mm; a janela pega. · H11 O
detalhe de 3 mm com σ ≤ 1,5 mm não lê a 2 mm/px nem com 8 bits.

**Se uma técnica não resolver acima de certo ângulo, o teto medido entra no relatório como está.**

---

## 14. Limitações (honestas)

* O tubo não tem anatomia: nenhuma diferença entre axila e topo do ombro, sem gravidade e sem
  colisão real. Fluxo de polos e loops por região é 📐, não medido.
* A topologia é sempre grade (anéis × lados). Anéis concêntricos reais em volta de uma massa
  são aproximados por concentração adaptativa de linhas da grade.
* A referência é uma escolha declarada (arco + volume preservado + contato plano), não
  "verdade anatômica". As técnicas são comparadas contra a **mesma** referência.
* Skinning LBS em CPU, com a mesma matemática do Godot. DQS não é medido (o Godot não usa).
* O round-trip glTF testa o exportador/importador do Godot em runtime (`GLTFDocument`). O
  import do editor aplica opções extras (compressão, LOD); veja `detalhe_lod.csv`.

## 15. Estrutura

```
sandbox_deformacao/
  project.godot · criterios.json · README.md
  harness/run_all.gd     linha do tempo 60 s, checkpoints, tetos, veredito, relatório
  lib/mx.gd              matemática (swing-twist, solver)
  lib/spec.gd            malha procedural, loops, adjacência
  lib/ref.gd             referência analítica
  lib/rig.gd             pesos, helpers, cadeias de torção, LBS
  lib/psd.gd             drivers (in-between, cone, RBF), autoria com inversa do skinning, máscara
  lib/metrics.gd         volume, diedro, janela local, torção, sulco, massas
  lib/raster.gd          raster CPU, IoU, máximo em janela
  lib/extras.gd          detector, detalhe pequeno, legibilidade, round-trip glTF
  lib/suite.gd           corpos de prova, variantes, preparo, avaliação por quadro
  check/mathcheck.py     conferência numérica da matemática (não é resultado)
```
