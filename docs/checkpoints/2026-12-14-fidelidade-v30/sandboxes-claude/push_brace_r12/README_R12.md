# Rodada R12 — grip auditável na mão + reteste da descarga com sinal sondado

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. As tabelas saem do runner.

## Comando

Feche o editor e qualquer outra instância do Godot (a CPU só é medida com 1 processo).

```bash
godot --headless --fixed-fps 240 --path . res://bench/r12.tscn -- --load_k=3118
```

Saídas: `results/r12_240hz.md`, `results/r12_240hz.csv` e `results/r12_240hz_series.json`.

## O que a pesquisa mudou no desenho

- **Ruptura no estilo `breakForce`.** Em Unity, a junta rompe quando a força de reação passa do
  `breakForce`, e depois disso é removida. A comparação é feita a cada passo de física. O grip do
  R12 segue a mesma semântica: **ruptura permanente** quando a força exigida passa do limite
  declarado.
- **Grip em jogos é uma restrição entre a mão física e o objeto** (Human: Fall Flat, Saints &
  Sinners). Uma restrição do motor, porém, não serve de juiz aqui:
  - o `PinJoint3D` do Godot só tem `impulse_clamp` (teto de impulso), sem evento de ruptura e sem
    leitura da força de reação;
  - ele prende os três eixos, inclusive o normal, e aí a mão poderia **puxar** a carga.

  **Decisão:** o grip é implementado em script, só **tangencial** (y, z), entre a ponta da mão e o
  ponto de pega na face. Assim, a força aplicada é conhecida exatamente a cada passo e pode ser
  auditada.

## Grip: mecânica

1. **Engate:** na primeira vez, após t_settle, em que a normal da mão passa de 5 N. O ponto de pega é
   a posição (y, z) da ponta da mão nesse instante.
2. **Força exigida:** `F = −k·(p − p0) − c·v_tip`, só em (y, z). A força é aplicada na mão, no ponto
   da ponta (gera torque no antebraço), e a reação é aplicada na carga, que é travada em y/z.
3. **Só age com contato:** sem normal na mão (Fn ≤ 1 N), não há força. Depois de 24 passos
   seguidos sem contato, a pega **solta**, sem reengate. Isso é registrado à parte da ruptura.
4. **Ruptura:** se |F exigida| > limite declarado, a pega rompe de vez (força zero a partir daí).
   O relatório registra o instante, o deslocamento da carga no momento e a força exigida.
5. **Juiz (auditoria por passo):** a força aplicada num passo é comparada com o limite recalculado
   com a Fn medida **nesse mesmo passo**. Uma violação invalida a linha.
   - Nos modos de limite fixo (G1 e G2), a auditoria é satisfeita por construção (a força nunca é
     aplicada acima do limite), e isso fica declarado.
   - No modo proporcional a Fn (G3), a auditoria é **real**: o limite usado na decisão vem da Fn do
     passo anterior, e o juiz confere com a Fn do mesmo passo.

## Limites declarados ANTES de rodar (com justificativa)

Base medida (R10, R0): a normal por mão no pico do empurrão foi de **~40–51 N**. A tangencial no
limite do atrito, aos 60 s, foi de **~33 N** na mão que escorregava.

| Caso | Modo | Limite | k (N/m) | c (N·s/m) | Justificativa |
|---|---|---|---|---|---|
| G1 | fixo | **50 N por mão** | 10 000 | 150 | Igual à maior normal medida por mão (51 N): uma pega "tão forte quanto o próprio empurrão". Fica acima da tangencial que já escorregava (33 N), com pouca folga. Testa se uma pega modesta basta |
| G2 | fixo | **150 N por mão** | 40 000 | 400 | ~3× a normal: pega firme, como mão fechada numa alça. Testa o teto do mecanismo sem ser um pino |
| G3 | proporcional | **1,0 × Fn medida** (piso 0, teto 150 N) | 20 000 | 300 | Aderência que escala com a força com que a mão aperta a face. Somada ao atrito do material (μ = 1), equivale a até ~2× Fn de capacidade tangencial. É premissa declarada, não Coulomb do material |

## Descarga tangencial com sinal sondado (C_rev1, C_rev05)

- **A sondagem é feita no próprio caso,** não herdada dos pés. A força da carga **sobre** a mão aponta
  para −X. Se a média do impulso normal relatado (com sinal) for negativa, o relato é a força sobre a
  mão (sinal +1); se for positiva, é a força sobre a carga (sinal −1).
- O mesmo vetor de impulso carrega a parte tangencial. Por isso, o sinal sondado na normal vale
  também para ela.
- A sondagem fecha após 240 passos com contato (1 s). Até lá, a descarga fica **inativa**.
- A convenção pode diferir entre pares de contato (pé-chão contra mão-carga), conforme a ordem
  interna dos corpos no par. Esse é o motivo de não herdar o sinal dos pés.
- Ganhos: 1,0 e 0,5.

## Casos (60 s desde o início do empurrão; Z4, solver 16)

R0 (referência) · G1 · G2 · G3 · C_rev1 · C_rev05 · H_PIN (teto contrafactual) · K0 (controle, 6 s).

**Só se houver aprovado** (critério completo e grip válido): sensibilidade a load_k ±10% em 60 s,
com erro de modelo e com modelo perfeito. Depois, 3 repetições para a CPU, **só com 1 processo**.

## Regras de decisão (escritas antes de rodar)

1. **Mecanismo das mãos FECHADO**, quando todas estas condições valem:
   - deslocamento médio nos últimos 10 s ≥ 0,030 m;
   - escorregamento da mão < 10 mm (5 → 60 s);
   - util da mão < 0,8 aos 60 s (atrito do material; a força do grip é reportada à parte);
   - as duas mãos em contato aos 60 s;
   - sem jitter ou explosão;
   - grip válido.
2. **Grip válido:** zero violações na auditoria por passo. Qualquer violação invalida a linha, mesmo
   que o deslocamento passe. A ruptura não é violação: é registrada, com o deslocamento depois dela.
3. **Parcial:** queda entre 5 e 60 s reduzida em pelo menos 50% contra R0. **Morto:** redução abaixo
   de 20%.
4. **Critério completo:** reportado em todas as linhas, sem afrouxar. Com os pés ainda deslizando,
   as linhas devem reprovar por eles. Isso não invalida o veredito do mecanismo das mãos.
5. **C_rev:**
   - se a sondagem der −1 e a descarga fechar o mecanismo, a hipótese (c) estava morta só por
     convenção;
   - se a sondagem der +1 (o mesmo sinal do R11, que gerou o padrão invertido), ou não fechar, a
     convenção fica **inconclusiva por sondagem**, e (c) sai do projeto;
   - se a sondagem der −1 e mesmo assim repetir o padrão invertido (pior que R0), a mesma conclusão:
     inconclusiva, e (c) sai.
6. **K0** precisa reproduzir solver 16, 0,0132 m e 24,5 mm. **R0** precisa reproduzir a queda de
   12,25 mm do R10/R11.

## Hipóteses eliminadas até aqui e o que sobrou

| Rodada | Eliminado | Por quê (medido) |
|---|---|---|
| R11 | (a) braço no referencial do mundo | Queda reduzida em só 10% |
| R11 | (d) palma plana | Piorou (a mão subiu 248 mm) |
| R11 | (e) atrito da mão 1,5 | Não mudou nada |
| R11 | (b) IK da mão | Só "parcial", e à custa de não empurrar (0,0167 m aos 5 s) |
| R11 | (c) descarga | **Inconclusiva por convenção**: refeita aqui com sondagem |
| R9 | Âncora nos pés | Inválida ou sem efeito no deslocamento |

**Ainda em aberto:** o grip (este R12), a descarga com sinal sondado (este R12) e, à parte, o
deslizamento dos pés.

## Armadilhas

- **`impulse_clamp` não é ruptura.** Ele limita o impulso por passo, mas a junta continua existindo, e
  não há como auditar a força. Por isso não foi usado.
- **Grip que puxa:** prender a normal transformaria o grip num pino (como o H_PIN). O grip é só
  tangencial e só age com contato.
- **Atraso de um passo no modo proporcional (G3):** o limite usa a Fn anterior. Quem decide é o juiz
  do mesmo passo.
- **Grip forte demais em restrição estática gera estiramento**, relato comum em active ragdolls que
  agarram geometria estática. A mola tangencial (sem restrição rígida) e o limite evitam isso. Em
  troca, a pega pode romper, e isso fica registrado.
- **Convenção de sinal por par de contato:** daí a sondagem no próprio caso.

## Fontes

- Unity — `Joint.OnJointBreak` / `breakForce` (força acima do breakForce rompe a junta; depois ela é
  removida). https://docs.unity3d.com/500/Documentation/ScriptReference/Joint.OnJointBreak.html
- Unity — `Joint2D.breakForce` (a cada atualização de física, compara com a força de reação; infinito
  = inquebrável). https://docs.unity3d.com/2017.1/Documentation/ScriptReference/Joint2D-breakForce.html
- C4 Engine — `JointObject::SetBreakingForce` (força de ruptura explícita; valor inicial 0 faz a
  junta se desfazer no primeiro passo). https://c4engine.com/docs/PhysicsMgr/JointObject_SetBreakingForce.html
- Godot — `PinJoint3D` (`params/impulse_clamp`: teto de impulso, sem ruptura).
  https://docs.godotengine.org/cs/4.x/classes/class_pinjoint3d.html
- Skydance / Unreal — *Saints & Sinners* (grip modelado como restrição física entre a mão física e o
  objeto). https://www.unrealengine.com/tech-blog/skydance-interactive-shows-how-it-injected-vr-physicality-and-melee-combat-in-the-walking-dead-saints-sinners
- Fórum Unreal — active ragdoll que agarra malha estática e "estica" (armadilha).
  https://forums.unrealengine.com/t/when-i-grab-onto-static-meshes-with-my-active-ragdoll-the-ragdoll-stretches-and-glitches-out-i-am-aiming-for-a-system-like-the-one-in-human-fall-flat-dynamic-meshes-work-well-other-than-when-they-have-collision-enabled/1963596
- 80.lv — grab estilo Human: Fall Flat em UE5 (o jogo simula o corpo inteiro; agarrar uma parede e
  andar faz o personagem todo virar ragdoll). https://80.lv/articles/goofy-ue5-grab-system-that-stretches-arms
- Fórum Godot — manipulação de objetos estilo HL2 (lógica em `_integrate_forces`; armadilhas de
  `max_force` em mola de junta). https://forum.godotengine.org/t/hl2-amnesia-style-physics-object-manipulation/133886
