# Validação do fix da `ride` — `12a75ce` (Fidelidade V30)

**Commit validado:** `12a75ce` ("Fix ride engagement: connect piece to male pelvis and aim at vaginal anchor"), pai `c1e5cd9`, remoto `rose/menu-v2` confirmado por `git ls-remote` (2026-12-10 ~12:00). **Só `DynamicInteraction/game/poses/hibana_ride.gd` mudou** (14+/2−): `MALE_BASE_POSE["DEF-spine"]` +214 mm Y / +101 mm X; `PENIS_BASE_POSE["root"]` re-mirado 59,4°. `BASE_POSE`/`CHANNELS` dela intocados.

**Método:** worktree limpa detached em `phase-2-2/scratch/ride-fix-val/wt` (HEAD `12a75ce`, árvore rastreada limpa), import Godot 4.7.2 próprio, sondas do agente do fix re-rodadas sem alteração (só `OUT_DIR` → `scratch/ride-fix-val/renders`), processo congelado, `_time` exato por fase (0,6 Hz). Referências de regressão re-medidas no mesmo HEAD: `amazon` e `boner`. Renders novos: `val_ride_*` (14), `val_amazon_*` (14), `val_boner_boner_t{0,9}`. Logs: `scratch/ride-fix-val/logs/`.

## 1. Vereditos por critério

| Critério | Veredito | Números (re-medidos neste HEAD, GLB novo) |
|---|---|---|
| **Engajamento (números)** | **PASS** | Base→pelve dele **0,0 mm** (antes 279,1); lateral âncora→eixo **33,8 / 0,0 / 31,9 / 1,2 mm** (ph 0 / 0,25 / 0,5 / 0,75); ponta da malha além da âncora (axial) **35,2 / 80,5 / 126,6 / 81,7 mm**; haste DENTRO do volume da pele dela de along **~134 → ~222 mm (~88 mm**, interpolação do teste dentro/fora; o fix alegou ~75 mm — conservador, mesma ordem); `Bone.001` DENTRO (−22,5 mm); engajamento **não cai em nenhuma fase** (overshoot axial mínimo 35,2 mm) — V-VAL-17 **não** se reproduz na `ride` pós-fix |
| **Escala ("murcha")** | **PASS** | Haste root→`Bone.001` na `ride` **150,4 mm** vs `boner` ereto (t9) **147,4 mm** (t0 104,2 mm). A peça já estava ereta; "murcha" era orientação, não escala — confirmado. Pré-fix a peça era horizontal, fora dela em todas as fases (ride_t0.log) |
| **Enquadramento** | **PASS** | Main/side/front/rear **idênticos** pré/pós-fix (comparado `ridefix_ride*` vs `val_ride*`). A cabeça dele subir +214 mm **não piora** o enquadramento: na main/side_on ela continua escondida atrás dela; na rear_off/motion a massa branca ao lado da cabeça dela é a mesma pré/pós-fix. O casal descentralizado à direita é pré-existente (câmera com alvo fixo na origem), não do fix |
| **Pose dela inalterada** | **PASS** | Pelve dela (0,008; 0,428), cabeça (−0,451; 0,780) — idênticos ao alegado e ao pré-fix, em t0 e nas 4 fases |
| **Regressões** | **PASS (nenhuma)** | `amazon` reproduz exatamente: base→pelve 87,7 mm, ponta along 313,6 mm, meshtip 15,7 mm da pele. `boner` reproduz exatamente: 104,2 → 147,4 mm. Só `hibana_ride.gd` mudou, então nenhuma outra pose pode ter sido tocada |
| **Engajamento (visual)** | **PARCIAL — defeito residual V-VAL-24** | A haste sobe vertical do quadril dele e entra nela (close_side/low34: base/bolas assentadas nele, haste some na pelve dela — transformação total vs o pré-fix, onde a glande rosa pendia horizontal no ar). **Mas a glande continua visível fora da pele dela**, por cima da fenda, em close_side, close_low34, motion_side e front_off — ver §2 |

## 2. O resíduo honesto (V-VAL-24, novo)

**A ponta da malha (glande) está 111,7 mm da pele dela, fora do volume, visível na fenda por trás e de lado — CONFIRMADO neste HEAD.**

- `ride_inside` (GLB novo): meshtip `(0.120516, 0.431084, −0.017583)`, pele mais próxima 111,7 mm, sinal **+36,7 mm → FORA**. Estações no eixo: along 0–120 FORA (+43,9 / +36,5 / +19,1 / +16,7 mm), along 150/180/210 DENTRO (−19,3 / −44,9 / −58,8 mm), along 236 FORA (+70,3 mm). Ou seja: o meio da haste está dentro, as duas pontas estão fora — a base (fora, assentada nele, correto) e a glande (fora, visível, defeito).
- **Comparação com a `amazon` aceita** (mesmo HEAD, mesmo teste): meshtip 15,7 mm da pele, sinal +11,0 mm FORA — também fora, mas **7× mais perto**; no close da `amazon` a glande não aparece (a haste some nela); no close da `ride` a glande rosa aparece por cima da fenda. O padrão visual da `amazon` é o alvo; a `ride` não o atinge.
- **Causa medida (não especulada):** a glande está **53,1 mm lateral ao eixo** base→`Bone.001` — a haste tem uma dobra ("dobra da haste" da fonte) que curva a ponta para fora do eixo. A direção do canal (âncora→`DEF-spine` dela) faz **63,5°** com a direção da mira (solve2.log). E o número "ponta além da âncora" do fix é **só axial**: a distância 3D real ponta→âncora é **88,2 mm (ph 0) a 132,3 mm (ph 0,5)** — a ponta passa *ao lado* da âncora, por cima, não *através* dela. Com a pele fechada (V-VAL-16, sem canal), a ponta não tem para onde ir senão sair.
- **Rota de melhoria:** (1) endireitar a dobra da haste na `ride` (tweak bones) para a glande seguir a direção do canal (âncora→`DEF-spine`), não só mirar a âncora; (2) o fix estrutural é o V-VAL-16 (canal — desenho + rig), que daria à ponta um volume para ocupar; (3) alternativa curta: encurtar o overshoot axial para a ponta ficar sob a pele (mas isso trocaria "ponta visível" por "ponta curta demais" — medir contra a `amazon`, 15,7 mm).

## 3. V30 ato 2 (§2.30.4) — comparação

Ato 2: vaginal por trás, ângulo lateral, **0,62 Hz**, peça engajada em vaivém lento, sem fluido. A `ride` usa 0,6 Hz (regime do .blend) — ritmo compatível. O engajamento contínuo no ciclo (overshoot axial nunca < 35,2 mm) bate o "peça fica engajada durante o ciclo". O que **não** bate: no V30 a peça some nela e reaparece; aqui a glande fica visível por cima da fenda o ciclo inteiro (V-VAL-24). Enquadramento: o ato 2 é médio-fechado 3/4 traseiro com nádegas + peça no quadro; a main da `ride` enquadra o par inteiro de longe, peça pouco legível — pré-existente, fora do escopo deste fix.

## 4. Defeitos pré-existentes confirmados (não causados pelo fix, não piorados)

- **V-VAL-12** (masculino emaranhado): persiste — rear_off/front_off/motion mostram os dois corpos difíceis de separar; as pernas dele como fitas. Idêntico pré/pós-fix.
- **V-VAL-14** (rosto barbado): a massa branca da cabeça dele ao lado da cabeça dela é a mesma pré/pós-fix; barba não discernível nestes renders (resolução), sem piora.
- **V-VAL-11 no `boner`**: base→pelve 245,2 mm (t9) — intacto, fora do escopo (o fix foi só `ride`).
- **V-VAL-16** (sem abertura vaginal/anal): é a causa estrutural do V-VAL-24.
- **V-VAL-19/21/22/23** (salto num pé, bunda, pele, cabelo): nada mudou nestes renders; fora do escopo.

## 5. Discrepâncias menores encontradas (regra 2026-12-09 21:59 — documentadas)

1. **A sonda `ride_probe.gd` imprime "vs anchor dist" errado para a ponta da malha**: o valor é a distância *da base* à ponta (242,4 mm), não da âncora — rótulo enganoso; os números corretos (axial-vs-anchor 35,2–126,6) estão no `solve2.log` do fix e foram re-medidos aqui. Não afeta o veredito, mas a próxima sonda deve corrigir o rótulo.
2. **"~75 mm de haste dentro"**: a interpolação do teste dentro/fora dá **~88 mm** (134→222 mm). Diferença de ~13 mm, mesma ordem — o fix foi conservador, não errado.
3. **GLB novo (`c1e5cd9`) não mudou nada mensurável na `ride`**: ossos idênticos ao run pós-fix com GLB antigo até 0,1 mm; sinais dentro/fora diferem ≤ 4 mm (normais da pele mudaram com cabelo/seios). O delta do GLB não toca a zona de contato.
4. **Untracked no worktree após o import**: `.godot/` + `assets/hibana_emit_eye_white_002.png` (+ `.import`) — gerados pelo import do Godot, fora da árvore rastreada; o commit `12a75ce` em si está intacto.

## 6. O que aprendi

- **Overshoot axial não é engajamento.** A ponta pode estar 126,6 mm "além" da âncora no eixo e ainda 111,7 mm da pele: a dobra da haste tira a glande do eixo (53,1 mm lateral). A partir de agora, validar engajamento exige os três números juntos: axial-vs-âncora, distância 3D ponta→âncora e o teste dentro/fora por estação. O relatório do fix tinha os dois primeiros no `solve2.log` e o terceiro no `inside_ride.log`, mas o veredito juntou-os como se fossem um só.
- **O close certo para julgar a `ride` é o lateral baixo (close_side / close_low34), não o traseiro**: o close_rear do probe mira o meio base–âncora e enche o quadro com a perna dele. O próximo ciclo de validação deve mirar a glande (ponta da malha) no close traseiro.
- **Re-renderizar com GLB novo é obrigatório mas barato de provar**: os números de osso não mudam (o GLB novo só mexe cabelo/seios); a prova real do GLB novo está nos renders de aparência, não nas sondas de contato.
- **Custo de uma worktree limpa**: checkout ~6 min + import Godot ~19 min neste VM — orçar ~25 min antes da primeira sonda.

## 7. Fica

- `12a75ce` **corrige o defeito relatado pelo Lucas** (peça fora + "murcha"): a peça agora sobe vertical, conectada a ele, engajada nela o ciclo inteiro, com escala ereta. É uma melhora grande e visível.
- **Não é PASS completo**: a glande visível fora da pele (V-VAL-24) impede dizer "a peça está dentro dela" sem ressalva. O próximo passo é a dobra da haste (clipping/anatomia) e/ou o canal (V-VAL-16).
- Validação no S25 pendente (regra permanente: headless não é aprovação no aparelho).
