# Rodada R14 — pega de pé de 300 N com rigidez maior + fechamento do critério completo

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. As tabelas saem do runner.

## Comando

Feche o editor e qualquer outra instância do Godot.

```bash
godot --headless --fixed-fps 240 --path . res://bench/r14.tscn -- --load_k=3118
```

Saídas: `results/r14_240hz.md`, `results/r14_240hz.csv` e `results/r14_240hz_series.json`.

## Correção de um defeito no runner do R13

O `bench/r13.gd` que entreguei tinha dois defeitos:

1. **Variável local `r0` declarada duas vezes** na mesma função (`_write`). O GDScript recusa isso.
   Se o runner rodou aí, você deve ter corrigido localmente.
2. **O rodapé da tabela de regras repetia a regra antiga** (com util < 0,8). A **lógica** da tabela
   usava a regra nova (a cláusula de util só valia sem pega), mas o **texto** explicativo estava
   desatualizado. Os vereditos do R13 continuam válidos; só a frase estava errada.

O runner do R14 foi verificado contra declarações duplicadas em todas as funções e traz o rodapé
correto.

## Casos (60 s desde o início do empurrão; G2 nas mãos em todos)

| id | Pega de pé | k (N/m) | c (N·s/m) | Deflexão esperada sob ~262 N (F/k) | Papel |
|---|---|---|---|---|---|
| H2 | — | — | — | — | Regressão (só G2 nas mãos) |
| FG300 | 300 N | 20 000 | 300 | ~13,1 mm | Regressão do R13 (13,87 mm medidos) |
| FG300s | 300 N | 60 000 | 600 | ~4,4 mm | **Candidato** |
| FG300ss | 300 N | 120 000 | 900 | ~2,2 mm | Dose-resposta da rigidez |
| FG300s_i | 300 N | 60 000 | 600 | ~4,4 mm | **Diagnóstico declarado**: mesma mola, forma implícita (ver armadilha 1). Não é candidato |
| K0 | — | — | — | — | Controle de restauração (6 s) |

O limite (300 N por pé), a auditoria e a pega de mão são os mesmos do R13.

## Armadilha 1 — mola rígida integrada explicitamente num corpo leve

Uma mola rígida, integrada de forma explícita, é instável se o passo for grande demais para a
relação entre massa e rigidez. O critério clássico é: instável com passo > 2·√(m/k). O amortecimento
explícito tem um limite análogo, c·dt/m < 2.

**As contas para FG300s (k = 60 000, c = 600, dt = 1/240):**

| Massa vista pela pega | k·dt²/m | c·dt/m | Situação |
|---|---|---|---|
| Só o pé (1,2 kg) | 0,87 | **2,08** | Acima do limite do amortecimento explícito |
| Pé + canela (5,2 kg; tornozelo travado) | 0,20 | 0,48 | Dentro |

Para FG300ss (c = 900): **3,1** com o pé sozinho, ou 0,72 com pé + canela.

A massa efetiva real fica entre esses extremos, porque o pé também está apoiado no chão. Isso pode
explicar parte das rupturas precoces do FG150s no R13 (k 60 000), em 0,70 s e 1,00 s: um pico de
força de oscilação passando do limite, e não uma demanda real.

Daí o caso **FG300s_i**, com a mesma rigidez e o mesmo amortecimento na forma implícita (stable-PD,
como já é usado nas juntas desde o R2):

`F = (−k·(e + dt·v) − c·v) / (1 + c·dt/m_eff)`, com m_eff = 5,2 kg.

Ele é **diagnóstico declarado**, não candidato: muda a lei da força, e o pedido foi testar a mola
como no R13. Se o FG300s romper ou trepidar e o FG300s_i não, a causa é a integração, não a rigidez.

## Regras de decisão (escritas antes de rodar)

1. **Critério completo intacto e reportado em todas as linhas:**
   - deslocamento médio nos últimos 10 s ≥ 0,030 m;
   - deslizamento máximo dos pés ≤ 5,0 mm (a partir de t_settle);
   - v_rms ≤ 0,010 m/s e ω_max ≤ 3,0 rad/s nos últimos 10 s;
   - sem explosão;
   - **pegas válidas**.
2. **Pega válida:** zero violações, em qualquer contato, na auditoria por contato: |tangencial do motor
   + pega| ≤ capacidade declarada + μ·Fn, com valores do mesmo passo e sinal sondado no próprio caso.
   O limite de cada pega também é auditado (por construção). A ruptura é registrada com instante,
   deslocamento, deslizamento e força exigida.
3. **Mecanismo das mãos:** vale a regra do R13 (sem a cláusula de util para casos com pega).
4. **Leitura honesta obrigatória.** Se uma linha passar, o veredito é **"passa com pega de pé de 300 N e
   rigidez k = X N/m"** (e pega de mão de 150 N). A tabela 5b'' separa:
   - a deflexão da mola (medida, e estimada por F/k);
   - o creep tardio (crescimento do deslizamento nos últimos 30 s).

   O veredito nunca é "o pé parou de deslizar sozinho".
5. **Candidatos ao critério:** FG300, FG300s e FG300ss. O FG300s_i nunca é escolhido como vencedor,
   mesmo que passe. Se ele passar e o FG300s não, o relatório diz isso.
6. **Se algum candidato passar com pegas válidas,** roda automaticamente:
   - **sensibilidade a load_k ±10% em 60 s:** erro de modelo (ff no nominal) e modelo perfeito;
   - **CPU:** 3 repetições intercaladas de 60 s, com pega de pé (vencedor) e sem (H2), com mediana,
     mínimo e dispersão (acima de 20% = ruidosa). Só com 1 processo do Godot.
7. **Regressões:**
   - H2 precisa reproduzir 0,0343500 m;
   - FG300 precisa reproduzir 13,87 mm e 0,03426 m;
   - K0 precisa reproduzir solver 16, 0,0132 m e 24,5 mm.
8. **A pergunta aberta da demanda tangencial na mão** (~1,75 × Fn) não entra nesta rodada.

## Hipóteses eliminadas até aqui e o que sobrou

- **Eliminadas:**
  - rigidez angular sozinha (R1, contaminada pelo teto de ganho);
  - limites de torque (saturação de 0%);
  - CoM com alvo fixo;
  - inércia ou amortecimento do pé;
  - atrito do material (pés e mãos);
  - âncora de pé limitada por Coulomb (R9);
  - solver mais alto para os pés em 60 s (R8, R10);
  - braço no mundo, palma e descarga tangencial (R11, R12).
- **Fechado com premissa declarada:** mecanismo das mãos, com pega de mão de 150 N (R13).
- **Em aberto (esta rodada):** os pés, com pega de 300 N, e a rigidez que deixa a deflexão abaixo de
  5 mm sem instabilidade.

## Fontes

- Erin Catto — *Soft Constraints* (GDC 2011): molas rígidas explodem por instabilidade numérica e são
  difíceis de ajustar; formulação por frequência e razão de amortecimento.
  https://box2d.org/files/ErinCatto_SoftConstraints_GDC2011.pdf
- Michael Schmidt Nissen — *Towards a Simpler, Stiffer, and more Stable Spring* (a rigidez máxima
  estável é ~m/Δt², e o amortecimento máximo, ~m/Δt).
  https://gamedev.net/tutorials/programming/math-and-physics/towards-a-simpler-stiffer-and-more-stable-spring-r3227
- Patente US 8190412 — estabilidade do Euler simbólico para massa-mola (instável com passo > 2·√(m/k)).
  https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/8190412
- Fórum GameDev — restrição macia com solver de impulso sequencial: usar a **massa efetiva** vista pela
  restrição, não a massa do corpo. https://rsn.gamedev.net/forums/topic/711860-soft-constraint-with-sequential-impulse-solver-oscillation-issues
- Avian / Bepu — restrições macias por frequência e amortecimento.
  https://idanarye.github.io/bevy-tnua/avian2d/dynamics/solver/softness_parameters/index.html
- Unity — Spring Joint 2D (frequência alta = mola rígida; Break Action quando a força passa do limite).
  https://docs.unity3d.com/2023.2/Documentation/Manual/class-SpringJoint2D.html
- Tan, Liu, Turk — *Stable PD* (base da forma implícita do FG300s_i).
  https://www.cc.gatech.edu/~turk/my_papers/stable_pd.pdf
- Autodesk — *Crowd Lock Feet Constraint* (travar o pé em apoio contra deslizamento).
  https://download.autodesk.com/global/docs/softimage2014/en_us/files/iceref_Crowd_Lock_Feet_Constraint.htm
- Fontes das rodadas anteriores: ver `README_R13.md` e anteriores.
