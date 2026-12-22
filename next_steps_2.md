> Estado: histórico (era 1.4.10 → transição, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE · próximos passos detalhados e evolução de realismo (`next_steps_2`)

Complemento técnico de [NEXT_STEPS.md](NEXT_STEPS.md) na branch `rose/piece-initial-entry-1.4.10` (base pós-`a8f6bd0`). Reúne o aprofundamento dos defeitos diagnosticados nos scripts e os novos requisitos de realismo (incluindo brilho/umidade da peça após penetração, contato físico, olhar/microexpressões, háptica e materiais compatíveis com GL Compatibility no Galaxy S25).

Documentos de referência: [NEXT_STEPS.md](NEXT_STEPS.md) · [NEXT_STEPS_3.md](NEXT_STEPS_3.md) · [GUIDELINE.md](GUIDELINE.md) · [ARCHITECTURE.md](ARCHITECTURE.md) · [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md) · [VALIDATION.md](VALIDATION.md).

---

## 1. Peça ancorada ao quadril do jogador (sem ficar presa na tela)

### Diagnóstico no código atual
- `adult_interaction.gd`:
  - `REST_OFFSET = (0, -0.048, -0.52)` (`linha 32`) e `REST_POSED = (0, -0.15, -0.16)` (`linha 37`): fora da `oral`, a peça fica posicionada quase no centro vertical da lente (`-4.8 cm` abaixo do olho e `-52 cm` à frente), tornando-se visualmente um elemento fixo na tela.
  - `_place_attached()` (`linhas 761–818`) crava o `tip` nas âncoras usando `_station_lens_transform()` e `station_push` / `station_gap` (`sex_positions.gd:140-152`, `camera_overlay.gd:22-48`), e `pin_station_piece()` (`821-824`) trava a peça na lente da estação quando o olhar é solto.
  - Em `camera_overlay.gd` (`41-42`), girar a câmera na estação roda em torno do olho (`station_yaw`, `station_pitch`), enquanto na visão livre `attach_to(camera)` herda integralmente `pitch` e `roll` da câmera.

### Implementação planejada
1. **Base anatômica de quadril abaixo da câmera:**
   - Em `State.ATTACHED`, calcular a transformação da peça a partir da posição do olho (`eye`), deslocada para baixo até a altura pélvica real do jogador (ex.: `-0.58 m` a `-0.68 m` abaixo da câmera em pé / ajustada ao agachar ou sentar) e um recuo/avanço curto (`-0.08 m` a `-0.14 m`), **seguindo apenas o `yaw` horizontal da câmera** (ou com acoplamento mínimo de `pitch`), nunca presa ao centro da tela.
   - Efeito esperado: olhando para a frente/rosto da personagem, a peça fica fora da parte superior da tela ou na borda inferior; olhando para baixo, o jogador vê a própria pelve/peça por inteiro.
2. **Aproximação natural na estação:**
   - Remover o comportamento de "HUD/widget colado": `sex_positions.gd` deve posicionar o **olho do jogador** (distância e altura confortáveis do corpo do jogador diante da personagem) de forma que o vetor natural do quadril até a zona (`oral`, `vaginal`, `chest`) alinhe a peça com pequena margem de mira (`aim`), e o avanço/recuo do usuário controle a entrada ao longo do eixo real do corpo.

---

## 2. Modelo único com 3 posições da peça (`oral`, `vaginal`, `chest`) e "Apresentar"

### Diagnóstico no código atual
- `adult_interaction.gd`:
  - `cycle_present()` (`980-984`) alterna apenas `"oral"` e `"chest"`, omitindo `"vaginal"`, e muda o estado para `State.PRESENTED` (solto em mundo com `_present_point()` + `_grip_goal()`).
  - `_zone_matches(kind)` (`1274-1275`) só aceita `oral` e `vaginal`, deixando `chest` / `breast` **sem bônus nem comportamento próprio de estação**.
  - `_contact_kinds()` (`1574`) mistura `"breast"` com `"breast_l"` e `"breast_r"`; `_zone("breast")` (`1323-1326`) mede profundidade perpendicular ao tórax (`inward = -chest.z`) em vez do **canal vertical entre os seios**; `_present_point("chest")` (`1052-1055`) coloca a peça `17 cm` acima e `10 cm` à frente, longe do vale mamário.
  - Em `vaginal`: `_zone()` usa `inward = -pelvis.y`, sensores em `-0.065/-0.135` frequentemente tocam `thigh_l/r` ou ficam fora de `ZONE_RADIUS * 1.45` quando o ragdoll cede na coluna/pelve.
  - Divergência entre `_posed()` (que só vale para `id == "oral"`), `_auto_insertion()` e `State.PRESENTED`.

### Implementação planejada
1. **Exatamente 3 modos canônicos da peça** (sem subvariações paralelas):
   - `oral` — boca (referência já funcional).
   - `vaginal` — vagina/pelve.
   - `chest` — rente/entre os peitos (*titjob*).
2. **Botão "Apresentar" unificado:**
   - `cycle_present()` alterna ciclicamente entre as **3** opções (`oral` → `vaginal` → `chest` → `oral`), mantendo enquadramento/ancoragem consistentes (sem quebra brusca entre modo "preso na tela" vs. "flutuando solto").
3. **Ativação automática por estação (`sex_positions.gd`):**
   - Toda posição já deve começar com uma das 3 posições da peça ativa e alinhada desde o primeiro quadro estabilizado:
     - `oral`, `low_front` → **`oral`**
     - `rear`, `chair`, `prone`, `stand_lean` → **`vaginal`**
     - `chest_close`, `surface` → **`chest`**
4. **Geometria correta de contato para `chest` (titjob) e `vaginal`:**
   - **`chest`:** definir zona linear ao longo do eixo do esterno (`chest.y`) centrada entre `anchor("breast_l")` e `anchor("breast_r")`, com largura lateral entre os dois seios, ativação contínua de `CHEST_MORPHS` (`chest_press` / `Breast fix`) para comprimir os seios ao redor da haste e movimento longitudinal no canal (sem exigir penetração no tórax em `-chest.z`). Incluir `"chest"`/`"breast"` em `_zone_matches()` e `_real_contact()`.
   - **`vaginal`:** validar âncora vaginal em `core.skin` para todas as poses (`rear`, `chair`, `prone`, `stand_lean`), ajustar janela de captura/raio de entrada sem conflito com sensores de coxa e alinhar a orientação do vetor `inward` para entrada traseira e frontal.


---

## 3. Estabilidade estrutural do ragdoll e posição Traseira / Nádegas (`rear`)

### Diagnóstico no código atual
- **`rear` (`gameplay.gd:505-520`, `sex_positions.gd:18`):**
  - Pede `base: 3` (`Inclinação`), onde `adjust_reference()` soma `lumbar +17°+15° = +32°` e `chest +12°+24° = +36°`, ultrapassando os limites do perfil (`buburosto.tres`: `lumbar_limit=(26,24,18)`, `chest_limit=(29,32,22)`).
  - `buburosto_muscles.tres` tem `joint_axes_degrees` **vazio (`{}`)** e `max_torque` reduzido (`pelvis=113`, `lumbar/chest=79`, `thigh=105`), fazendo o torque de `active_body.drive()` saturar e o `Generic6DOFJoint3D` em `make_joint()` trabalhar fora do eixo anatômico do compositor.
- **Recuperação de queda disparando dentro de estações (`gameplay.gd:333-380`):**
  - `observe_recovery()` ativa `Recovery` (`state=4`, força reduzida para `0.90 * recovery_phase` e flexão de queda) sempre que `up < 0.52` ou `height < 0.56` em `base in [0, 3, 4]`. Quando a personagem inclina para `rear` ou `stand_lean`, o detector interpreta a pose como queda e derruba a personagem.
- **Corte brusco de suporte em `active_body.drive()` (`active_body.gd:263`):**
  - `factor = minf(1., support_capacity / maxf(reaction.length(), 0.0001))` escala todas as forças lineares pela soma de capacidade dos segmentos em `active_support`. Qualquer perda momentânea de contato de um pé reduz bruscamente a sustentação e colapsa o corpo.
- **Incompatibilidades específicas nas demais poses:**
  - `chair`: `place_pose_support()` (`gameplay.gd:205`) orienta o banco usando `sk.global_basis.z` (eixo do esqueleto de referência, não o físico da BUBUROSTO) e `_raise_before_chair()` (`219-232`) alterna `base 0 ↔ 1` disparando `Recovery`.
  - `prone` / `surface`: `fit_floor_reference()` (`462-491`) injeta ondas senoidais de `clearance` (`0.42` / `0.58 * leg`) sem apoio físico real sob o quadril ou mesa.
  - `stand_lean` / `chest_close` / `low_front`: pés estreitos sem alargamento de base nem compensação suficiente do `COM` sobre `support_outline`.

### Plano estrutural de correção
1. **Auditar e calibrar referencial das juntas (`buburosto.tres` / `buburosto_muscles.tres`):**
   - Medir diferença entre os frames locais das juntas `Generic6DOFJoint3D` em `active_body.make_joint()` e o `pose_reference.gd`, populando `joint_axes_degrees` onde necessário e harmonizando limites de coluna/quadril para inclinação profunda sem bater no batente.
2. **Blindar poses intencionais contra falso disparo de `Recovery`:**
   - Em `positions.active()` (ou com limiar específico por posição em `observe_recovery`), não acionar estado `4` quando a inclinação/altura faz parte da estação solicitada.
3. **Suavizar perda de contato e melhorar apoio em `active_body.drive()`:**
   - Aplicar histerese/amortecimento em `support_capacity` (evitar corte instantâneo para 0% em micro-saltos dos pés).
   - Corrigir `place_pose_support("chair")` para usar o referencial físico (`core.skin` / `_model_basis()`).
   - Revisar a cinemática de `rear` (afastamento leve dos pés para ampliar `support_outline`, flexão real de quadril + leve inclinação de tronco em equilíbrio de `COM`) e a transição de `prone`/`surface` para eliminar oscilações.

---

## 4. Ritmo realista da satisfação até o clímax

### Diagnóstico no código atual
- `adult_interaction.gd` (`49-51`, `1334-1342`):
  - `RATE_BASE = 5.0`, `RATE_DEPTH = 26.0`, `DECAY = 7.0`, multiplicados por `×1.15` (oral), `×1.25` (zona da posição) e `×clamp(0.55 + speed*6.0, 0.55, 1.7)`.
  - Resultado atual: até **75,7 %/s**, atingindo o pico de 0 a 100% em apenas **1,3 a 3 segundos**.

### Implementação planejada
1. **Curva temporal realista (meta: ~25–45 s de estímulo consistente):**
   - Reduzir `RATE_BASE` e `RATE_DEPTH` drasticamente (ex.: faixa efetiva entre `1.2 %/s` e `4.0 %/s` conforme profundidade e cadência) e introduzir progressão não-linear (aquecimento gradual abaixo de 35%, resposta crescente entre 40–85% e aceleração final próxima do pico).
   - Reduzir `DECAY` (ex.: `1.5–2.2 %/s` fora de contato e ainda menor durante pausas curtas ou troca de modo em `Apresentar`) para manter a tensão acumulada.
2. **Acoplar feedback progressivo:**
   - Sincronizar respiração (`_breathing`), rubor (`blush`), tremor muscular sutil pré-clímax e aumento gradual da ereção (`ERECTION_MIN`→`ERECTION_MAX`) com o novo ritmo mais longo.
   - Atualizar expectativas de tempo em `tests/adult_oral_climax_test.gd` (e workflows) após calibrar as constantes finais.

---

## 5. Efeito visual de peça molhada após penetração

### Diagnóstico no código atual
- `assets/dih.glb` usa o material `DihSkin` (`dih_albedo` + `dih_roughness` assados) instanciado dentro de `form` (`adult_interaction.gd:429-433`).
- Hoje existe apenas o emissor de fios de saliva (`_build_saliva` / `_saliva_step`, linhas 295–325 e 1768–1785, ligado somente quando `zone_mode == "oral"` e `speed > 0.035`) e as gotas estáticas de sêmen (`_cum_burst`, linhas 492–564). **A superfície da peça permanece completamente seca** após penetração oral, vaginal ou entre os seios.

### Implementação planejada (compatível com GL Compatibility / Galaxy S25)
1. **Estado persistente de umidade (`wetness` 0.0 → 1.0 e `wet_depth` em metros) em `adult_interaction.gd`:**
   - Acumular `wetness` proporcionalmente à profundidade e ao tempo dentro de `_real_contact` (subindo mais rápido em `oral` e `vaginal`, e de forma suave em `chest` após movimento/saliva ou pós-ejaculação).
   - Rastrear o **alcance máximo penetrado ao longo do eixo Z da peça** (`wet_depth`), para que apenas a porção realmente penetrada (glande + trecho da haste até `wet_depth`) fique molhada/brilhante, preservando a base seca em penetrações rasas.
   - Decair lentamente fora de contato (secagem gradual em ~25–45 s; zera ao desativar `Adulto`).
2. **Material/Shader leve sobre `DihSkin`:**
   - Ao instanciar `dih.glb` em `_build_mesh()`, localizar os `MeshInstance3D` em `form`, extrair `dih_albedo` e `dih_roughness` de `DihSkin` e aplicar material dinâmico leve:
     - **Opção A (`StandardMaterial3D` duplicado):** ativar `clearcoat_enabled = true`, modulando `clearcoat` (`0.0 → 0.85`), `clearcoat_roughness` (`0.35 → 0.06`), redução de `roughness` base e leve escurecimento/saturação úmida — custo quase nulo no `gl_compatibility`.
     - **Opção B (Shader leve em espaço local usando `VERTEX.z`):** compara a coordenada local da haste (`0` na base a `-0.146` na ponta) com `wet_depth` + ruído suave de escorrimento para aplicar especular/clearcoat apenas do ponto penetrado até a glande.
3. **Sinais complementares na retirada:**
   - Após penetração (`wetness > 0.4`), manter brilho úmido persistente na glande/haste e, durante retirada lenta em `oral`/`vaginal`, emitir fios/gotículas curtas usando o mesmo estilo leve de `Saliva`.



---

## 6. Melhorias adicionais investigadas para elevar o realismo

Auditoria cruzada em `adult_interaction.gd`, `buburosto_vitality.gd`, `procedural_hands.gd`, `hip_contact.gd`, `observation.gd`, `gameplay.gd`, `refine_buburosto.gd` e `buburosto_oral.gd` (mantendo fidelidade à arquitetura de [ARCHITECTURE.md](ARCHITECTURE.md) e aos critérios de [GUIDELINE.md](GUIDELINE.md)):

### 6.1 Resposta de tecido mole, lábios e pressão na BUBUROSTO
- **`hip_contact.gd` (`18`) ainda usa coordenadas da Rosé (`Vector3(0.084*sign, 0.925, -0.133)`):**
  - Conferir a região de `contact_left` / `contact_right` na malha física da BUBUROSTO (`Corpo` / `Quadril`) para que a mola amortecida de afundamento (`230*(target-weight) - 18*vel`) responda de verdade ao toque e na posição `rear`.
- **Inércia secundária de seios e quadril (`adult_interaction.gd:1755-1765`, `_chest_jiggle`):**
  - Hoje `_chest_jiggle()` só é alimentado quando `zone_mode == "oral" and contact == "oral"`. Estender o envelope amortecido (para continuar oscilando ~0,3–0,6 s após parar o movimento, conforme [GUIDELINE.md](GUIDELINE.md)) para **`chest` (titjob)** e **impactos de `vaginal` (`rear`, `prone`, `chair`)**, ligado à velocidade da haste e do osso `pelvis`/`chest`.
- **Selo labial na `oral`:**
  - `buburosto_oral.gd` já constrói cavidade interna + queda de mandíbula (`Mouth_Open01`), mas falta micro-variação de protrusão/sucção labial durante `suck_phase` (investigar se há morphs auxiliares em `buburosto_face_morphs.bin` compatíveis com `Rosto`).

### 6.2 Olhar ativo durante contato e apresentação (`EyeBone_L_A01` / `EyeBone_R_A01`)
- **Onde está hoje:**
  - `buburosto_vitality.gd` (`72-80`) compõe o giro ocular sobre o repouso importado (`eye_rest[bone] * spin`), mas `resting()` (`12-24`) desliga totalmente o olhar assim que qualquer posição, contato ou apresentação entra.
- **Melhoria planejada:**
  - Reutilizar a mesma composição segura sobre `eye_rest` (nunca substituir por identidade!) dentro da interação adulta para:
    - Acompanhar a ponta da peça quando próxima em `present("oral")` / `present("chest")`.
    - Alternar olhares breves para a câmera (contato visual em `oral` e por cima do ombro em `rear`) e leve elevação ocular (`Eye_WUp` + olhar para cima) perto do clímax.

### 6.3 Coerência física em `observation.gd`, pele suada/corada e mãos visuais
- **`observation.gd` (`93, 100-101`):**
  - `rest()` ainda lê `game.sk` (esqueleto numérico de referência) em vez de `core.skin`; migrar para `core.skin` elimina pequenos puxões fora de alinhamento em modo livre.
- **Micro-brilho térmico / suor leve na pele (`refine_buburosto.gd` + `adult_interaction.gd`):**
  - `Corpo` (`roughness = 0.55`, `metallic_specular = 0.36`) e `Rosto` (`0.52`, `0.42`) podem reduzir discretamente a `roughness` (ex.: `0.55 → 0.42` em satisfação alta) combinada ao `blush`, dando leitura orgânica de calor/transpiração no GL Compatibility sem shaders pesados de SSS.
- **Mãos do jogador (`procedural_hands.gd`):**
  - Ajustar curvatura/palma quando segurando os seios (`chest`) e transição entre `ATTACHED` e `DETACHED` para os dedos envolverem a haste/seios em vez de usar ponto fixo genérico.

### 6.4 Feedback tátil (háptica) no Galaxy S25
- **`gameplay.gd` (`1235-1237`):**
  - `pulse_haptic()` (`Input.vibrate_handheld(12)`) hoje só dispara no início de toques no corpo. Estender para pulsos sutis (respeitando `haptics_enabled`) no **encaixe inicial da penetração**, **batida de fundo em cadência alta** e **pulsos rítmicos na ejaculação**.

---

## 7. Ordem recomendada de execução (próxima etapa)

1. **Estabilização estrutural do ragdoll e `rear` (seção 3):** calibrar `joint_axes_degrees`/limites da BUBUROSTO, blindar `observe_recovery()` nas estações, suavizar `support_capacity` em `active_body.drive()` e corrigir `place_pose_support("chair")`.
2. **Ancoragem ao quadril + unificação dos 3 modos (`oral`, `vaginal`, `chest`) e "Apresentar" (seções 1 e 2):** descolar a peça da lente, fazer `cycle_present()` alternar os 3 modos, garantir inicialização direta por estação e corrigir geometria de `chest` (titjob) e `vaginal`.
3. **Ritmo realista de clímax e peça molhada pós-penetração (seções 4 e 5):** recalibrar curva de satisfação para ~25–45 s e implementar `wetness` / `wet_depth` no material `DihSkin`.
4. **Camada de realismo fino e validação (seção 6 + suítes/aparelho):** estender jiggle pós-movimento, olhar ativo com `eye_rest`, `observation.rest` em `core.skin`, micro-háptica e validar no PC (GL Compatibility) e Samsung Galaxy S25.
