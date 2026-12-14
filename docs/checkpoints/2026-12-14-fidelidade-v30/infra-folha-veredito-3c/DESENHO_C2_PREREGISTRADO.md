# Desenho C2 pré-registrado — largura exata × categoria × d_vis (infra 3c)

ROSE/Hibana 0.0.10, Fidelidade V30, frente de infraestrutura de baixa
prioridade. Congelado **antes** de qualquer dado confirmatório: o desenho
canônico vive em `biblioteca/kit_folha_id.py` (`DESENHO_C2`), o hash em
`out/desenho_c2.json`, e o plano geométrico dos 180 jobs em
`out/plano_c2.json`. Mudar número depois de ver desfecho = emenda datada +
re-hash, nunca edição silenciosa. É a separação confirmatório × exploratório
que o pré-registro existe para garantir [3][4] — a estratificação por largura
da 3b foi pós-hoc e por isso **não** declarou limiar; esta é a rodada que pode
declarar.

## De onde vem (base 3b, hashes conferidos na etapa 01)

Calibração infra3 re-estratificada por largura visível (2×EDTmax da pegada):
largura 2,0 entregou 6/17 (IC95 Wilson [0,173; 0,587], peak mediano 0);
acima de 2,0 entregou 11/11. Todas as 11 falhas têm largura exatamente 2,0 —
inclusive fita fina comprida com d_vis 17,77. Pele inconclusivo (n=4).
C2 aberto: n≥20/faixa×categoria, estratificando por largura desde o desenho.

Largura aqui é o diâmetro do maior disco inscrito na pegada (2× o máximo da
transformada de distância euclidiana) — a espessura local máxima da forma, na
linhagem eixo medial/discos maximais de Blum [5][6]. Duas consequências
declaradas: (1) a medida é **quantizada** nesta grade (2,0 / 2,828 / 4,0 /
4,472…), por isso o estrato é o **valor exato**, não faixa larga — faixa 2–3
escondia o salto 2,0→2,828 na 3b; (2) o piso da definição é 2,0 (EDTmax≥1
para pegada não-vazia), então "limiar ≤2,0" significa "até o piso da grade",
e `largura_menos1` (=2×EDTmax−1, viés ~+1px registrado na 3b) vai em cada job
para leitura alternativa sem re-medir.

## Estratos e n

| eixo | níveis |
|---|---|
| largura exata | 2,0 · 2,828 · 4,0 |
| categoria | borda (pegada encosta no fundo) · pele (inteira sobre o corpo) |
| d_vis | [6,10) · [10,14) · [14,∞) px |
| n | **30 por estrato primário** largura×categoria (6 estratos), 10 por célula d_vis dentro do estrato; **180 jobs** confirmatórios |

Categoria é definida pela pegada medida contra o fundo, não pela intenção —
como na spec infra3. d_vis é sub-estratificação balanceada (10/10/10) e
covariável: célula n=10 é **descritiva** (IC largo declarado), a inferência
primária é o estrato n=30. Nuisance balanceada por slot: vista frente/costas,
forma (cápsula/elipse/arco), subfamília (borda fora/dentro; pele
sombra/fronteira), dose pele ΔY ∈ {±0,08; ±0,16} (2× e 4× tau). Hospedeiro é
o rótulo majoritário realizado (cabeça/cabelo excluídos do desenho — frentes
rosto/círculo não são tocadas nem calibradas aqui).

## Desfecho (congelado, herdado da spec infra3)

`entregue` = blob top-5 do comparador com peak `max_local` > tau 0,04 e bbox
sobrepondo a bbox da pegada ±2px. Gate `max_local` tau 0,04 por par; sugestão
automática nunca aprova; Lucas/PC/S25 é o portão final.

## Critérios de decisão (dois, nomeados, sem misturar)

1. **Herdado** (continuidade C2 infra3): taxa observada ≥0,95 no estrato —
   com n=30, ≥29/30. É critério de triagem, e o poder/IC abaixo mostra o que
   ele vale: 19/20 (n=20 herdado original) tem limite inferior
   Clopper-Pearson bilateral 0,751 — **não** demonstra POD 95% a 95% de
   confiança. Wilson é o IC de reporte (cobertura perto do nominal mesmo em
   n pequeno); Clopper-Pearson é o conservador com garantia [2].
2. **Forte90** (afirmação com confiança, análogo a90/95 do POD hit/miss
   [1]): 30/30 ⇒ limite inferior CP unilateral 95% = 0,905 ≥ 0,90 — "POD
   ≥90% a 95% de confiança" naquele estrato. Demonstrar POD ≥95% a 95%
   pediria 59/59, ou 93 com ≤1 falha, ou 124 com ≤2 (success-run [7]) —
   custeado em `out/poder_ic.json`, **não** é o critério desta rodada.

**Limiar confiável** = menor largura em que borda **e** pele passam no
herdado **e** a largura seguinte não reprova feio (taxa agrupada
borda+pele ≥0,90; guarda de monotonicidade). Não-monotono ⇒ nenhum limiar
declarado, anomalia reportada, e a leitura principal passa ao modelo
secundário. Forte90 é reportado por estrato ao lado, sem virar limiar
silencioso. Multiplicidade: 6 estratos; a afirmação forte reporta também CP
com alpha/6 (Bonferroni).

## Poder (medido em `out/poder_ic.json`, simulação seed fixa 4000 reps)

Poder do herdado por estrato: se a POD verdadeira for 0,90, n=30 passa com
probabilidade 0,184; se 0,95, 0,554; se 0,99, 0,964. Simulação da decisão
inteira (limiar): cenário A "salto 3b" (POD 0,35 em 2,0; 0,97 em 2,828; 0,99
em 4,0) declara limiar 2,828 com prob. ≈0,59, declara 4,0 (conservador)
≈0,38, sem limiar ≈0,03. Cenário B gradual (0,90/0,85 em 2,828) quase nunca
declara 2,828 (≈0,01) — o desenho não inventa limiar onde a POD é morna.
Cenário D tudo 0,90: falso limiar em algum nível ≈0,07. Leitura honesta: o
erro típico do desenho é declarar limiar **maior** que o verdadeiro, não
menor; quem quiser POD≥95% demonstrada paga o n do success-run.

## Gerador (aceitação só por geometria, pré-desfecho)

Figura procedural do espelho refcompare (ID verdadeiro, nenhum asset do
produto). Cada job planta uma pegada (cápsula/elipse/arco) e **mede**
foot/d_vis/largura/categoria; aceita só se largura = alvo exato (tol 0,01),
d_vis na faixa, categoria certa, 1 componente, margem ≥3px. Rejeitado nunca
chega ao comparador — não há seleção por desfecho. Determinístico por seed
textual (`c2-3c-confirmatorio-v1`): mesmo seed+slot ⇒ mesmo job. Piloto de 18
jobs em namespace separado (`c2-3c-piloto-v1`), excluído do confirmatório,
só prova gerador+pipeline.

Dose é parte do desenho, não detalhe: POD sem dose declarada não significa
nada. Borda fora/dentro tem dose inerente (flip de silhueta); pele tem ΔY
declarado. O limiar que sair vale **nestas doses** e nesta figura — transferir
para a malha real exige o passe de ID real e defeito plantado na malha
(receita), não extrapolação.

## Regras de execução e desvio

- n fixo, sem olhar intermediário confirmatório; checkpoint retoma sem refazer.
- Inválido (crash do comparador, pegada divergente do plano): substitui pelo
  próximo da stream de seeds do estrato, conta e reporta. Exclusão por
  desfecho proibida.
- Secundários pré-declarados: logística POD ~ largura + log(d_vis) +
  categoria + dose; peak (sinal contínuo, análogo â-vs-a de [1], mais
  eficiente que hit/miss) vs largura; células d_vis descritivas.
- Qualquer desvio vira emenda datada neste arquivo + re-hash do desenho,
  com o confirmatório já coletado declarado como tal.

## Referências

[1] MIL-HDBK-1823A, *Nondestructive Evaluation System Reliability
Assessment* — POD hit/miss, a90/95, ≥60 sítios hit/miss; resumo e discussão
em Knopp et al., *Considerations for Statistical Analysis of NDE Data:
Hit/Miss Analysis*, E-J. Adv. Maint. 4(3), 2012.
https://www.jsm.or.jp/ejam/Vol.4No.3/AA/AA45/AA45.pdf e
https://rd.springer.com/article/10.1007/s10921-019-0628-z
[2] Agresti & Coull, *Approximate is Better than "Exact" for Interval
Estimation of Binomial Proportions*, Am. Stat. 52(2), 1998 — Wilson perto do
nominal, Clopper-Pearson conservador. https://math.unm.edu/~james/Agresti1998.pdf
[3] Nosek et al., pré-registro separa confirmatório de exploratório;
síntese em https://www.edgepedia.org/study-preregistration
[4] Pré-registro: hipóteses, n, regra de parada e plano de análise antes dos
dados. https://metricgate.com/blogs/pre-registration-why-it-matters/
[5] Blum (1967), eixo medial = centros dos discos maximais inscritos;
transformada de distância e espessura local:
https://visionbook.icsgen-ai.org/part-1-image-processing/module-06-morphology-binary-shape/section-6.5.html
[6] Coeurjolly, *Fast and Accurate Approximation of Digital Shape Thickness
Distribution*, CVIU 116(12), 2012.
https://perso.liris.cnrs.fr/david.coeurjolly/publication/dcoeurjo-cviu-2012/dcoeurjo-cviu-2012-lowres.pdf
[7] Success-run / zero-failure: n=⌈ln(1−C)/ln(R)⌉; 59 sem falha demonstra
R=95% a C=95%. https://jchtrade.com/tools/sample-size-calculator-attribute
