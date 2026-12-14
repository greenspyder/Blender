# Critérios e regras de decisão — declarados ANTES de qualquer execução

Escrito em 2026-12-14T00:33Z, antes de rodar a simulação de referência ou o bench Godot.
Não alterar este arquivo depois de ver resultados. Qualquer reajuste vira uma rodada nova, declarada.

## Protocolo
- Uma única rodada contínua de 60 s simulados (3600 ticks a 60 Hz) desde t=0, sem reset no meio.
- Roteiro de entrada determinístico (scripts/scenario.gd ≡ tools/reference_sim.py), ruído de toque ±1,2 px (xorshift32, semente fixa).
- Variante "suave" (o desenho proposto) e variante "ingênua" (sem molas, α comutado na hora, ponteiro cru) rodam o mesmo roteiro.
- Erro relativo medido contra o alvo SEM ruído (intenção do jogador).

## Fases do roteiro (s)
0–10 arrasto lento (110 px/s), α=0 (A cede) · 10 α→1 (troca entre extremos, arrastando) · 12–22 arrasto rápido (420 px/s)
· 22 α→0,5 · 24–34 velocidade aleatória 95–145 px/s (paira no limiar, teste de histerese) · 34–40 ponteiro parado segurando
· 40–43 jogador segura o valor de "ritmo" e leva 1,0→1,6 Hz em 0,5 s; 43 solta · 46–48 estreita a faixa de ritmo
(min 0,4→0,8; max 2,2→1,0) arrastando rápido · 50 α→0 · 59 solta.

## Critérios (variante suave)
| id | métrica | limiar |
|---|---|---|
| C1 | atraso equivalente = RMS(erro relativo) / RMS(velocidade do alvo), fora da fase parada | ≤ 0,10 s |
| C2 | erro relativo máximo na fase parada (34,5–40 s) | ≤ 1,0 px |
| C3 | tempo da troca α 0→1 até \|α−1\| ≤ 0,02 | ≤ 0,60 s |
| C4 | salto de pose: max Δv/tick das âncoras em [10,11) ÷ max em [9,10) | ≤ 2,0 |
| C5 | jerk RMS das âncoras (suave) ÷ jerk RMS (ingênua) | ≤ 0,25 |
| C6 | trocas de nível de ritmo na janela 24–34 s com histerese | ≤ 2 (reportar também sem histerese) |
| C7 | tempo para o parâmetro chegar a ±2 % da faixa do valor manual (após 40,5 s) | ≤ 0,30 s |
| C8 | maior passo por tick do parâmetro após soltar (43–46 s), em fração da largura da faixa | ≤ 0,02 |
| C9 | ticks com parâmetro fora de [min,max] | = 0 |
| C10 | CPU da lógica por tick no Godot (média / p99) | ≤ 250 µs / ≤ 1000 µs |

## Regras de decisão
1. A simulação Python é um modelo dos mesmos algoritmos. Passar nela = "aprovado em modelo", não aprovado no motor.
2. Aprovação final exige o bench Godot passar C1–C10 E concordar com a referência dentro de ±10 % em C1, C3, C4, C5
   (C6 e C9: diferença ≤ 1). Sem Godot no ambiente, C10 fica "NÃO MEDIDO" e a aprovação final fica pendente.
3. Critério reprovado ⇒ o componente correspondente é declarado "não recomendado como está". Sem reajuste de parâmetros
   nesta entrega; um reajuste exigiria nova rodada com critérios reescritos antes.
4. C9 é garantido por construção (clamp final); ele verifica a implementação, não o desenho.

---
## Adendo — Rodada 2 (escrito em 2026-12-14, DEPOIS da rodada 1 e ANTES da rodada 2)

Rodada 1 (resultados em results/run1_*) fica registrada como está: C2 reprovado (1,16 px), C10 não medido,
e C6 inválido como teste — a velocidade estimada pela derivada interna do 1€ (|dx_hat|) ficou ~197 px/s com
velocidade real de 110 px/s, por retificação do ruído do toque. A janela 24–34 s nunca chegou ao limiar;
nenhuma das duas variantes trocou de nível, logo o "0 trocas" não prova nada.

Mudanças da rodada 2 (diagnóstico, não ajuste para passar):
1. Velocidade de arraste = |Δx_hat|/dt (diferença da posição JÁ filtrada pelo 1€), depois a mesma média
   exponencial de 0,25 s. Motivo: a derivada interna do 1€ serve para adaptar o corte, não para medir velocidade.
2. min_cutoff do 1€: 1,0 → 0,5 Hz. Motivo: tremor residual parado era a causa de C2.
Roteiro, limiares C1–C10 e regras de decisão: inalterados.
Ressalva: a rodada 2 é um reajuste feito após ver dados; vale como evidência mais fraca até o bench Godot
(dado novo) confirmar.
