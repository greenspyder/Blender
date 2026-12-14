# Rodada R9 — âncora de atrito estático v2, tudo em 60 s

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. As tabelas saem do runner.

## Comando

Feche o editor e qualquer outra instância do Godot.

```bash
godot --headless --fixed-fps 240 --path . res://bench/r9.tscn -- --load_k=3118
```

Saídas: `results/r9_240hz.md` e `results/r9_240hz.csv`.

## Lição do R8 aplicada

**Todos os casos de validação rodam 60 s** depois do início do empurrão. O critério é avaliado
assim:

- deslocamento médio nos últimos 10 s;
- deslizamento **máximo ao longo dos 60 s**;
- jitter nos últimos 10 s.

A única exceção é o K0, de 6 s. Ele é um teste de igualdade contra o T0 do R4, que também era de
6 s, e não uma validação.

## Âncora v2 (hipótese declarada: força externa do chão sobre o pé)

- **Força desejada:** mola + amortecedor puxando o pé para a posição XZ que ele tinha no início do
  empurrão.
- **Limite:** o maior λ ∈ [0, 1] tal que `|s·Ft_motor + λ·F_desejada| ≤ segurança · μ · Fn_min`.
  - **Soma vetorial** com o atrito do motor, em vez da soma de módulos. O cone de Coulomb é sobre
    o vetor tangencial total.
  - **Fn_min** é o mínimo da força normal nos últimos N passos (8 ou 16, por pé). Isso protege
    contra queda de Fn entre o passo em que o limite foi calculado e o passo em que a força age, que
    foi a causa provável das violações do R7.
  - **Fator de segurança 0,5** (com uma variante de 0,7), contra 0,9 no R7.
- **Sinal do relato tangencial (s):** a soma vetorial só faz sentido se o sinal do impulso relatado
  pelo motor for conhecido. Ele é **determinado por estática** antes de qualquer âncora:
  - pela estática, a força horizontal do chão sobre o personagem vale G ≈ F_carga − F_cpl;
  - roda-se Z4 e X1 sem âncora por 60 s e compara-se o ΣFt_x relatado (com sinal) com G;
  - no R7, G teve sinais opostos nesses dois casos (≈ −36 N e ≈ +71 N), o que torna a checagem
    forte;
  - o sinal é aceito se as duas sondagens concordarem, com |razão| ≥ 0,5 e |G| ≥ 10 N;
  - **senão, limite e auditoria usam o pior caso (soma de módulos)**, e o relatório declara isso.
- **Juiz:** a auditoria pareia a âncora aplicada num passo com os impulsos medidos nesse mesmo
  passo e o Fn **real** desse passo (não o Fn_min):
  `razão = |s·Ft_motor + F_âncora| / (μ·Fn)`.
  **Uma única razão acima de 1 em 60 s invalida a linha.** A razão por soma de módulos (critério
  do R7) também é registrada, só para comparação.

## Casos

| Grupo | Casos | Descrição |
|---|---|---|
| Sondagem | P_Z4, P_X1 | Sem âncora, 60 s. Também são o baseline sustentado de Z4 e X1 com solver 16 |
| Âncora v2 | V1–V5 | Z4: k20000 seg. 0,5 N8; seg. 0,7; k60000; N16. X1: k20000 seg. 0,5 |
| Âncora + solver | V6 | Z4 + solver 64 + âncora (por último, com restauração) |
| Se houver aprovada | CPU, M±10%, T±10% | Custo da âncora e sensibilidade, tudo em 60 s |
| Controle | K0 | Restauração do solver (6 s) |

## Regras de decisão (escritas antes de rodar)

1. **Sinal:** estabelecido só se P_Z4 e P_X1 concordarem (|razão| ≥ 0,5, |G| ≥ 10 N). Senão, pior
   caso declarado.
2. **Validade:** uma linha com âncora é válida só com **zero violações** nos 60 s.
3. **Aprovação:** linha válida que cumpre o critério nos 60 s: deslizamento máximo ≤ 5,0 mm durante
   todo o empurrão, deslocamento médio nos últimos 10 s ≥ 0,030 m, sem explosão e sem jitter nos
   últimos 10 s.
4. **Vencedora:** entre as aprovadas, a de menor deslizamento máximo.
5. **Creep tardio** (≥ 1,0 mm nos últimos 30 s, em qualquer pé): registrado. Uma aprovada com
   creep tardio vira "aprovada com ressalva de duração".
6. **Diagnóstico das válidas que não passam:**
   - âncora no limite em mais de 80% dos passos → o orçamento de atrito (μ·Fn com segurança) acabou;
   - no limite em menos de 20% → os ganhos são insuficientes.
7. **Só se houver aprovada:**
   - **CPU:** 3 repetições intercaladas de 60 s, com e sem âncora. Mediana, mínimo e dispersão (acima
     de 20% = ruidosa), mais o tempo do script da âncora e o da leitura de contato por frame. Vale só
     com 1 processo do Godot no início e no fim.
   - **Sensibilidade a ±10%,** em 60 s, com erro de modelo e com modelo perfeito. "Frágil" se o
     erro de modelo derrubar o deslocamento abaixo de 0,030 m **ou** gerar violação.
8. **K0** precisa reproduzir solver 16, 0,0132 m e 24,5 mm.
9. **Se nada for aprovado:** o relatório dá o teto sustentado **válido** e o motivo, pela regra 6.

## Armadilhas

- **Sinal do impulso de contato:** a documentação não define a convenção com clareza. Por isso a
  sondagem estática, e o pior caso se ela for inconclusiva.
- **Atraso de um passo:** o limite usa o Ft do passo anterior. O Fn_min e o fator de segurança
  existem para absorver isso. Quem decide é a auditoria do mesmo passo.
- **O monitor `TIME_PHYSICS_PROCESS`** se mostrou inconsistente com o tempo de parede no R8, e saiu
  das tabelas. O custo é dado pelo tempo de parede e pelos timers do próprio script.
- **Âncora não é atrito do motor:** é força externa declarada, auditada contra o limite de Coulomb
  medido. No produto, a decisão de usá-la é de desenho, não de física.

## Fontes

- Formulação de contato com atrito no PGS (impulso tangencial projetado num disco de raio μ·p_n;
  o cone é sobre o vetor). https://arxiv.org/pdf/2506.22873
- Jolt Physics #981 — atrito sequencial em vários contatos gera deriva.
  https://www.github.com/jrouwe/JoltPhysics/discussions/981
- Fórum Unreal — restrição de posição para o atrito estático, quebrada acima do limite.
  https://forums.unrealengine.com/t/friction-force-to-counteract-gravity-and-velocity-causes-object-to-slide-down-or-jiggle/2681944?page=2
- Survey de XPBD — atrito estático como restrição posicional. https://arxiv.org/pdf/2311.09327
- Godot — `PhysicsDirectBodyState3D` (impulsos de contato, `contact_monitor`).
  https://docs.godotengine.org/de/4.x/classes/class_physicsdirectbodystate3d.html
- Metodologia de benchmark (mediana, mínimo, intercalação): ver `README_R8.md`.
