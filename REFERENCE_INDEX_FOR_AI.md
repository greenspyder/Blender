# Índice de referências para a IA — ROSE 1.4.10

Ferramenta de trabalho para quem desenvolve o código. Não é um resumo do spec — é o mapa de **qual vídeo ler quando você pega uma tarefa de código**, com os números que importam, os arquivos onde olhar, e o que **não** inventar.

Fonte única de verdade: `VIDEO_REPRODUCTION_SPEC.md` (§2.1–§2.29, §1, §3–§6). Todo número aqui vem de lá; a seção do spec está citada em cada item. Os vídeos originais estão em `~/workspace/user/media_library/video/` e os quadros em `reference-frames/v01–v29/`. Convenções de status seguem o spec: **[FATO]** (observável, pode virar requisito), **[ESTIMATIVA]** (aproximado, re-medir antes de virar aceite), **[HIPÓTESE]** (proposta, validar por sonda), **[NÃO OBSERVÁVEL]** (não está no vídeo — registrar como lacuna, não como ausência do fenômeno).

## Como usar este índice

1. **Comece pela área de código, não pelo vídeo.** A §1 mapeia área → vídeos. Pegue a sua tarefa, ache a área, leia só os vídeos listados nela (na ordem dada) e os critérios citados.
2. **Use os números como alvo, não como decoração.** Cada área traz os valores medidos (frequência, distância, ângulo, duração) e o critério verificável. Se o seu fix não move o número na direção do critério, ele não está pronto.
3. **Leia a §5 antes de implementar qualquer coisa que o vídeo não mostra.** Os achados negativos (sem pulso da peça, sem contração das bolas, sem reação ao fluido) são requisitos tanto quanto os positivos: não invente o que os vídeos não mostram.
4. **Cheque a §2 (avaliação por vídeo) antes de confiar num vídeo.** Alguns vídeos são redundantes com outros, alguns tiveram a leitura corrigida (§7 do spec), e alguns só servem para trabalho futuro.
5. **Quando um vídeo contradiz outro, o spec já resolveu.** As correções consolidadas estão em §7 do spec (ex.: a pose do V2, o tapa do V8, o fluido do V6-A5). Não re-decida — siga a correção.
6. **Se faltar referência, peça ao Lucas — não invente.** (Decisão do dono, 2026-12-08.) Se uma tarefa precisa de um comportamento que nenhum vídeo mostra (e a §5 não cobre como lacuna), peça um vídeo, uma imagem ou uma descrição antes de implementar. Adicionar uma referência que chega depois é o fluxo normal deste índice.

---

## 1. Mapa código → referências

### 1.1 Mira / alvo da peça (`_anatomical_inward`, `_zone`, `_align_piece_model`, `aim`)

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V9** (§2.9) | **Validação do alinhamento em perfil.** A cabeça move-se ao longo do eixo horizontal da peça, sem desvio vertical sistemático (V9-C1). O perfil é o enquadramento de validação — o POV frontal esconde desvios de eixo. Pescoço em extensão mantida (queixo elevado) durante todo o ciclo (V9-C2). | `video/c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4` · `reference-frames/v09/` |
| **V10** (§2.10) | Cabeça ao longo do eixo horizontal da peça, sem desvio vertical (V10-C1). | `video/e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4` · `reference-frames/v10/` |
| **V3** (§2.3) | Alinhamento boca–peça mantido na aproximação; desvio lateral pequeno (V3-C1). Profundidade varia por ciclo, boca não solta a peça (V3-C2). | `video/c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4` · `reference-frames/v03/` |
| **V7** (§2.7) | Boca alinhada com o eixo da peça na aproximação/afastamento (V7-C2). | `video/23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4` · `reference-frames/v07/` |
| **V4** (§2.4) | Eixo horizontal traseiro; sem penetração visível peça↔quadril; sem perda de alinhamento quando o quadril recua; ciclo parcial sem perda de contato por ~22 s a ~1,5 Hz (V4-C6). | `video/9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4` · `reference-frames/v04/` |
| **V1** (§1.1) | **Regra transversal:** o ponto de contato segue o segmento que toca (peça↔quadril, mão↔peça, mão↔cabeça). A falha a evitar é o ponto fixo no mundo enquanto o corpo oscila. | `video/49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4` · `reference-frames/v01/` |

**O que NÃO está nos vídeos (não inventar):** nenhum vídeo mede a mira em graus contra um eixo anatômico — os critérios são visuais (alinhamento mantido, sem desvio sistemático). O alvo em graus é convenção de implementação, não valor medido.

### 1.2 Abertura da boca (`opening_morph.gd` — morph dirigido pela grossura)

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V25** (§2.25) | **A abertura segue o diâmetro local da peça — a regra central do morph.** Fenda vertical estreita ~30–35 px (quadro 100) → oval vertical ~45–47 px (~1,5×) com a glande ainda sem entrar (quadro 110) → esticada ao redor da glande ~60+ px (~2× a fenda, quadro 120) → ao redor da haste ~40 px (quadro 130). A largura acompanha o diâmetro local do objeto (V25-C2, V25-C3). A abertura se abre ANTES do contato. | `video/81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4` · `reference-frames/v25/` |
| **V24** (§2.24) | **A boca abre no tamanho da peça.** Lábios esticados ao redor da haste grossa, sem atravessar/clipping; a abertura acompanha o diâmetro da haste (V24-C4). | `video/93/93a0c5cd9d5f694535405e73fde6a33e0fe46b5f9c694e57c294533cb3b7e884.mp4` · `reference-frames/v24/` |
| **V10** (§2.10) | **Escada por tamanho, não por tempo.** Haste ~74 px (pequena) → ~122 px (passo 1) → ~144 px (passo 2); glande ~60×50 px → ~100×95 px (×1,65 e ×1,95 na grossura; ×~1,7–1,9 na glande). A boca (e a expressão) segue o tamanho da peça. | `video/e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4` · `reference-frames/v10/` |
| **V6-A** (§2.6.1) | **Contato raso: ponta nos lábios, não inserção.** A cabeça desce e a ponta encontra a boca, mas a boca não engole a ponta; a ponta permanece visível contra os lábios. Resolve o [NÃO OBSERVÁVEL] "na boca vs. junto à boca" como **junto à boca**. | `video/69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4` · `reference-frames/v06/` |
| **V5** (§2.5, regra de não-clipping) | **Regra decidida pelo dono (2026-12-07):** a boca abre exatamente no tamanho da peça (abertura dirigida pela grossura, até a abertura máxima); se a peça for muito grande, ela simplesmente não penetra na garganta inteiramente — a profundidade de inserção é limitada pela capacidade da boca/garganta. | `video/e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4` · `reference-frames/v05/` |

**O que NÃO está nos vídeos (não inventar):** nenhuma animação do amplected abre a boca (verificado: 129 ações em `burnice_blow.blend`, nenhuma com abertura — `AUDIT_ORAL_MOUTH_OPEN.md`). A abertura é autorada no Godot (morph), não vem de animação. Não há shape key de boca em nenhum mesh.

### 1.3 Abertura das nádegas / F5 abrir-fechar (`contact_left/right`, `glute_shear_l/r`, `piece_part`)

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V29** (§2.29) | **A referência direta do F5 e da abertura pela penetração.** As bandas abrem (t≈0 e t≈5,0 s) e fecham (t≈1,5–3,25 s) ritmicamente. A abertura é **afastamento lateral da nádega inteira** (cada banda se desloca para fora, fenda alarga, abertura exposta), simétrica, **sem cratera nem afundamento localizado em nenhum quadro** (V29-C2). A peça está retirada (fora) e as bandas mesmo assim abrem/fecham (V29-C4). **Critério de acerto: se o resultado for afundamento localizado, está errado; tem de ser abertura de caminho.** | `video/b1/b1dbcb3ed10323ee9dd14c7a93034176bce10a74353840522ff46d0518d25aa4.mp4` · `reference-frames/v29/` (28 quadros a 4 fps) |
| **V25** (§2.25) | As mãos do parceiro espalham as nádegas (duas mãos, uma em cada nádega, dedos espalhados, pressionando/espalhando, paradas no close-up inteiro, quadros 94–136 — V25-C4). A abertura se abre ANTES do contato (V25-C2). | `video/81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4` · `reference-frames/v25/` |
| **V2** (§2.2) | **Deformação por pressão (não dent).** As nádegas achatam-se/alargam-se e retornam em fase com o avanço/recuo das pernas do parceiro; a fenda abre/fecha; a compressão máxima coincide com o avanço — **o quadril dela é movido pelo impulso dele** (deformação por pressão), não por extensão ativa. Frequência ~1,0 Hz (FFT 1,043 Hz). | `video/77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4` · `reference-frames/v02/` |
| **V5 / V15 / V13 / V23** (§2.5, §2.15, §2.13, §2.23) | **As nádegas movem juntas, sem alternância literal.** V5: correlação esquerda×direita +0,98–1,00, atraso 0; rolamento ~3–5° + balanço lateral ~1,5% + alongamento vertical ~30% (aspecto 1,6→1,1). V15: correlação +0,88 (+0,979 na seção estacionária). V13: correlação +0,46. V23: juntas, sem alternância. **A alternância literal de altura das nádegas NÃO se confirma — modelar como rotação da pelve, não duas alturas.** | V5 `video/e6/…mp4` · V15 `video/a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4` · V13 `video/da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4` · V23 `video/d7/d760879a9c28a52227b8dc95f10659ac1dab0f0d0e63440148324ee2fab532cd.mp4` |

**O que NÃO está nos vídeos (não inventar):** nenhum vídeo mostra um afundamento localizado (cratera) onde a peça encosta — o dent profundo é escolha de implementação, não valor medido (G24: deformação local de silhueta no ponto de contato ≤ ~7% da largura local; variação cíclica total ~11–13%; sem confirmação de indentação localizada de ~21 mm). O V29 é o critério: afastamento lateral, não dent.

### 1.4 Toque / dent vs. abertura (pressão, `breast_press`, `hip_press`, `breast_dent`)

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V8** (§2.8) | **O tapa — canal de impulso, distinto do dent de pressão sustentada.** Dois tapas do parceiro (POV) na nádega, contatos 18,25–18,29 s e 19,71–19,75 s, palma espalmada, dedos juntos; blur de impacto 1–2 quadros ~0,71–0,75 s após cada contato, só na nádega atingida (V8-C8). Marca da mão em vermelho a partir de 19,04 s, unilateral, persistindo até o fade (~51 s) (V8-C9). **O rosto reage no mesmo quadro do primeiro impacto** (b→c em 19,00 s + dois corações rosas) — controle positivo de que o rosto reage a estímulo corporal, mas NÃO ao fluido (V8-C10). | `video/25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4` · `reference-frames/v08/` |
| **V2** (§2.2) | Deformação por pressão cíclica (ver §1.3). O quadril é movido pelo impulso do parceiro, não por extensão ativa. | `video/77/…mp4` · `reference-frames/v02/` |
| **V3** (§2.3) | Modo tronco: as mãos dela pressionam os seios juntos ao redor da peça (pontas dos dedos nas laterais dos seios); o contato é peça↔seios, mediado pela pressão das mãos — as mãos **não** tocam a peça diretamente neste modo. | `video/c0/…mp4` · `reference-frames/v03/` |
| **V11** (§2.11) | Pegada do titjob: duas mãos flutuantes, uma por seio, na lateral externa, dedos enrolados ao redor do tecido, apertando os seios ao redor da haste; pegada fixa (sem abrir/fechar com o ciclo), presentes ~12,4–31,75 s (V11-C4). | `video/bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4` · `reference-frames/v11/` |
| **G24** (spec §6) | **Deformação por pressão, medido:** largura aparente varia ciclicamente ~11–13% da largura local (V5 12,8% p5–p95 a ~0,8 Hz; V1-R1 10,8% a 1,41 Hz); deformação local de silhueta no ponto de contato ≤ ~7% da largura local (V5, mediana ~5%). Sem escala em mm no vídeo. | spec §6, G24 |

**O que NÃO está nos vídeos (não inventar):** nenhum vídeo mede a profundidade de um dent em mm — o dent é escolha de implementação. O que os vídeos mostram é **deformação por pressão** (achatamento/alargamento cíclico) e **afastamento lateral**, não cratera.

### 1.5 Jiggle / tecido mole (seguidor 1,75 Hz, `SOFT_PUSH`, `breast_press`/`hip_press`)

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V14** (§2.14) | **A frequência de referência: balanço ~1,75 Hz.** Centroide da pele, ponto do V, largura do decote e pingente com FFT ~1,73–1,83 Hz (período ~0,57 s); um só regime, sem componente lenta (V14-C1). Amplitude: centroide da pele faixa ~10% da altura do quadro; ponto do V ~14,8%; decote em y=0,40 faixa ~18,8% da largura (V14-C2). **Não é respiração.** | `video/32/32e249d9af3b0af8847dc42a0e73f05991355393df3f1a9512274ea60579b872.mp4` · `reference-frames/v14/` |
| **V5** (§2.5) | **Rolamento da pelve em `rear` + squash/stretch.** Inclinação do contorno superior ~3–5° + balanço travado ao ciclo; balanço lateral ~1,5% da largura; **sem anti-fase vertical das nádegas** (V5-C11). Razão de aspecto da massa visível ~1,6 (afastado) → ~1,1 (próximo), largura quase constante (±10%), altura visível +80% (V5-C12). Ritmo por trecho, não constante (T1 ~1,03 s, T3 ~1,37 s, T4-close 0,50 s, T5/T6 deriva lenta sem ciclo — V5-C9; o ~1,0 Hz é da língua/ponta, não do quadril). | `video/e6/…mp4` · `reference-frames/v05/` |
| **V15** (§2.15) | Amplitude do vaivém: centroide vertical das nádegas com desvio-padrão ~0,05 e faixa p10–p90 ~0,13 da altura do quadro na seção estacionária (V15-C2). Nádegas juntas (V15-C3). | `video/a9/…mp4` · `reference-frames/v15/` |
| **V27** (§2.27) | **As bolas balançam travadas ao ciclo, sem contração própria.** Borda inferior desce ~31 px na retirada e sobe na inserção, travada ao ciclo de 0,6 Hz; largura aparente muda porque as bolas descem, não porque encolhem (V27-C3, C4, C5). | `video/b7/b7a7b1889d03faae955132aacdc2fb3d60fc00914b937979da319f6501bff083.mp4` · `reference-frames/v27/` |

**O que NÃO está nos vídeos (não inventar):** nenhum vídeo mostra pulso visível da haste nem contração distinta das bolas no clímax (ver §5). O jiggle é balanço travado ao ciclo + rolamento da massa, não oscilação livre.

### 1.6 Poses

| Pose | Vídeos (o que informa) |
|---|---|
| **`rear`** | **V5** (§2.5) — canônico: tronco ~45°, quadril ponto mais alto, joelhos em contato contínuo, look-back. **V15** (§2.15) — POV traseiro baixo, vaivém ~1,2 Hz, olhar para trás ~135°. **V23** (§2.23) — loop exato de 15 quadros, 1,6 Hz. **V13** (§2.13) — close-up, sem ritmo estacionário. **V8** (§2.8) — traseira com espelho, ciclo ~0,96 s. **V29** (§2.29) — debruçada na mesa, bandas abrindo/fechando. |
| **`oral`** (zona; `low_front` é oral por D4) | **V3** (§2.3) — frontal POV, ciclo ~0,5 Hz, dois modos, jatos. **V7** (§2.7) — pegada da mão, pausa ~1,8 s, 4 estados. **V9** (§2.9) — perfil, mão na cabeça, pausa ~4 s. **V10** (§2.10) — perfil, dois tamanhos, escada por tamanho. **V24** (§2.24) — perfil, sucção, ciclo ~0,48 Hz assimétrico. **V26** (§2.26) — ciclo que desacelera ~1,4→~1,0 Hz, cabeça para ~4,0 s antes do fluido. **V28** (§2.28) — oral no carro, fluido em três ondas. **V19** (§2.19) — oral supina (pose nova, futuro). **V21** (§2.21) — oral de bruços com pernas levantadas, pegada (pose nova, futuro). |
| **`low_front`** | É oral por D4 (confirmado por V3, V6, V7, V9). Ver `oral` acima. |
| **`prone`** | **V4** (§2.4) — **canônico**: tronco horizontal (±10°), quadril ponto mais alto, apoio nos joelhos (D1), braços estendidos para a frente, ciclo ~1,5 Hz, retirada ≤0,05 s. **V21** (§2.21) é oral de bruços — pose distinta, não `prone`. |
| **`stand_lean`** | **V1** (§2.1) — tronco pitch ~45–70° da vertical, estável durante a oscilação; quadril ponto mais alto; mãos entrelaçadas entre os joelhos; oscilação traseira ~1,3 Hz (R1); dois regimes de profundidade (R1 retirada parcial ~1,3 Hz; R2 inserção profunda mantida, quase estática, energia ~5× menor). |
| **`chair`** | **V2** (§2.2) — **a pose corrigida é ajoelhada/sentada de frente para o encosto**, joelhos bem flexionados sobre o assento, tronco debruçado sobre o encosto, antebraços no topo do encosto; ~1,0 Hz; zero deriva em 28,8 s. **Atenção:** `chair_lean` está depreciada por decisão do dono — V2 é referência de teste de deriva e de deformação por pressão, não uma pose a implementar agora (N3 pendente). **V27** (§2.27) — sentada na cadeira, vaivém 0,6 Hz (legenda "Esta silla tiene un bulto enorme"). |
| **`chest_close` / titjob** | **V11** (§2.11) — **a única referência de titjob**: peça vertical entre os seios, período ~0,85 s (~1,2 Hz), excursão da glande ~140 px (~0,20 da altura do quadro), duas mãos flutuantes apertando os seios ao redor da haste (pegada fixa, ~12,4–31,75 s). **V3** (§2.3) — modo tronco: peça entre os seios com as mãos dela pressionando (B1/B2/B3, cortes duros). **V6-A** (§2.6.1) — seios pressionados juntos pelas mãos dela o trecho inteiro (pegada de apresentação, sem tocar a peça). |
| **Poses novas (futuro, não implementar sem decisão)** | **V19** — oral supina (braços atrás da cabeça, mão do parceiro na cabeça). **V21** — oral de bruços, pernas levantadas. **V22** — vaginal supina, pernas abertas e levantadas, avanço lento. **V18** — de quatro na cama (mãos e joelhos, cabeça baixa, nádegas levantadas). **V6-D** — supina de pernas para cima (N1 pendente). **V6-B** — reclinada de pernas elevadas. |

### 1.7 Transições (fade+reload; transições simples)

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V1** (§2.1) | **A referência fundadora do fade+recarregar.** As mudanças de pose acontecem dentro de fades (V1-C7: clímax elidido — transição por fade/corte para estado posterior persistente; sem pico de movimento; sem retorno automático). Cortes traseira↔frontal sem mudar a pose (V1-C5). | `video/49/…mp4` · `reference-frames/v01/` |
| **V16** (§2.16) | **A qualidade-alvo das transições simples.** Recline ~1,75–2,5 s contínuo (sentada ereta → deitada de costas em ~0,75 s); **sem corte nem fade**, corpo em movimento contínuo, câmera fixa (rosto no mesmo lugar do quadro), recline parcial e modesto, ação não pausa (engajamento continua) (V16-C3, C4). É o modelo para transições simples dentro da mesma cena — não para trocar de pose (aí é fade+recarregar, V1). | `video/f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4` · `reference-frames/v16/` |
| **V11** (§2.11) | Loop por dissolve pontilhado (~39,5–39,9 s) → azul sólido (~39,9–40,85 s) → reinício (V11-C8). | `video/bc/…mp4` · `reference-frames/v11/` |
| **V12** (§2.12) | Reinício por corte seco (arquivo termina aberto, sem fade; reinício volta ao fechado por corte) (V12-C8). | `video/7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4` · `reference-frames/v12/` |
| **V20** (§2.20) | Corte único em t=4,95 s ligando dois momentos diferentes (V20-C1). | `video/d8/d8854c0de73461b6733749cea27d24cd9f45d90728242af6b84c97f37641c9b3.mp4` · `reference-frames/v20/` |

### 1.8 Atrito (fricção — `F = μ·N·(−v̂)`)

**Nenhum vídeo mede atrito diretamente.** É uma grandeza derivada (resistência no contato, função de pressão normal, superfície/local, estado de lubrificação e velocidade relativa). O que os vídeos dão são os ingredientes — não inventar um valor de μ a partir deles:

| Vídeo | Ingrediente que informa |
|---|---|
| **V25** (§2.25) | A superfície de contato real: a abertura segue o diâmetro local da peça (fenda → oval → glande → haste). Sem superfície real, não há atrito a calcular. |
| **V2** (§2.2) | Pressão cíclica: a deformação das nádegas varia com a fase (achatam/alargam); o quadril é movido pelo impulso do parceiro. É a evidência de que a pressão normal varia no ciclo. |
| **V10** (§2.10) | **Transiente de degrau de tamanho:** o ritmo dobra no degrau (peça pequena ~0,63 Hz → grande ~1,3 Hz) com transitório irregular de ~20 s; o avanço lento após aumento de magnitude é ~1,8× por ~8–10 s (estacionário independente do tamanho). É o comportamento que o atrito tem de reproduzir (resistência maior logo após o aumento). |
| **V5** (§2.5.11) | Grossura e resistência à entrada: a haste é estável dentro de cada insert e cresce **entre** os inserts (degrau, não contínuo). |

**Regra do dono (2026-12-08):** atrito é necessário; medir por local (cada local tem um perfil); calcular só nos pontos reais de contato, leve. Sequência: aberturas primeiro, atrito depois (o atrito precisa de superfícies reais de contato).

### 1.9 Escada de reação / rosto (reaction ladder)

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V5** (§2.5) | **A escada de marcadores (o modelo da reação).** Rubor → língua → corações (~33 s) → suor (~64 s) → sopro (~70 s) → grade rosa (~78 s); cada marcador entra e não sai (exceto o fluido, que some em T5 e volta em T6) (V5-C6). O driver é a **magnitude do estímulo (comprimento + grossura), não o tempo**; o canal de expressão NÃO é chaveado pelo evento de fluido (e sim pela intensidade acumulada, fase do ciclo e regime do vídeo). | `video/e6/…mp4` · `reference-frames/v05/` |
| **V10** (§2.10) | **A prova de que a escada é por tamanho, não por tempo.** Peça pequena: blush leve, sem lágrima, sem saliva; peça grande: blush forte, fio de saliva ~52 s, lágrima ~78 s, filete ~90 s (V10-C5). | `video/e7/…mp4` · `reference-frames/v10/` |
| **V3** (§2.3) | **Olhos como canal de estado.** Olhos fecham com a profundidade do contato e abrem quando a cabeça se afasta (correlação inversa, r = −0,58 a −0,61, lag 0±0,2 s). Marcadores distintos: corações = engajamento/olhar; suor = esforço acumulado (aparece tarde, ~50 s); linhas de velocidade = pico de intensidade (só no pós-jato). | `video/c0/…mp4` · `reference-frames/v03/` |
| **V7** (§2.7) | 4 estados discretos (a)–(d); (a)/(b) alternam como fases do ciclo; (c)/(d) terminais antes do fluido (V7-C4). **Olhos travados à posição da cabeça, lag zero** (r = −0,79, lag 0,0±0,2 s: olhos abertos no topo da excursão, semicerrados embaixo). | `video/23/…mp4` · `reference-frames/v07/` |
| **V8** (§2.8) | 6 estados confirmados (a)–(e)+(g) no espelho (V8-C5). **O rosto reage ao tapa no mesmo quadro do impacto** (19,00 s) e **não reage ao fluido** (estado (e) começa 41,42 s, antes do fluido). O ritmo do loop acelera após os tapas (~0,9 s → ~0,45 s). | `video/25/…mp4` · `reference-frames/v08/` |
| **V24** (§2.24) | **Sucção como canal de fase do ciclo, não do fluido.** A bochecha afunda na posição recuada (quadros ~45, ~122) e está cheia/neutra na posição funda (quadros ~15, ~30, ~184) (V24-C2). | `video/93/…mp4` · `reference-frames/v24/` |
| **V6-A** (§2.6.1) | Arco de atitude em 5 estágios (contrariedade → surpresa → flerte → envolvimento → saturação), cada um com gatilho de cena; olhos abertos quando a cabeça está em cima, fechados/semicerrados quando está embaixo. | `video/69/…mp4` · `reference-frames/v06/` |
| **V12** (§2.12) | Rosto em 3 estágios chaveados à revelação (semicerrado → fechando → olhos bem abertos na câmera em 1,67 s); boca pequena fechada no fim (V12-C5). | `video/7f/7ffa81e4…mp4` · `reference-frames/v12/` |
| **G12** (spec §6) | **Velocidade das transições de expressão, medida:** snap de keyframe 1–3 quadros (≤0,03–0,10 s) para trocas com a cabeça parada; rampa contínua 0,6–1,0 s para a abertura dos olhos acoplada à profundidade da cabeça. | spec §6, G12 |

**O que NÃO está nos vídeos (não inventar):** **não há "reação ao fluido" em nenhum vídeo** — o onset do fluido não produz mudança de expressão em V7, V9, V10, V15, V19, V26, V28 (ver §5). Não há clímax feminino distinto visível em nenhum vídeo (G3: nenhum espasmo, contração ou tremor corporal nos trechos de fluido; todos os "clímax" são ejaculação do POV).

### 1.10 Fluido (gramática por zona; fluido como estado do loop)

A gramática completa está em spec §1.4 e §1.4.1 (tabela de onsets a fps nativo). Resumo para implementação:

| Regra | Evidência |
|---|---|
| **A zona de contato separa as gramáticas (oral vs. traseira), não o estado da peça.** | §1.4.1 [FATO] |
| **Oral: aéreo em 3 de 8.** Arcos balísticos espessos em V3 (4 pulsos, 74,80–81,30 s, ~2,8 s de jato em 6,5 s); fios finos em V7 (55,07 s, sem pulsos contáveis) e V6-E2 (~440,2 s). Depositado nos outros 5: V9 (massa estática, 34,08 s), V10 (respingo/depósito, ~96,9 s), V19 (filetes ligando a boca à peça retirada, ~4,7 s), V26 (crescimento gradual, ~4,2 s), V28 (três ondas, ~2,4 s). | V3 §2.3, V7 §2.7, V6-E §2.6.5, V9 §2.9, V10 §2.10, V19 §2.19, V26 §2.26, V28 §2.28 |
| **Traseira: NUNCA jato aéreo, sempre depositado/escorrido.** V5 (fio fino sobre a nádega, ~18,7 s; retorno abrupto ~87,6–88,0 s começando pela peça), V6-B2 (~208,1 s), V6-C1 (~272 s) e C3 (~324,0 s), V6-D2 (~358,6 s) e D4 (~387,5 s), V4 (filete único por gravidade, ~23,3–23,4 s), V8 (filete único ~1,3 s, 41,75–43,08 s), V13 (filetes na haste retirada, ~20,5 s), V15 (filetes na haste exposta, ~52 s). | §1.4.1 |
| **Fluido como estado do loop (não evento instantâneo).** Aparecer → persistir → limpar → reaparecer. V5: aparece ~18,7 s, some ~68–87,6 s (fase limpa longa, contato continua), volta abrupto ~87,6–88,0 s. V6-C: dois eventos com limpeza no meio (~288–290 s) sem parar o contato. | V5 §2.5, V6-C §2.6.3, §1.4 |
| **Limpeza entre ciclos não exige parada do contato** (V6-C). | §1.4, V6-C |
| **Retirada pode acontecer DURANTE o evento.** V6-D2: onset 358,6 s engajada → peça fora 360,8–364,0 s → fluido continua escorrendo da região genital com a peça fora. | §1.4.1, V6-D §2.6.4 |
| **Pausa pré-clímax → fluido no recontato.** V7 ~1,8 s (53,2–55,0 s) → fluido 55,07 s simultâneo ao retorno; V9 ~4 s (s 30–33) → fluido 34,08 s; V8 ~5 s (36–41,7 s) → primeira gota 41,67–41,79 s; V26 cabeça para ~4,0 s antes do fluido. **Contra-exemplos sem pausa:** V1 (contínuo até o fade) e V10 (boca engajada até o flash). | §1.5, V7 §2.7, V9 §2.9, V8 §2.8, V26 §2.26 |
| **Depois de gozar dentro, o fluido vaza/escorre para fora por gravidade.** V6-D2 (escorrimento sobre as coxas internas com a peça fora), V4 (filete entre as nádegas até o lençol), V8/V15 (gotejamento por gravidade, poça/estrias). | §1.4.1 |

**Arquivos (fluido):** V3 `video/c0/…mp4` · V5 `video/e6/…mp4` · V6 `video/69/…mp4` · V7 `video/23/…mp4` · V8 `video/25/…mp4` · V9 `video/c8/…mp4` · V10 `video/e7/…mp4` · V13 `video/da/…mp4` · V15 `video/a9/…mp4` · V19 `video/82/822b637c237706bf2bd1d3068917ba193d85eae1cea85b858b944e799eca5be4.mp4` · V26 `video/63/63a5bad3fe1853cb265c3c2f106d49f5ed8dd93d0e8ca2272b35d6b9c167f558.mp4` · V28 `video/ad/ade0d95f8b864e620059f82d94eb33dffe106797ab78ae273aed28da4cc8cad6.mp4`

### 1.11 Roupa

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V14** (§2.14) | **A referência de física de roupas.** Tecido justo segue o corpo com **lag zero** a 60 fps (correlação +0,95, lag 0 quadros); o decote estica (largura da pele em y=0,40 anti-correlacionada com o centroide −0,74); o pingente é o único elemento solto (pendular em x a ~1,73 Hz). Balanço ~1,75 Hz (não é respiração). | `video/32/…mp4` · `reference-frames/v14/` |
| **V11** (§2.11) | Desabotoar em dois tempos (parcial ~0,6–1,0 s → fecha ~1,1–1,25 s → total ~1,3–1,5 s); **o sutiã desliza para baixo e some em ~0,2 s** (4,3–4,5 s) quando totalmente removido, com uma mão flutuante pressionando o abdômen. | `video/bc/…mp4` · `reference-frames/v11/` |
| **V12** (§2.12) | **Auto-despir por ela (zíper).** Cursor y≈0,35→0,90; a abertura segue com atraso (pele 0→~0,57, continua crescendo depois que o cursor para, até ~1,9 s); primeira pele ~0,33 s, primeiras aréolas ~0,67 s, exposição total ~1,60–1,67 s; **"pop" dos seios 1,50–1,57 s** (largura 0,528→0,619) + "squash" 1,60–1,63 s. Estado final aberto e parado. | `video/7f/7ffa81e4…mp4` · `reference-frames/v12/` |
| **V20** (§2.20) | **A roupa desce mas NÃO some.** O jeans fica nas coxas (não sai do quadro); a jaqueta fica pendurada atrás dela; a calcinha permanece vestida. **Regra: se não for totalmente removida, permanece** (§2.12). | `video/d8/…mp4` · `reference-frames/v20/` |

### 1.12 Proporções da personagem (V5 — alvos do reshape)

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V5** (§2.5.10, Tabela A) | **Os alvos intrínsecos do reshape.** P-1: cada nádega = 0,50 da largura do quadril (BUBUROSTO 0,39–0,415, +20–28%). P-2: separação entre centros das nádegas / largura do quadril = 0,50. P-3: largura de cada seio / separação entre centros = 1,00 (seios encontram-se na linha média, sem vão; +14%). P-4: altura/largura de cada seio = 1,24–1,54 (BUBUROSTO 0,82, +50–90%). P-5: rosto/ombros = 0,48. P-6: cabelo/ombros ~1,45. P-7: cabelo/rosto ~3,0. P-10: óculos/rosto = 1,14. **O delta é sobretudo largura.** (Decisão do dono 2026-12-08: o remodel NÃO é o próximo passo — a Burnice foi importada para pular essa etapa. Os alvos ficam aqui para quando o reshape voltar.) | `video/e6/…mp4` · `reference-frames/v05/` |
| **V15** (§2.15) | **Confirmação independente de P-1.** Cada nádega 0,46–0,51 da largura das nádegas (média ~0,48), por criador independente (WutBoi). | `video/a9/…mp4` · `reference-frames/v15/` |

### 1.13 Câmera / POV

| Vídeo | O que informa (medido) | Arquivos |
|---|---|---|
| **V15** (§2.15) | **O enquadramento do `rear` em POV.** Câmera fixa, POV baixo traseiro, sem corte/pan/zoom/fade em 5–57 s; nádegas nos 2/3 inferiores, peça no centro inferior em primeiro plano (V15-C10). | `video/a9/…mp4` · `reference-frames/v15/` |
| **V1** (§2.1) | **Câmera ≠ pose.** Trocas traseira↔frontal sem nenhuma mudança corporal (V1-C5). É o teste: trocar a câmera no meio do loop e verificar que pose, apoios e fase permanecem idênticos. | `video/49/…mp4` · `reference-frames/v01/` |
| **V9** (§2.9) | **O perfil como enquadramento de validação do alinhamento** (o POV frontal esconde desvios de eixo). Mesma pose nos dois enquadramentos; só a câmera muda (dissolve s 38) (V9-C5). | `video/c8/…mp4` · `reference-frames/v09/` |
| **V8** (§2.8) | Espelho/face-cam como opção de N2 (rosto visível e sincronizado com a pose durante `rear`) (V8-C2). | `video/25/…mp4` · `reference-frames/v08/` |
| **V5** (§2.5) | Câmera como ação do parceiro: push-ins/wipe acoplados à intensidade, sem mudança de pose (V5-C8). | `video/e6/…mp4` · `reference-frames/v05/` |
| **V16** (§2.16) | Câmera fixa, rosto no mesmo lugar do quadro durante o recline (V16-C4). | `video/f2/…mp4` · `reference-frames/v16/` |
| **V13** (§2.13) | Traseira em close (enquadramento de close do quadril). | `video/da/…mp4` · `reference-frames/v13/` |
| **V11** (§2.11) | Modo POV: nenhum corpo do parceiro visível; só mãos e peça flutuantes (V11-C3). | `video/bc/…mp4` · `reference-frames/v11/` |

---

## 2. Avaliação por vídeo (V1–V29)

Legenda: **Acionável** = tem números + critério verificável que uma implementação pode ser checada contra. **Inspiracional** = estilo/atmosfera, sem medida usável. **Único** = única fonte daquele comportamento. **Redundante** = outro vídeo dá a mesma medida/mecanismo.

| Vídeo | O que diz ao código (uma linha) | Acionável? | Único / redundante | Obsoleto / corrigido? |
|---|---|---|---|---|
| **V1** | `stand_lean` (~45–70°), dois regimes de profundidade, fade+recarregar, câmera≠pose, clímax elidido | Sim | Único (fade+recarregar; dois regimes; clímax elidido) | Não |
| **V2** | Cadeira de frente para o encosto (pose corrigida), ~1,0 Hz, deriva zero em 28,8 s, deformação por pressão | Sim | Único (teste de deriva; cadeira) | Pose corrigida (§7.1.1); `chair_lean` depreciada — usar como teste, não como pose |
| **V3** | Oral ~0,5 Hz, dois modos, olhos por profundidade, 4 jatos em arco, retorno lento ~1–2 s | Sim | Único (jatos orais; dois modos) | Não |
| **V4** | Prone canônico (D1 joelhos), ~1,5 Hz, retirada ≤0,05 s, filete por gravidade | Sim | Único (prone; retirada como evento) | Não |
| **V5** | Proporções P-1–P-10, escada de marcadores, fluido como estado, rolamento ~3–5°, sem alternância | Sim | Único (proporções; escada; fluido-estado) | V5-C9 corrigido: o ~1,0 Hz é da língua/ponta, não do quadril |
| **V6** | Compilação: frequências 0,7–3,0 Hz, limpeza de fluido sem parar o contato, supina (N1), duas peças (N4) | Parcial | Redundante na maior parte (cada segmento duplica um vídeo dedicado); único na faixa de frequências e na limpeza | V6-A5 corrigido: sem depósito (são sparkles estáticos); V6-B reclassificado |
| **V7** | Pegada oral contínua (~1,8 s), pausa ~1,8 s, 4 estados, olhos travados à cabeça (lag 0) | Sim | Único (pegada deslizante; pausa com fluido no recontato) | Não |
| **V8** | Tapa (impulso + marca + reação no mesmo quadro), 6 estados no espelho, pausa ~5 s, filete ~1,3 s | Sim | Único (tapa; controle positivo rosto-reage-ao-tapa) | Leitura da mão corrigida (§7.1.8): é a mão do parceiro, dois tapas |
| **V9** | Perfil valida alinhamento, mão na cabeça, pausa ~4 s, fio de saliva (não contínuo) | Sim | Único (perfil como validação) | Não |
| **V10** | Escada por tamanho (×1,65/×1,95), ritmo dobra no degrau, sem pausa pré-clímax, sem mãos | Sim | Único (escada por tamanho — fundação da reaction ladder) | Não |
| **V11** | Titjob ~1,2 Hz, pegada fixa das mãos, sutiã some em ~0,2 s, POV mãos flutuantes | Sim | Único (titjob; remoção do sutiã) | Não |
| **V12** | Auto-despir por zíper (1,60–1,67 s, "pop" 1,50–1,57 s), rosto em 3 estágios | Sim | Único (auto-despir por ela) | Não |
| **V13** | Close traseiro, retirada ~18–20 s, filetes depositados ~20,5 s, **sem ritmo estacionário** | Parcial | Redundante (retirada+fluido = V4/V5/V15); único como controle negativo de ritmo | Não |
| **V14** | Balanço ~1,75 Hz, tecido justo lag zero, decote estica, pingente único solto | Sim | Único (física de roupas; frequência 1,75 Hz) | Não |
| **V15** | Traseira POV ~1,2 Hz, olhar para trás ~135°, P-1 confirmado, quarto vivido | Sim | Único (olhar ~135°; quarto; confirmação P-1) | Não |
| **V16** | Raio-X desde o quadro 0, recline sutil ~0,75 s sem corte, mãos no quadril | Sim | Único (raio-X; transição sutil) | Não (futuro: raio-X e transição são trabalho futuro) |
| **V17** | Vaivém ~3,0 Hz (o mais rápido), janela raio-X surge ~3,0–3,5 s (fade ~0,5 s) | Sim | Redundante (3,0 Hz = V6-B; raio-X = V16; único no fade-in da janela) | Recline corrigido: está no V16, não aqui |
| **V18** | De quatro, raio-X em perfil, parceiro masculino visível, vaivém ~1,0 Hz | Sim | Único (parceiro visível; pose de quatro) | Não (futuro: pose nova, parceiro visível, raio-X) |
| **V19** | Oral supina, mão do parceiro na cabeça, fluido depositado ~4,7 s, sem vaivém | Sim | Único (oral supina; 2ª mão-na-cabeça) | Não (futuro: pose nova) |
| **V20** | Jeans desce mas não some, jaqueta pendurada, dois segmentos com corte | Sim | Único (roupa desce mas permanece) | Não |
| **V21** | Pegada oral (mão frouxa, sem bombear), de bruços com pernas levantadas | Sim | Único (pegada frouxa, sem bombear) | Não (futuro: pose nova) |
| **V22** | Vaginal supina, avanço lento, inserção profunda mantida ~2,1 s | Sim | Único (avanço lento / inserção profunda) | Não (futuro: pose nova) |
| **V23** | Loop exato de 15 quadros, 1,6 Hz, olhar para trás, nádegas juntas | Sim | Redundante (mesma fonte que V25 — §2.25.7); único no loop exato de 15 quadros | Não |
| **V24** | Sucção (bochecha afunda no recuo), ciclo oral ~0,48 Hz assimétrico, boca no tamanho da peça | Sim | Único (sucção como canal de fase) | Não |
| **V25** | Abertura segue o diâmetro local (30–35 → 45–47 → 60+ → 40 px), mãos espalhando as nádegas | Sim | Único (abertura×diâmetro — regra do morph) | Não |
| **V26** | Ciclo desacelera ~1,4→~1,0 Hz, cabeça para ~4,0 s antes do fluido, fluido cresce gradual, haste sem pulso | Sim | Único (parada da cabeça; achado negativo do pulso) | Não |
| **V27** | Vaivém 0,6 Hz, bolas balançam travadas ao ciclo, sem contração própria, sem fluido | Sim | Único (movimento das bolas; achado negativo da contração) | Não |
| **V28** | Fluido em três ondas, filetes engrossam (não alongam), oral no carro | Sim | Parcialmente redundante (crescimento gradual sem jato = V26; único nas três ondas) | Não |
| **V29** | Bandas abrem/fecham ritmicamente, afastamento lateral, sem cratera | Sim | Único (F5 / abertura das bandas) | Não |
| **V30** | **Referência principal da Hibana (5 atos): traseiro 0,62 e 1,20 Hz, oral 1,33 Hz com cabeça parada, 3 eventos de fluido crescentes por gravidade, pegada de duas mãos, olhar segurado** | Sim | **Único (o vídeo completo da personagem; o objetivo máximo)** | Não |

**Balanço:** 25 de 30 são acionáveis (com números e critério). Os parciais (V6, V13, V28) são acionáveis numa parte e redundantes noutra. Nenhum vídeo é puramente inspiracional — até os de cenário (V15, V28) têm medidas usáveis. O que muda é o escopo: V16/V18/V19/V21/V22 são trabalho futuro (raio-X, poses novas, parceiro visível), não código atual.

---

## 3. Ranking — as 10 referências que mais pesam para o código

1. **V30** (§2.30) — **A referência principal da Hibana: o vídeo completo (5 atos), o objetivo máximo de todos os agentes.** Traseiro 0,62 e 1,20 Hz, oral 1,33 Hz com cabeça parada, 3 eventos de fluido crescentes por gravidade, pegada de duas mãos, olhar segurado, redondeza das nádegas. Sem ele, não há alvo de semelhança para a Hibana.
2. **V5** (§2.5) — A personagem-referência do produto inteiro (proporções P-1–P-10, escada de marcadores, fluido como estado do loop, rolamento/squash do quadril, sem alternância das nádegas). A referência artística de proporções; o V30 é a referência da personagem em uso.
3. **V25** (§2.25) — A abertura segue o diâmetro local da peça (30–35 → 45–47 → 60+ → 40 px). É a regra do morph de abertura; sem ele, não há como implementar a abertura.
4. **V29** (§2.29) — As bandas abrem e fecham por afastamento lateral, sem cratera. É o critério de acerto do F5 e da abertura pela penetração — o trabalho em andamento.
5. **V3** (§2.3) — O melhor oral: ciclo ~0,5 Hz, dois modos de contato, olhos por profundidade, os únicos jatos orais medidos (4 pulsos), retorno lento ~1–2 s.
6. **V15** (§2.15) — O melhor traseiro: POV baixo, vaivém ~1,2 Hz, olhar para trás ~135° (a forma a seguir, não os ~180° do V5), confirmação independente de P-1, quarto vivido.
7. **V14** (§2.14) — A frequência do jiggle (~1,75 Hz) e a física de roupas (tecido justo, lag zero). Sem ele, o seguidor de tecido não tem frequência.
8. **V10** (§2.10) — A escada por tamanho (×1,65/×1,95): a prova de que a reação é por magnitude, não por tempo. É a fundação da reaction ladder.
9. **V7** (§2.7) — A pegada oral (deslizamento contínuo ~1,8 s) e a pausa pré-clímax (~1,8 s) com fluido no recontato. A referência da mão na peça.
10. **V11** (§2.11) — O único titjob: ciclo ~1,2 Hz, peça vertical, mãos apertando os seios, sutiã some em ~0,2 s. Sem ele, não há `chest_close`.

Logo atrás (ainda muito importantes, fora do top 10 por pouco): **V4** (prone canônico + retirada como evento), **V8** (tapa + controle positivo da reação), **V21** (pegada oral frouxa), **V9** (perfil valida alinhamento + mão na cabeça), **V24** (sucção como canal de fase + boca no tamanho da peça).

---

## 4. Menos úteis para código (e por quê)

| Vídeo | Por quê (honesto) | O que ainda vale |
|---|---|---|
| **V18** | Tudo nele é trabalho futuro (pose de quatro, parceiro visível, raio-X em perfil). Nada dele entra no código atual. | Vaivém ~1,0 Hz (dele, não dela) e o canal em perfil — guardar para a fase de poses/raio-X. |
| **V13** | Retirada + fluido depositado duplicam V4/V5/V15. O valor é o enquadramento de close e o controle negativo (sem ritmo estacionário — não inventar ritmo). | Close traseiro; símbolo rosa inflando no evento (P-5). |
| **V28** | O crescimento gradual do fluido sem jato duplica V26. As três ondas são o único achado novo, e é detalhe de gramática de fluido, não mecanismo central. | Três ondas com recesso/platô; filetes engrossam (não alongam); cenário de carro. |
| **V17** | O vaivém ~3,0 Hz duplica V6-B; a janela raio-X duplica V16 (só o fade-in ~0,5 s é novo). | O ciclo mais rápido do conjunto (3,0 Hz) e o fade-in da janela. |
| **V23** | Mesma fonte que V25 (§2.25.7) — mesma personagem, mesma cena. O loop exato de 15 quadros (1,6 Hz) é o único achado que V25 não dá. | Loop exato de 15 quadros; olhar para trás com olhos fechando. |
| **V6** (como um todo) | Compilação: cada segmento duplica um vídeo dedicado (A≈V3, C≈V5/V15, D≈V22, E≈V7). O valor está na faixa de frequências (0,7–3,0 Hz) e na limpeza de fluido sem parar o contato (C). | Frequências B ~3,0 Hz / C ~1,6 Hz / D ~2,78 Hz / A ~0,7 Hz; limpeza em C; supina (N1) e duas peças (N4) como backlog. |
| **V20** | Auto-despir que duplica o tema do V12, com a regra oposta (desce mas permanece). Útil, mas estreito. | A regra "não removida totalmente → permanece". |

---

## 5. O que NÃO inventar (achados negativos — são requisitos)

Estes são fatos medidos de **ausência**. Implementar qualquer um deles é contradizer as referências:

| Não inventar | Evidência (spec) |
|---|---|
| **Pulso visível da peça no clímax** | V26: largura da haste constante 74–76 px durante todo o evento de fluido (f96–166) (§2.26.3, §1.4.1). V27: diâmetro varia só com a fase do vaivém. V3: sem oscilação em fase com os jatos — só um degrau único de −11,8% através de P1 (G23). |
| **Contração distinta das bolas no clímax** | V27: as bolas balançam travadas ao ciclo de 0,6 Hz (descem ~31 px na retirada, sobem na inserção); nenhum evento distinto de subida/aperto, nenhum encolhimento mensurável (§2.27.2). V26/V28: bolas não visíveis. |
| **Reação ao fluido (expressão muda no onset)** | Nenhum vídeo mostra: V7, V9, V10, V15, V19, V26, V28 têm a mesma expressão antes, durante e depois do onset (§1.4.1). O rosto reage ao **tapa** (V8, mesmo quadro do impacto), não ao fluido. |
| **Alternância literal das nádegas (uma sobe, outra desce)** | V5: correlação +0,98–1,00, atraso 0 (§2.5). V15: +0,88 (+0,979 estacionário). V13: +0,46. V23: juntas. O que alterna é o rolamento da massa (~3–5°) + balanço lateral ~1,5% + alongamento vertical ~30%. |
| **Clímax feminino distinto (espasmo/contração)** | G3: nenhum espasmo, contração ou tremor corporal visível nos trechos de fluido de V3, V4, V7, V8, V9, nem em V5/V6-C/D/E. Todos os "clímax" são ejaculação do POV. |
| **Jato aéreo na traseira** | §1.4.1: nos vídeos traseiros (V4, V5, V6-B/C/D, V8, V13, V15) NUNCA há jato aéreo — sempre depositado/escorrido, mesmo com retirada. |
| **Abertura da boca vinda de animação** | Verificado em `burnice_blow.blend`: nenhuma das 129 ações abre a boca; nenhum shape key em nenhum mesh (`AUDIT_ORAL_MOUTH_OPEN.md`). A abertura é morph no Godot. |
| **Respiração como ciclo separado e mensurável** | §1.8 / G2: nenhum vídeo isola um ciclo respiratório; a respiração só é legível quando o contato pausa (V3 P1). É decisão de produto (P-2), não medida. |
| **Ritmo para V13** | V13-C2: nenhuma frequência de vaivém reproduzível (a FFT não tem pico periódico). Não inventar um ritmo para este vídeo. |

---

## 6. Arquivos

- **Spec (fonte única):** `~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md` (7448 linhas; §2.1–§2.30 por vídeo, §1 regras transversais, §3 máquinas de estado, §4 cena→fase, §5 decisões, §6 lacunas, §7 correções).
- **Vídeos originais:** `~/workspace/user/media_library/video/` — V1 `49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4` · V2 `77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4` · V3 `c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4` · V4 `9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4` · V5 `e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4` · V6 `69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4` · V7 `23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4` · V8 `25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4` · V9 `c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4` · V10 `e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4` · V11 `bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4` · V12 `7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4` · V13 `da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4` · V14 `32/32e249d9af3b0af8847dc42a0e73f05991355393df3f1a9512274ea60579b872.mp4` · V15 `a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4` · V16 `f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4` · V17 `ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4` · V18 `c5/c59fa3e49cabe2855c5a87000c986512fd55cf9cc5f2a64e55f12f4e982c039b.mp4` · V19 `82/822b637c237706bf2bd1d3068917ba193d85eae1cea85b858b944e799eca5be4.mp4` · V20 `d8/d8854c0de73461b6733749cea27d24cd9f45d90728242af6b84c97f37641c9b3.mp4` · V21 `a5/a55bebcc26beef9d3096c0683774c6a2f653163176e6f562300b26ed9045c8d6.mp4` · V22 `7f/7fa6cd858f7932d28a64b64f8a56396aded324888de411e5e159647b08360629.mp4` · V23 `d7/d760879a9c28a52227b8dc95f10659ac1dab0f0d0e63440148324ee2fab532cd.mp4` · V24 `93/93a0c5cd9d5f694535405e73fde6a33e0fe46b5f9c694e57c294533cb3b7e884.mp4` · V25 `81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4` · V26 `63/63a5bad3fe1853cb265c3c2f106d49f5ed8dd93d0e8ca2272b35d6b9c167f558.mp4` · V27 `b7/b7a7b1889d03faae955132aacdc2fb3d60fc00914b937979da319f6501bff083.mp4` · V28 `ad/ade0d95f8b864e620059f82d94eb33dffe106797ab78ae273aed28da4cc8cad6.mp4` · V29 `b1/b1dbcb3ed10323ee9dd14c7a93034176bce10a74353840522ff46d0518d25aa4.mp4` · V30 `11/11fa7664a202d6e00f68037b9eca49fca2e927ff5c880b3ddaf90a39013f7ec9.mp4`
- **Quadros-chave:** `~/workspace/rose-1.4.10/phase-2-2/reference-frames/v01/` … `v29/` (índice em `reference-frames/README.md`; extração em `reference-frames/extract_keyframes.py`). V29 tem 28 quadros a 4 fps; os demais, 4–8 quadros representativos. **V30** tem 100 quadros a 1 fps + 556 densos + 7 pranchas em `reference_frames/hibana_code_arct_main/` (extração por `ffmpeg`; ritmo medido por `delta-tools/measure_v30_rhythm*.py`).
- **Documentos de apoio:** `AUDIT_VIDEO_ACTIONS.md` (203 ações por pose, com os 5 gaps priorizados); `SIMILARITY.md` §10 (ações por pose, no branch `rose/docs-section-10`); `ROADMAP_NEXT_STEPS_DRAFT.md` (ordem de execução); `CONTROL_INTERFACE_DESIGN.md` §2.4.1 (ações autônomas por pose).
- **Auditoria de estado do Menu V2:** `MENU_V2_STATE_AUDIT.md` (2026-12-09, HEAD `f483e6f` + remoto `ef998c2`) — o que está entregue e verificado, o que está na árvore sem commit, o que está bloqueado e por quê, com números e commits; renders de verificação em `pose_render_check/audit_head_<pose>_{side,front,motion}.png`.

---

## 7. Menu V2 — poses Hibana (fonte: .blend amplected)

As 7 poses do Menu V2 **não** vêm dos vídeos V1–V30: a geometria de cada pose vem de um arquivo `.blend` do amplected (`blender-models/hibana_<pose>.blend`), e o método de postura base é o **delta** (`DELTA_POSE_METHOD.md` — aplica-se só o delta, pose do render − rest, sobre o rest de trabalho da `base`, 177 ossos por pose). O que os vídeos governam aqui são as **regras de comportamento** (ritmo, gramática do fluido, reação, abertura) — citadas por pose abaixo. A personagem de referência do produto inteiro é a do **V5** (PeachyPop34, §2.5) — a referência artística de proporções. A referência principal da Hibana é o **V30** (§2.30 — o vídeo completo, 5 atos), o objetivo máximo de todos os agentes.

| Pose | Fonte (.blend) | Frame base / ciclo | Regras do spec que governam |
|---|---|---|---|
| **base** | — (o rest de trabalho; a malha é o frame 2 assado) | estática | Proporções da personagem do V5 (§2.5). Desenho da personagem (cabelo, rosto, olhos, pele, uniforme): V30 (§2.30.1). Defeito aberto: barriga/cintura fina na parada (ver `MENU_V2_STATE_AUDIT.md` §4.3). |
| **ride** (Cavalgada) | `hibana_ride.blend` | base no frame neutro 231; ciclo 40 frames, **0,6 Hz** | Ritmo 0,6 Hz: V27 (§2.27, vaivém traseiro vaginal 0,6 Hz); V30 ato 2 (§2.30.4, 0,62 Hz). Gramática traseira do fluido: nunca jato aéreo, sempre depositado (§1.4.1). |
| **ass** (traseira) | `hibana_ass.blend` | ciclo 40 frames, **0,6 Hz**, dois pulsos | Gramática traseira (§1.4.1); V15 (§2.15, traseira em POV); V13 (§2.13, traseira em close); critério de abertura das nádegas: V29 (§2.29 — as bandas se abrem para os lados, nunca uma cratera). V30 ato 4 (§2.30.6, 1,20 Hz, close traseiro — nádegas nos 2/3 inferiores, redondas) e ato 1 (§2.30.3, olhar para trás segurado). |
| **blow** (oral) | `hibana_blow.blend` | foco 630–775; fim da ação personagem 693, peça 678; congelada a partir de 694; fluido 722–775 | Gramática oral (§1.4.1 — aéreo em 3 de 8); cabeça ao longo do eixo da peça: V9/V10 (§2.9/§2.10); pegada oral: V21 (§2.21 — a mão direita dela segurando a peça junto à boca, punho frouxo); fluido cresce gradual, sem jato, sem pulso da haste: V26 (§2.26). V30 ato 3 (§2.30.5, oral 1,33 Hz, cabeça para ~1,5 s antes do fluido, fluido em fio crescente). Boca abre exatamente ao tamanho da peça (requisito do Menu V2 — agente da noite). |
| **boner** | `hibana_boner.blend` | foco 200–400; ciclo 40 frames, **0,6 Hz**; pico no frame 220 | Ritmo 0,6 Hz: V27 (§2.27); V30 ato 2 (§2.30.4, 0,62 Hz). Gramática traseira do fluido (§1.4.1). O movimento do quadril (rise/depth) vem do .blend; o fix do eixo está em `f483e6f`. |
| **cum** (clímax) | `hibana_cum.blend` | foco 740–840; fim da ação personagem 775, peça 831; fluido 779–839 em **três ondas** (779–796, 800–820, 820–839) | Fluido em três ondas: V28 (§2.28); fluido cresce gradual: V26 (§2.26); gozar dentro + vazar/escorrer/gotejar por gravidade: V6-D2, V4, V8/V15 (§1.4.1). V30 ato 5 (§2.30.7, fluido no peito) — mas o V30 NÃO mostra três ondas (um evento crescente por ato); as três ondas vêm do V28/.blend. O corpo congelado é fiel à fonte (o .blend). Sem "reação ao fluido" (§5). |
| **amazon** (por cima) | `hibana_amazon.blend` | base no frame 686; ciclo 20 frames, **1,2 Hz** | Gramática vaginal (§1.4.1); personagem do V5 (§2.5). V30 ato 4 (§2.30.6, 1,20 Hz). O ciclo de 1,2 Hz e a geometria vêm do .blend. Defeito aberto: braços deformados (ver `MENU_V2_STATE_AUDIT.md` §4.3). |

**Estado e auditoria:** `MENU_V2_STATE_AUDIT.md` (2026-12-09) — tabela por pose com commits, verificação numérica e verificação visual headless (renders em `pose_render_check/audit_head_<pose>_{side,front,motion}.png`, cópia limpa do HEAD `f483e6f`). O que **não** vem dos vídeos e **não** deve ser inventado: pulso da peça, contração das bolas, reação ao fluido, alternância literal das nádegas, jato aéreo na traseira (§5).

---

*Última atualização: 2026-12-09. Cobertura: V1–V30 + §7 (Menu V2, poses Hibana). Se um vídeo novo chegar, avalie-o pela §2 (acionável? único? redundante?) e acrescente-o ao mapa da §1 — não reescreva o índice.*
