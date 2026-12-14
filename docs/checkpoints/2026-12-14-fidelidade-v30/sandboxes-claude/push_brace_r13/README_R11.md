# Rodada R11 — mecanismo das mãos, uma hipótese por vez, em 60 s

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. As tabelas saem do runner.

## Comando

```bash
godot --headless --fixed-fps 240 --path . res://bench/r11.tscn -- --load_k=3118
```

Saídas: `results/r11_240hz.md` e `results/r11_240hz_series.json`.

## Ponto de partida (R10, medido)

- A queda do deslocamento (de 0,030 m a ~0,018 m) vem das mãos escorregando na face da carga, com
  o atrito no limite (util de 0,77 a 1,00). Com as mãos presas, a queda cai a 1%.
- **Mecanismo, com base nas seções 4 e 5:**
  - a inclinação do tronco muda só ~1,7° (de −1,4° para +0,3°) entre 5 e 60 s;
  - o erro sagital do ombro do lado que escorrega cresce de −3,4° para −13° (P_Z4) e −17° (S64), e
    o do cotovelo, de −2° para −7 a −10°;
  - com as mãos presas, esses erros ficam em ~0,5°.

  O braço gira para cima contra o alvo, e a inclinação do tronco explica só uma fração disso. A
  hipótese (a) deve render pouco. As hipóteses que atacam a direção da força na mão (b, c) ou a
  geometria do contato (d) são as candidatas mais fortes. **Isso é previsão, não resultado.**

## Casos (Z4, solver 16, 60 s, uma mudança por caso)

| id | Hipótese | O que muda |
|---|---|---|
| R0 | referência | = P_Z4 do R10 (regressão) |
| A | (a) braço no referencial do mundo | o alvo do ombro compensa a orientação **real** do tronco (braço horizontal no mundo) |
| B | (b) IK do braço | IK de 2 elos (cotovelo para baixo) mirando a face da carga na altura em que a mão estava no início do empurrão |
| C1, C2 | (c) descarga tangencial | força virtual na mão (JT, interna, base no tronco) = ganho × atrito medido na mão, filtrado em 50 ms; ganho 0,5 e 1,0 |
| D | (d) palma plana | 4 esferas de 10 mm na ponta do antebraço, tocando a face antes da ponta arredondada; massa, CoM e inércia inalterados |
| E | (e) atrito da mão 1,5 rough | **premissa física declarada** (μ da mão maior), não correção de controle |
| K0 | controle | baseline padrão, 6 s |

## Regras de decisão (escritas antes de rodar)

1. **Mecanismo das mãos FECHADO**, quando todas estas condições valem:
   - deslocamento médio nos últimos 10 s ≥ 0,030 m;
   - escorregamento máximo da mão entre 5 e 60 s < 10 mm;
   - util da mão aos 60 s < 0,8, nos dois lados;
   - as duas mãos em contato aos 60 s (Fn > 1 N);
   - sem jitter e sem explosão.
2. **Parcial:** queda entre 5 e 60 s reduzida em pelo menos 50% contra R0, sem cumprir a regra 1.
   **Morto:** redução abaixo de 20%. Entre 20% e 50%: inconclusivo.
3. **O critério completo** (incluindo deslizamento dos pés ≤ 5 mm) é reportado em todas as linhas, sem
   afrouxar. Os pés são um problema separado, então as linhas devem reprovar por eles. Se alguma
   passar no critério completo, isso é destacado.
4. **Se só a E fechar,** o resultado é registrado como dependente da premissa física (μ = 1,5), não
   como correção de mecanismo.
5. **Se nenhuma hipótese de (a) a (d) fechar,** o grip auditável entra no R12 como hipótese seguinte,
   declarada, conforme combinado.
6. **K0** precisa reproduzir solver 16, 0,0132 m e 24,5 mm. **R0** precisa reproduzir o P_Z4 do R10
   (queda de 12,25 mm).

## Premissas e armadilhas

- **Convenção do impulso na mão (C):** assume-se o mesmo sinal estabelecido pela sondagem dos pés no
  R9 (+1: o impulso relatado é a força **sobre** o corpo). Se a convenção estivesse invertida, a C
  empurraria a mão na direção do escorregamento. O sinal disso seria a util e o escorregamento
  **piorarem** com o ganho (C2 pior que C1, que é pior que R0). Se isso acontecer, a hipótese (c)
  fica inconclusiva por convenção, não morta.
- **Teoria do empurrão com atrito:** uma força de contato dentro do cone de atrito gera aderência, e
  uma força na borda do cone gera deslizamento. Manter a força da mão dentro do cone (normal à face)
  é o objetivo de (b) e (c).
- **IK do braço (B):** se a face estiver além do alcance (0,60 m), o braço fica reto, apontando para
  o ponto-alvo. Isso é esperado no início, com folga de 1 cm.
- **Palma (D):** a cápsula continua na colisão. As esferas ficam 5 mm à frente da ponta, então tocam
  primeiro. A inércia é fixada na analítica da cápsula, para não mudar a dinâmica do braço.
- **Atrito (E):** no Godot, o atrito é por corpo. O antebraço só toca a carga e o chão, então a
  mudança afeta, na prática, só o contato mão-carga.

## Fontes

- Chavan-Dafle, Holladay, Rodriguez — *Planar in-hand manipulation via motion cones* (força dentro do
  cone de atrito gera aderência; na borda, deslizamento). https://arxiv.org/pdf/1810.00219
- Idem, IJRR 2019 (contatos só empurram, e o atrito é limitado: o contato só move o objeto num
  conjunto limitado de direções). https://journals.sagepub.com/doi/10.1177/0278364919880257
- *Switching Pushing Skill — MPC + DRL* (controlador de empurrão que mantém a força dentro do cone
  de atrito). https://arxiv.org/pdf/2303.17379
- *Tactile Dexterity* (forças de contato restritas ao cone de atrito; componentes normal e
  tangencial). https://arxiv.org/pdf/2002.03236
- Coros, Beaudoin, van de Panne 2010 — JT para forças virtuais (base do feedforward e da descarga).
  https://www.cs.ubc.ca/~van/papers/2010-TOG-gbwc/paper.pdf
- Fontes das rodadas anteriores: ver `README_R10.md` e anteriores.
