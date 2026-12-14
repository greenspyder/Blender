# Push Brace Sandbox — relatório final (R1–R14 + fechamento)

Sandbox genérico em Godot 4.7.2 (GodotPhysics3D) para o sintoma: personagem físico com pernas
escoradas, perseguindo uma pose-alvo e empurrando uma carga, com deslocamento útil **2,2× abaixo do
mínimo** (0,0136 m contra 0,030 m), insensível à rigidez angular.

**Nada foi executado no ambiente em que o código foi escrito** (não havia Godot). Todos os números
abaixo vêm das execuções locais reportadas rodada a rodada. CPU e erro de perseguição vêm do runner
de fechamento (`bench/final.gd`, Godot 4.7.2-stable, 1 processo Godot no início e no fim).

## Resultado

**Critério completo atingido, com premissas físicas declaradas.** O critério completo é:
deslocamento útil ≥ 0,030 m sustentado por 60 s (média dos últimos 10 s), deslizamento dos pés
≤ 5,0 mm, v_rms ≤ 0,010 m/s, ω_max ≤ 3,0 rad/s, sem explosão e com as pegas válidas na auditoria.

| Configuração vencedora: **FG300ss** (R14) | Valor |
|---|---|
| Deslocamento útil (últimos 10 s de 60 s) | **0,0342820 m** (queda de só 0,04 mm entre 5 e 60 s) |
| Deslizamento dos pés máx E/D | **2,37 / 1,86 mm** — é **deflexão da mola da pega de pé**, não o pé parando de deslizar sozinho |
| Rupturas / jitter / explosão | nenhuma / não / não |
| Auditoria por contato (mãos e pés) | zero violações |
| Sensibilidade a load_k ±10% (60 s) | passa nas 4 linhas: erro de modelo −10% 0,0372124 m; +10% **0,0317042 m** (pior caso, 1,7 mm de margem); modelo perfeito −10% 0,0346101 m; +10% 0,0339223 m |
| Determinismo entre 5 repetições | 0,0342820 a 0,0342821 m (diferença de 0,1 µm) |
| Creep tardio dos pés (últimos 30 s) E/D | −0,00 / −0,02 mm (a deflexão é estática) |
| v_rms da carga / ω_max | 0,0021 m/s / 0,67 rad/s (pé esquerdo) |
| Erro de perseguição da pelve (últimos 10 s) | **48,1 mm** — ver "Leitura do erro de perseguição" |
| Erro angular médio das juntas (últimos 10 s) | 2,22° (joelhos −7,2° / −7,0°; demais ≤ 1,7°) |
| Deriva dos eixos travados | ≤ 0,46° (tornozelos); joelhos ≤ 0,14°; cotovelos 0,01° |
| Separação máx. de junta | 1,49 mm |
| Pegas — força média / máx (razão máx. no limite) | mão E 67,3 / 69,9 N (0,47); mão D 32,1 / 49,2 N (0,33); **pé E 284,2 / 291,2 N (0,971)**; pé D 220,0 / 227,4 N (0,76) |
| CPU por passo (mediana de 5, parede) | **0,98 ms** = 23,6% do orçamento de 4,167 ms a 240 Hz |

**Leitura honesta obrigatória:** passa com **pega de pé de 300 N e rigidez k = 120 000 N/m** e
**pega de mão de 150 N**. Com contatos de Coulomb puros (μ ≈ 1), o teto sustentado válido medido
foi de **0,0180 m** (R9/R10). O 0,030 m sem pegas só existe nos primeiros ~5 s de empurrão.

### Leitura do erro de perseguição

Os 48,1 mm de erro da pelve são maiores que o próprio empurrão (30 mm). Os joelhos ficam ~7° atrás
do alvo, e as demais juntas ficam a menos de 2°. O deslocamento útil vem sobretudo do feedforward
(premissa 3) e das pegas, não de a pose-alvo ser perseguida com precisão: o personagem empurra a
carga, mas não chega à pose que o alvo pede. Para a métrica do projeto (deslocamento da carga) isso
é aceitável. Para animação que precisa casar a pose, não é, e fica registrado como limitação.

### Margem da pega do pé esquerdo

O pé esquerdo usa **97,1% da capacidade de 300 N** no pico (291,2 N). Não rompeu em nenhuma das 5
repetições nem nas 4 linhas de sensibilidade, mas a margem é de ~9 N. Qualquer aumento de demanda
(carga mais rígida, alvo maior, outro personagem) deve ser revalidado em 60 s antes de confiar na
pega de 300 N. A demanda média subiu de 262,5 N (k 20 000, R13) para 284,2 N (k 120 000): pega mais
rígida segura mais força, porque o pé deixa de ceder.

### CPU por frame (5 repetições intercaladas de 60 s, 1 processo Godot)

| Variante | Parede ms/passo (mediana) | Mínimo | Dispersão | Script de controle | Leitura de contatos | Pegas + auditoria |
|---|---|---|---|---|---|---|
| FG300ss (vencedora) | 0,9828 | 0,7561 | 84% (ruidosa) | 0,3004 | 0,0297 | 0,0741 |
| H2 (sem pega de pé) | 0,9827 | 0,8761 | 174% (ruidosa) | 0,2793 | 0,0286 | 0,0468 |

- **Custo incremental da pega de pé:** +0,027 ms/frame no script das pegas e da auditoria (a leitura
  confiável). No tempo de parede, a diferença das medianas é de +0,0001 ms, abaixo do ruído. Pelos
  mínimos ela até se inverte (−0,12 ms), o que só confirma que é ruído.
- A dispersão foi alta mesmo com o Godot exclusivo (outros processos não-Godot ativos, VM recém-
  reiniciada). Por isso, as medianas intercaladas e os tempos de script são a leitura válida, e os
  mínimos não.
- Total do script (controle + contatos + pegas) na vencedora: ~0,40 ms/frame, ~10% do orçamento.

### Premissas declaradas

1. **Pega de mão de 150 N por mão** (k 40 000, c 400). Premissa: há alça ou borda para agarrar.
2. **Pega de pé de 300 N por pé, k = 120 000 N/m, c = 900.** Premissa: solado com cravos, ou um
   apoio que trava.
3. **Feedforward com a rigidez conhecida da carga** (ff = 1,0 × 0,03 m × load_k). No produto, troque
   pela força de contato medida.
4. **240 ticks/s.** A 120 Hz o personagem não sustenta a postura nesta formulação (R2, R8).
5. Esferas-proxy de 25 mm na sola, dobradiças em joelho e cotovelo, tornozelo travado pelo solver,
   k_lin ×2, solver 16 e load_k calibrado em 3118 N/m.

## Como rodar

O `project.godot` precisa de `physics/3d/physics_engine="GodotPhysics3D"` e
`common/physics_ticks_per_second=240`. Feche o editor e qualquer outra instância do Godot antes do
fechamento, senão a CPU sai marcada como contaminada.

```bash
# fechamento: CPU por frame (FG300ss × H2, 5 repetições intercaladas de 60 s) + métricas da vencedora
godot --headless --fixed-fps 240 --path . res://bench/final.tscn -- --load_k=3118
# reproduzir a rodada R14
godot --headless --fixed-fps 240 --path . res://bench/r14.tscn -- --load_k=3118
# interface ao vivo (botão "FG300ss (vencedora)" carrega o preset em um clique)
godot --path .
```

Saídas: `results/final_240hz.md`, `results/final_240hz.csv` e `results/r*_240hz.*`.

**Controles ao vivo (`main.gd`):** todos os parâmetros das rodadas, mais o preset da vencedora em
um clique. Os parâmetros marcados com * reiniciam o teste, porque mudam a construção do corpo ou o
espaço de física. São eles:

- contato da sola (caixa, esferas, cápsulas, caixinhas) e raio das esferas;
- dobradiças, tornozelo rígido e iterações do solver.

Os demais mudam ao vivo:

- modo e limite, rigidez e amortecimento da pega de mão;
- limite, rigidez e amortecimento da pega de pé (limite 0 desliga a pega);
- ganhos de junta, acoplamento linear, feedforward, carga e atrito.

As leituras mostram deslocamento, deslizamento dos pés, erros de perseguição, força e estado de
cada pega (ativa, rompeu, solta) e violações da auditoria por contato.

## As 14 rodadas

| Rodada | Pergunta | Resultado medido | Decisão |
|---|---|---|---|
| R1 | Reproduzir o sintoma e testar 7 hipóteses | Baseline calibrado: 0,0132 m (load_k 3118). k_ang ×0,5 a ×8: de 0,0104 a 0,0148 m. Mas o teto de ganho entregou só 43% (×4) e 25% (×8) do kp pedido. ff 1,0: 0,0391 m com jitter. Saturação de torque de 0% em tudo. Nada passou: todas as linhas com jitter | Insensibilidade **contaminada pelo teto de ganho**. Limites de torque, irrelevantes |
| R2 | Quem trepida | O ω máximo está no pé (16 rad/s). Inércia do pé ×4/×10 move a instabilidade para a canela (~100 rad/s, ~750 mm de deslizamento). As pernas absorvem ~28% (16 de 57 N). IK de pernas: 0,0121 m | Inércia do pé eliminada. "Pernas absorvem" não é o gargalo |
| R3 | Combinações sem jitter | Amortecimento angular do pé não muda o ω (16). CoM com alvo fixo explode com força extra (erro de desenho). Melhor H: 0,0278 m | Amortecimento do pé eliminado. CoM fixo era erro meu |
| R4 | Contato do pé | Esferas-proxy derrubam o ω (16,18 → 0,51). T2: 0,0326 m, só reprova por deslizamento (43,3 mm). Pé inclina 60–91° com tornozelo ativo, contra 1–3° com ele rígido | Caixa-chão era a fonte do jitter |
| R5 | Deslizamento com proxies | r = 25 mm: 15,5 mm. Dobradiças: inclinação 77° → 3,4°. Solver 32: 11,9 / 2,2 mm. Rígido: 0,0311 m com 14,7 mm. Atrito 1,0/1,5: sem efeito. CoM seguidor: jitter isolado | Atrito eliminado. CoM abandonado com número |
| R6 | Esferas × dobradiças | Combinação: 27,4 mm (pior). Raio de 35 mm sem efeito. Solver 32: −47%. Z4 (rígido + r25): 0,0313 m com 10,2 mm. Assimetria não depende da ordem de criação | Combinação e raio eliminados. Solver vivo |
| R7 | Deriva × Coulomb nos pés | O pé usa só 12–19% do atrito: **deriva numérica**. Solver 64 passa em 6 s (0,0309 m; 3,7 mm). Âncora v1 inválida (razão até 1,80) | — |
| R8 | **Validação em 60 s** | Nenhum nível passa. O 0,030 m era só transitório (L64: 0,0141 m, 46,4 mm; L128: 0,0158 m, 21,4 mm; creep tardio de 0,94 e 0,46 mm/s) | **Os trials de 6 s do R2–R7 mediam um instante (erro meu)** |
| R9 | Âncora v2, auditada | Linhas válidas não seguram o pé. A inválida V1 segura o pé (6,8 mm), mas sustenta 0,0179 m, igual ao P_Z4 sem âncora (0,0180 m) | Âncora eliminada. **Os pés não são a causa da queda do deslocamento** |
| R10 | Diagnóstico da deriva | As mãos sobem 68–207 mm na face, com util 0,77–1,00 (Coulomb saturado). Mãos presas: queda de 0,09 mm (1%), sustentando 0,042 m | **Causa da queda: escorregamento das mãos** |
| R11 | Mecanismo das mãos | (a) braço no mundo: −10%; (b) IK da mão: −64%, mas 0,0167 m aos 5 s; (c) descarga: padrão invertido; (d) palma: piora (248 mm); (e) μ 1,5: nada | (a), (d) e (e) eliminadas; (b) parcial; (c) para retestar |
| R12 | Pega de mão auditada | G2 (150 N): 0,03435 m, queda de 0,36 mm, mão parada (1 mm). "Parcial" pela cláusula util < 0,8. G1 rompeu em 1,29 s. G3 inválido. Sondagem confirma o sinal do R11 | (c) sai do projeto. Demanda tangencial na mão ≈ 1,75 × Fn |
| R13 | Pega de pé (regra nova pré-registrada) | Mãos: fechado. Pé de 60 N rompeu em 0,60/1,06 s; de 150 N, em 1,62/20,11 s (rígido: 0,70/1,00 s); de 300 N não rompeu (média de 262,5 N), com 13,87 mm de deflexão da mola | Só a pega de 300 N aguenta. O deslizamento restante é deflexão |
| R14 | Pega de 300 N com rigidez maior | 13,87 → 4,76 → 2,37 mm para k 20 000 → 60 000 → 120 000 (escala 1/k). FG300s e FG300ss passam. Forma implícita (diagnóstico): 7,05 mm. Sensibilidade ±10% passa | **FG300ss vencedora**. CPU pendente (havia 3 processos) → fechamento |
| Fechamento | CPU e perseguição da vencedora | 0,98 ms/passo (23,6% do orçamento); pega de pé custa +0,027 ms/frame; determinística em 5 reps; pelve 48,1 mm; pé E a 97,1% da pega | Validada. Limitações registradas: perseguição de pose e margem da pega do pé |

## Hipóteses eliminadas, com o número que as matou

| Hipótese | Número |
|---|---|
| Rigidez angular como alavanca | Insensível, mas medida com o teto entregando 25–43% do kp (R1) |
| Limites de torque por junta | Saturação de 0% em todas as linhas (R1) |
| Pernas escoradas absorvendo a força | ~28% (16 de 57 N); IK de pernas não aumenta o deslocamento (R2) |
| Inércia ou amortecimento do pé | Instabilidade passa para a canela (~100 rad/s); ω inalterado com amortecimento (R2, R3) |
| Atrito do material (pés e mãos) | P5/P6 iguais a P0 (R5); μ 1,5 na mão sem efeito (R11) |
| Controle de CoM | Jitter isolado com ganho baixo (R5) |
| Raio maior da esfera-proxy | Y igual a X (R6) |
| Solver mais alto para os pés em 60 s | L64: 46,4 mm; L128: 21,4 mm; S64 pior que solver 16 (R8, R10) |
| Âncora de atrito limitada por Coulomb | Inválida ou sem efeito; pés seguros não mudam o deslocamento (R9) |
| Braço no mundo, palma, descarga tangencial | −10%; piora; piora com o sinal confirmado (R11, R12) |

## Hipótese aberta (trabalho futuro — não entra neste pacote)

**Forças tangenciais internas: quanto é carga e quanto é o personagem brigando consigo mesmo?**

- Carga útil: a carga resiste com **~107 N** no total.
- Pé esquerdo: a pega de 300 N segura em média **~262 N** com k 20 000 (R13) e **284,2 N** com
  k 120 000 (fechamento). O pé direito segura 220,0 N. Somados, os pés seguram ~4,7× a carga útil.
- Mão esquerda: **~174 N tangenciais** (~98 N do atrito do motor + ~76 N da pega), contra **~99 N de
  normal** (R12, G2).
- A mão esquerda faz quase todo o empurrão aos 60 s (99 N contra 8 N na direita, R12). No
  fechamento, a pega da mão esquerda segura 67,3 N contra 32,1 N na direita.

As pegas seguram bem mais força tangencial do que a tarefa exige. A hipótese é que o controlador gera
forças tangenciais internas que se anulam entre os contatos, e que é isso que esgota o atrito, não a
tarefa. Ela ainda não foi medida. Se confirmada, a solução sem pegas passaria por reduzir essas forças
internas no controle, e não por aumentar a capacidade dos contatos.

## Armadilhas encontradas

1. **Teto de ganho por inércia contamina varreduras de rigidez.** Registre o kp efetivo, não só o
   pedido (R1).
2. **Trials curtos medem transitórios.** Valide em 60 s contínuos desde o início (R8). Regra fixa
   do projeto daqui em diante.
3. **Contato caixa-chão gera jitter no GodotPhysics.** Esferas-proxy resolvem (R4).
4. **Atrito por velocidade deriva sob carga contínua** (deriva numérica, com util baixa). Não é falta
   de μ (R7).
5. **Parâmetros do espaço persistem entre trials** (`solver_iterations`). Restaure no fim de cada
   trial e confira com um controle (K0).
6. **Convenção de sinal do impulso de contato:** sonde no próprio caso, pela componente normal (R9,
   R12, R13).
7. **Alvos incoerentes brigam entre si** (CoM fixo contra pelve avançando, no R3).
8. **Ruptura no estilo `breakForce` precisa de força auditável.** `PinJoint3D.impulse_clamp` não
   serve de juiz (R12).
9. **Com pega, o deslizamento medido é deflexão da mola** (escala com 1/k). Separe deflexão de creep
   (R13, R14).
10. **Forma implícita da mola amolece a rigidez efetiva.** A instabilidade explícita que eu previ não
    se confirmou (R14).
11. **O monitor `TIME_PHYSICS_PROCESS` é inconsistente com `--fixed-fps`.** Use o tempo de parede
    por passo (R8).
12. **Regras de decisão escritas antes de rodar pegaram erros meus:** a regra mal formulada do tornozelo
    rígido (R6), a âncora que não cumpria a garantia (R7) e a regra fraca da descarga (R12).
13. **`pgrep -i godot` conta scripts de shell com "godot" no nome** (filas de execução). Conte só o
    executável. O runner de fechamento agora lê `ps -eo comm=` e ignora `*.sh` (correção local sua,
    incorporada).
14. **`var x := "texto" + side`, com `side` vindo de um array sem tipo, não infere tipo** no GDScript
    4.7 (erro de análise). Declare `var x: String = ...` (correção local sua, incorporada).

### Erros meus ao longo do projeto (registrados)

- `_physics_process` ausente na entrega inicial.
- Inércia por média geométrica no SPD.
- Portão guloso que escondia direções sem jitter.
- Trials de 6 s.
- CoM com alvo fixo.
- Âncora v1 com limite atrasado.
- Hipóteses que os dados derrubaram: pernas absorvendo, inclinação do pé causando deslizamento, pés
  causando a queda do deslocamento, instabilidade explícita.
- Variável duplicada e rodapé desatualizado no runner do R13.
- Inferência de tipo inválida em `sandbox.gd` e contagem de processos frágil no runner de fechamento
  (ambas corrigidas por você localmente).

## Arquivos

| Arquivo | Papel |
|---|---|
| `sandbox/sandbox.gd` | Personagem, controle, contatos, pegas, auditorias e métricas |
| `main.gd` / `main.tscn` | Interface ao vivo com o preset FG300ss |
| `bench/final.gd` / `final.tscn` | Fechamento: CPU (FG300ss × H2) e métricas da vencedora |
| `bench/r*.gd` | Runners das rodadas (o R14 está no pacote anterior) |
| `README_R*.md` | Desenho e regras pré-registradas de cada rodada |

## Fontes principais

- Coros, Beaudoin, van de Panne 2010 — forças virtuais por Jacobiana transposta.
  https://www.cs.ubc.ca/~van/papers/2010-TOG-gbwc/paper.pdf
- Tan, Liu, Turk 2011 — *Stable PD*. https://www.cc.gatech.edu/~turk/my_papers/stable_pd.pdf
- Godot — `Generic6DOFJoint3D` (limite de torque só no Jolt), `PhysicsMaterial`, `PhysicsDirectBodyState3D`
  e `PinJoint3D`. https://docs.godotengine.org/
- MathWorks — *Use Contact Proxies*. https://www.mathworks.com/help/sm/ug/use-contact-proxies.html
- Jolt Physics #981 — atrito sequencial gera deriva. https://www.github.com/jrouwe/JoltPhysics/discussions/981
- Havok — PGS e Baumgarte. https://www.havok.com/blog/how-havoks-constraint-solver-works-pgs-baumgarte/
- Chavan-Dafle et al. — cone de atrito e empurrão. https://arxiv.org/pdf/1810.00219
- Unity — `breakForce` e `OnJointBreak`. https://docs.unity3d.com/2017.1/Documentation/ScriptReference/Joint2D-breakForce.html
- Springer, *Sports Engineering* 2023 — tração de cravos não segue o atrito clássico.
  https://link.springer.com/article/10.1007/s12283-023-00436-2
- Catto — *Soft Constraints* (GDC 2011). https://box2d.org/files/ErinCatto_SoftConstraints_GDC2011.pdf
- Metodologia de benchmark — FOSDEM 2026; Chen, Revels, Edelman (MIT).
  https://math.mit.edu/~edelman/publications/robust_benchmarking.pdf
- Lista completa por rodada: `README_R1` a `README_R14`.
