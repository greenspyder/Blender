# Rodada R13 — G2 nas mãos + pega de pé declarada e auditada

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. As tabelas saem do runner.

## Comando

Feche o editor e qualquer outra instância do Godot. A sensibilidade e a CPU só rodam se alguma
linha passar no critério completo, e a CPU só com 1 processo.

```bash
godot --headless --fixed-fps 240 --path . res://bench/r13.tscn -- --load_k=3118
```

Saídas: `results/r13_240hz.md`, `results/r13_240hz.csv` e `results/r13_240hz_series.json`.

## Premissas físicas declaradas

- **Mãos:** pega G2, igual à do R12 (limite fixo de 150 N por mão, k 40 000, c 400). Premissa:
  **há alça ou borda para agarrar**.
- **Pés:** pega de pé declarada. Premissa: **solado com cravos, ou um apoio que trava**. A
  biomecânica trata a tração de chuteiras com cravos como algo que não segue as leis clássicas do
  atrito. Por isso a pega de pé é um termo separado, com limite próprio, e não um μ maior.
- **Feedforward** com a rigidez conhecida da carga (premissa do sandbox desde o R1).

## Pega de pé: mecânica

1. **Engate** em t_settle, com o pé em contato (Fn > 1 N). O ponto de pega é a posição XZ do pé nesse
   instante, a mesma referência da métrica de deslizamento.
2. **Força exigida:** `F = −k·(p − p0) − c·v_sola`, só em (x, z), aplicada no centro da sola. Isso gera
   torque no pé, como a reação real do chão.
3. **Só age com contato.** Depois de 24 passos sem contato, solta sem reengate.
4. **Ruptura permanente** se |F exigida| > limite declarado (semântica `breakForce`). O relatório
   registra o instante, o deslocamento da carga, o deslizamento do pé no momento e a força exigida.
5. **Auditoria do limite:** satisfeita por construção (a força nunca é aplicada acima do limite).
   Isso fica declarado. O juiz real é a auditoria por contato, abaixo.

## Limites de pega de pé declarados ANTES de rodar

Base medida: no R9, a âncora (que segurava os pés em ~6–7 mm) usou **~55–58 N por pé** em média. A
força horizontal total que o chão precisa fornecer, pela estática, ficou em ~30–70 N (R7). O μ·Fn
disponível por pé é de ~280 N (0,8 × ~350 N).

| Caso | Limite por pé | k / c | Justificativa |
|---|---|---|---|
| FG60 | **60 N** | 20 000 / 300 | ≈ a força média que a âncora do R9 usou para segurar o pé: pega mínima, sem folga |
| FG150 | **150 N** | 20 000 / 300 | ≈ 2,5× isso: pega firme, abaixo do atrito disponível |
| FG300 | **300 N** | 20 000 / 300 | ≈ μ·Fn por pé: o cravo dobra a capacidade tangencial do apoio |
| FG150s | **150 N** | 60 000 / 600 | Mesmo limite do FG150, com a rigidez do V3 do R9: testa se a rigidez muda o resultado |

Referências de regressão: **R0** (sem pegas) e **H2** (só o G2 nas mãos, igual ao do R12).

## Regra nova PRÉ-REGISTRADA (vale a partir do R13; o G2 do R12 continua "parcial")

**Mecanismo fechado, para casos com pega**, quando todas estas condições valem:

1. deslocamento médio nos últimos 10 s ≥ 0,030 m;
2. escorregamento da mão < 10 mm (5 → 60 s);
3. as duas mãos em contato aos 60 s;
4. sem jitter e sem explosão;
5. **em cada contato com pega ativa** (mão E/D, pé E/D), em cada passo:
   `|tangencial do motor + força da pega| ≤ capacidade declarada da pega + μ·Fn medido`.

A cláusula util < 0,8 **sai** para casos com pega. Para o R0 (sem pega), ela continua valendo.

**Detalhes da auditoria por contato (o juiz):**

- A pega aplicada num passo é pareada com os impulsos medidos **nesse mesmo passo**.
- O sinal do relato tangencial é **sondado no próprio caso**, pela componente normal com sinal: a
  força da carga sobre a mão aponta para −X, e a do chão sobre o pé, para +Y. Até a sondagem fechar,
  a soma é feita em **pior caso** (soma de módulos). O número de passos auditados assim é registrado.
- μ da mão = 1,0 (material padrão). μ do pé = 0,8 (o menor entre pé e chão).
- **Escopo declarado:** a auditoria cobre os passos em que a pega está ativa naquele contato. Sem pega
  ativa, o tangencial é só o do motor, que impõe Coulomb sozinho.
- **Uma violação, em qualquer contato, invalida a linha.**

## Critério completo (intacto)

Deslocamento médio nos últimos 10 s ≥ 0,030 m, deslizamento máximo dos pés ≤ 5,0 mm ao longo dos 60 s
(a partir de t_settle), v_rms ≤ 0,010 m/s e ω_max ≤ 3,0 rad/s nos últimos 10 s, sem explosão, **e
pegas válidas**.

Se alguma linha passar, roda:

- sensibilidade a load_k ±10% em 60 s, com erro de modelo e com modelo perfeito;
- CPU com 3 repetições, só com 1 processo do Godot.

## Outras regras

- **Ruptura:** não é violação. É registrada, com o deslocamento e o deslizamento depois dela.
- **Regressões:**
  - R0 precisa reproduzir a queda de 12,25 mm;
  - H2 precisa reproduzir 0,0343500 m;
  - K0 precisa reproduzir solver 16, 0,0132 m e 24,5 mm.
- **Leitura dos limites de pé:** se passar com o FG60, a pega de pé necessária é modesta. Se só passar
  com o FG300, ela precisa dobrar a capacidade tangencial do apoio. O relatório dá o menor limite que
  passa.

## Pergunta aberta registrada (R14, se os pés fecharem)

Por que o braço exige ~1,75 × Fn de força tangencial na mão (R12: ~174 N tangenciais contra ~99 N de
normal na mão esquerda do G2)? E por que a mão esquerda faz quase todo o empurrão aos 60 s (99 N
contra 8 N)?

## Armadilhas

- **Convenção de sinal por par de contato.** Ela foi verificada como +1 nas mãos (R12) e +1 nos pés
  (R9). Mesmo assim, é sondada de novo em cada caso, sem herança.
- **Pega com mola rígida em pé apoiado pode gerar jitter.** Por isso há a variante FG150s, com
  rigidez maior, para ver o efeito.
- **Uma pega que segura o pé exatamente no p0 zera o "deslizamento" por construção.** O critério de
  5 mm passa a medir quanto a mola deixa o pé se mover antes de romper. Isso fica declarado: com a pega
  de pé, o critério mede a pega, não o atrito do motor.

## Fontes

- Springer, *Sports Engineering* 2023 — tração de chuteiras com cravos não obedece às leis clássicas
  de atrito; tração translacional = força horizontal para vencer a resistência entre solado e
  superfície. https://link.springer.com/article/10.1007/s12283-023-00436-2
- ISBS (Konstanz) — atrito translacional calçado-superfície (F = μ·N; força horizontal para iniciar o
  deslizamento). https://ojs.ub.uni-konstanz.de/cpa/article/view/1672/1574
- DTIC / USAF — forças horizontais estáticas que pessoas conseguem exercer em pé, conforme a tração
  disponível (parede, apoio de pé, combinações piso-calçado). https://apps.dtic.mil/sti/tr/pdf/AD0720252.pdf
- Autodesk Softimage — *Crowd Lock Feet Constraint* (travar os pés em apoio para evitar deslizamento).
  https://download.autodesk.com/global/docs/softimage2014/en_us/files/iceref_Crowd_Lock_Feet_Constraint.htm
- Unity — `Joint.breakForce` / `OnJointBreak` (ruptura por força acima do limite).
  https://docs.unity3d.com/500/Documentation/ScriptReference/Joint.OnJointBreak.html
- Fontes das rodadas anteriores: ver `README_R12.md` e anteriores.
