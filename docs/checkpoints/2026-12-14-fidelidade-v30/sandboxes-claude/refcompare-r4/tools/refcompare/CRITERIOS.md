# Critérios pré-registrados — comparador de referência

Escrito em 2026-12-13, antes de qualquer execução. Não muda depois que os casos de teste (held-out) rodarem.
Se algo for alterado depois, a mudança vai para a seção "Desvios" no fim, com data e motivo, e o veredito
vale pela versão original.

## Protocolo

- **Conjunto de desenvolvimento (DEV)**: casos D1–D6. Podem ser usados para ajustar limiares e regras.
- **Conjunto de teste (TESTE, held-out)**: casos T0a–T7. Defeitos em regiões, tamanhos e enquadramentos
  diferentes dos do DEV. Rodam uma única vez, com o código congelado. O veredito é dado só pelo TESTE.
- Entradas: referência RGBA (alfa = cobertura) + mapa de rótulos da referência (passe de ID);
  candidata RGBA + mapa de rótulos da candidata (passe de ID). Todas procedurais, geradas pelo próprio sandbox.
- Duas vistas por caso (frente e costas). Discrepâncias das duas vistas são unidas por (região, tipo).

## Limiares declarados antes de rodar

| Símbolo | Valor | Significado |
|---|---|---|
| e(p) | — | diferença de luminância por pixel, após alinhamento; na faixa de borda (alfa entre 0,02 e 0,98 em qualquer imagem, dilatada 1 px) usa a diferença tolerante simétrica (mín. na vizinhança 3×3) |
| e_w(p) | — | média de e numa janela 5×5 ("erro local") |
| τ_vis | **0,04** | erro local acima disso = diferença visível |
| τ_sil | **1,5 px** | desvio de silhueta acima disso = silhueta visivelmente dentro/fora |
| Diferença zero visível | — | max e_w ≤ τ_vis **e** max \|desvio de silhueta\| ≤ τ_sil |
| Margem do caso limpo | — | max e_w nos casos limpos ≤ τ_vis/2 = 0,02; se não, o limiar é declarado inválido |

## Critérios de veredito (TESTE)

| # | Critério | Passa se |
|---|---|---|
| C1 | Falso negativo | todos os defeitos plantados detectados: existe discrepância com a **região certa** cujo blob toca a máscara verdadeira do defeito (dilatada 4 px) |
| C2 | Falso positivo | casos limpos T0a, T0b, T0c produzem **0** discrepâncias; nos casos com defeito, discrepâncias que não tocam nenhum defeito plantado contam como FP e precisam ser 0 |
| C3 | Ordenação | no caso T7 a ordem por impacto é exatamente massa_menor (nádega E) > vinco (barriga) > farpa (cabeça); e coincide com a ordem do oráculo (massa de erro medida sem alinhamento, com a máscara verdadeira) |
| C4 | Alinhamento | nos casos limpos, erro do transform recuperado: translação ≤ 0,5 px, escala ≤ 0,5 %, rotação ≤ 0,2° |
| C5 | Tipo | tipo correto em ≥ 80 % dos defeitos plantados do TESTE |
| C6 | Direção | massa_menor → "menor"; massa_deslocada → direção plantada (mais alto/baixo ou mais separado/junto) correta |
| C7 | Tamanho mínimo | vinco de 15 px detectado (T1) |

Taxas FP/FN são reportadas como contagens e frações sobre o TESTE.
O veredito é PASSA somente se C1–C7 passarem todos, pela letra.

## Casos

DEV (ajuste permitido):
- D1 limpo, câmera (tx=+6,3, ty=−3,8, s=1,025, θ=+1,2°)
- D2 vinco 40 px na barriga
- D3 massa menor: peito E −15 % nos raios
- D4 massa deslocada: nádega D 10 px para baixo
- D5 farpa 8 px na coxa E
- D6 dobra (entalhe 6 px) no braço D

TESTE (congelado):
- T0a limpo, câmera (tx=−9,1, ty=+5,6, s=0,97, θ=−1,7°)
- T0b limpo, só jitter subpixel (tx=+0,37, ty=−0,61)
- T0c limpo, câmera grande (tx=+18, ty=−14, s=0,92, θ=+2,5°)
- T1 vinco 15 px no peito D
- T2 vinco 120 px na coxa D (diagonal)
- T3 massa menor: coxa D −10 % nos raios x/z
- T4 massa deslocada: peito D 6 px para fora (mais separado)
- T5 farpa 6 px no braço E
- T6 dobra (entalhe 5 px) na coxa E
- T7 múltiplo: massa menor nádega E −12 % + vinco 60 px na barriga + farpa 5 px na cabeça

Câmera dos casos com defeito (também congelada): D2–D6 usam a câmera de D1; T1–T6 usam a câmera de T0a;
T7 usa a câmera de T0c. Ou seja, todo defeito é medido através do alinhamento, nunca com câmera idêntica.

Impacto = soma de e_w sobre os pixels do blob (massa de erro, unidade "px × contraste").
Na união das vistas, o impacto de uma discrepância é o da vista em que ela é maior.

## Desvios

Todos feitos durante o ajuste no DEV, **antes** da única execução do TESTE. Nenhum limiar numérico
(τ_vis, τ_sil, margem, C1–C7) foi alterado.

1. **Definição de e(p) na faixa de borda** — o documento dizia "mínimo na vizinhança 3×3". Em D1 (limpo)
   isso deu falso positivo no vão de 3 px entre as canelas: a reamostragem bilinear cria valores intermediários
   que não existem na referência. Passou a ser **tolerância por intervalo**: erro = distância de C(p) ao intervalo
   [mín, máx] de R na 3×3, e vice-versa (simétrico).
2. **Faixa de borda** — além de alfa entre 0,02 e 0,98, inclui pixels com degrau de luminância
   (maior diferença central) > 0,05 por px em qualquer imagem: bordas internas de oclusão (ombro sobre tronco,
   queixo, joelho) também geravam falso positivo em D1.
3. **DEV ganhou D7** (vinco de 15 px na barriga, câmera de D1), para garantir que a tolerância não apaga
   vinco fino. O TESTE não mudou.
4. **Gerador**: o vinco passou a existir só na superfície frontal (antes atravessava o corpo e aparecia
   nas costas — fisicamente errado).
5. **Alongamento do blob** passou a ser medido nos momentos do erro bruto e(p) pesado por e, não no blob
   borrado pela janela 5×5 (que inflava a largura).

---

## Rodada 2 (pré-registrada em 2026-12-13, depois do veredito v1 = NÃO PASSA e antes de escrever o código v2)

Veredito v1 (TESTE T0a–T7) permanece registrado em `results/python_mirror/VEREDITO_v1_TESTE.md`: NÃO PASSA
(C1 e C3: a farpa de 5 px da cabeça, desenhada por cima do cabelo, gerou blob no lugar certo, mas foi
atribuída à região "cabelo" e tipada como "sombreamento").

Mudanças v2 (decididas pelo diagnóstico, sem olhar novos casos):
1. **Região do blob** (texto corrigido antes de qualquer execução v2 — a primeira redação, "rótulo da candidata
   mais frequente entre os pixels que mudaram", quebraria massa menor interna: quando o peito encolhe, quem
   "invade" é o tronco revelado; localmente, farpa da cabeça sobre o cabelo e fenda no cabelo revelando a cabeça
   são os mesmos pixels, e só a forma da invasão os distingue). Regra: se há passe de ID da candidata, para cada
   rótulo L ≠ fundo que **ganhou** pixels dentro do blob (labC = L, labR ≠ L), mede-se a invasão como na farpa
   (P = maior distância até a região L da referência; largura média = área/P). Se alguma invasão for estreita
   (P ≥ 2,5 px e P ≥ 1,5 × largura), a região do blob é esse L (o de maior P). Senão, a região é a mais
   frequente da referência, como no v1.
2. **União entre vistas**: uma entrada da mesma região vinda de outra vista, com impacto < 25 % da maior
   entrada daquela região, é dobrada na maior ("também visível na vista X") em vez de virar item separado.

Os critérios C1–C7 e os limiares não mudam. Rodar v2 em T0a–T7 é **pós-hoc** e não vale como veredito.

Novo conjunto TESTE-2 (held-out, congelado agora; vale para o veredito v2):
- T8  limpo, câmera (tx=+3,3, ty=+11, s=1,06, θ=−0,8°)
- T9  farpa 4 px da cabeça por cima do cabelo, lado direito da imagem, linha 70 (câmera T8)
- T10 farpa 6 px no antebraço D, linha 250, para fora (câmera T8)
- T11 massa maior: barriga +8 % nos raios (câmera T8) — tipo esperado massa_maior, direção "maior"
- T12 múltiplo (câmera T0c): massa deslocada coxa E 6 px para baixo + vinco 25 px no braço D +
  farpa 5 px no peito E apontando para o centro (por cima do tronco).
  Ordem esperada: massa_deslocada > vinco > farpa. Direção esperada da coxa: "mais baixo".
C3 em TESTE-2 usa T12. C7 não se aplica a TESTE-2 (não há vinco de 15 px); conta como já coberto pelo v1.

---

## Rodada 3 (pré-registrada em 2026-12-13, depois do veredito v2 = NÃO PASSA, antes do código v3)

Veredito v2 (TESTE-2) registrado em `results/python_mirror_v2/VEREDITO_v2_TESTE2.md`: NÃO PASSA.
Diagnóstico: (a) a câmera de T8 corta os pés para fora do quadro; o comparador tratou "fora do quadro" como
"vazio" e acusou os pés — bug de enquadramento, não de forma; (b) a farpa de 5 px pele-sobre-pele (T12) tem massa
de erro de oráculo 0,31, no limite de τ_vis; depois da reamostragem cai abaixo — teto de contraste, declarado,
sem correção nesta rodada.

Mudança v3 (única):
- **Máscara fora-do-quadro**: pixel p é "fora do quadro" se a posição mapeada na candidata cai a menos de 2 px
  da borda da imagem candidata (ou fora dela). Nesses pixels e = 0, sem blob, sem amostra de silhueta, e as
  estatísticas de região usam só pixels dentro do quadro nas duas imagens. O relatório declara, por vista,
  quantos pixels do corpo de referência ficaram fora do quadro e de quais regiões.
- No alinhamento, pixel fora do quadro custa 0,5 × α_R(p) (em vez de |α_R − 0|), para que o corte não puxe o
  ajuste e para que empurrar o corpo para fora do quadro não seja "barato".

Novo conjunto TESTE-3 (held-out, congelado agora; vale para o veredito v3):
- T13 limpo, câmera com corte nos pés (tx=−2, ty=+14, s=1,05, θ=+0,6°)
- T14 limpo, câmera com corte na cabeça (tx=+4, ty=−16, s=1,04, θ=+1,0°)
- T15 vinco 30 px na barriga, câmera T13
- T16 massa menor peito D −12 % (raios), câmera (3,3, 11, 1,06, −0,8) — a de T8
- T17 múltiplo, câmera T13: farpa 6 px na coxa D (para fora, linha 330) + massa menor braço E −10 % (raios x/z)
  + vinco 20 px na coxa E. C3 em TESTE-3: a ordem obtida tem de ser igual à ordem do **oráculo**
  (sem ordem adivinhada por mim).
C1, C2, C4, C5, C6 como antes (C6: T16 "menor", T17 braço E "menor"). C7 não se aplica.

---

## Rodada 4 (pré-registrada em 2026-12-13, antes de qualquer código v4)

Veredito v3 (TESTE-3) permanece: NÃO PASSA (braço E −10 %, invisível até para o oráculo).

### Regra de visibilidade (decide o que é exigido; vale para o veredito v4)
Para cada defeito plantado, V = maior pico de e_w do **oráculo** entre as duas vistas (render da verdade com câmera
idêntica, só aquele defeito, mesmo e(p)/e_w do comparador, sem alinhamento).
- **visível**: V ≥ 0,05 (= 1,25 × τ_vis) → detecção **exigida** (C1), tipo conta para C5, direção para C6.
- **zona de limiar**: 0,04 ≤ V < 0,05 → não exigido, não penaliza; resultado registrado.
- **abaixo do visível**: V < 0,04 → não exigido, não penaliza; se o comparador o reportar, vira
  "detectado acima do controle" (não é falso positivo, porque o defeito existe).
A faixa de guarda de 25 % existe porque, perto do limiar, o pico depois do alinhamento já se mostrou diferente do
oráculo em até ~2×.

### Regra de supressão de secundários (v4)
- S0: só com passe de ID da candidata. Sem passe, nada é suprimido (declarado no relatório).
- S1: invasão estreita (farpa/dobra e atribuição de região por invasão) passa a exigir também **largura média
  ≥ 1,0 px**. Uma fita de oclusão de 1 px não é farpa.
- S2: primários possíveis = discrepâncias de tipo massa_deslocada / massa_maior / massa_menor. Uma discrepância B
  é **secundária de A** se: (a) região(B) ≠ região(A); (b) impacto(B) < impacto(A); (c) B não é farpa nem dobra;
  (d) ≥ 20 % dos pixels dos blobs de B mudaram de rótulo (labR ≠ labC); (e) ≥ 50 % desses pixels envolvem a região
  de A (labR = A ou labC = A). Havendo mais de um A possível, vale o de maior impacto.
- Secundárias saem da lista principal e vão para a lista "secundarios", com "causa" = A. Nada é apagado.

### Critérios de veredito v4 (TESTE-4)
- C1: todo defeito **visível** detectado na lista principal, com a região certa.
- C2: 0 falsos positivos na lista principal (item que não toca nenhum defeito plantado).
- C3: em T28, a ordem dos defeitos visíveis detectados = ordem do oráculo.
- C4: alinhamento nos limpos (T18, T19): ≤ 0,5 px, ≤ 0,5 %, ≤ 0,2°.
- C5: tipo correto em ≥ 80 % dos defeitos visíveis (em T27, sem passe de ID, o tipo esperado é "sombreamento").
- C6: direção correta nos defeitos visíveis com direção esperada.
- C8: **secundários falsos restantes = 0** na lista principal (item que toca um defeito plantado, mas com região
  diferente da de todo defeito que toca). A contagem antes da supressão também é reportada.
- Margem do caso limpo: max e_w ≤ 0,02.
Veredito PASSA só se todos passarem.

### DEV-4 (ajuste permitido)
D1–D7 como antes; D8 = configuração do antigo T4 (peito D 6 px para fora, câmera T0a); D9 = antigo T12 (câmera
T0c); D10 = antigo T3 (coxa D −10 % x/z, câmera T0a).

### TESTE-4 (held-out, congelado agora)
Câmeras: CAM_T18 = (tx=+38, ty=+12, s=1,03, θ=−1,2°) — corte lateral e nos pés; CAM_T19 = (−6, −12, 1,05, +1,8°) — corte
na cabeça.
- T18 limpo, CAM_T18
- T19 limpo, CAM_T19
- T20 limiar: vinco 15 px na barriga, profundidade 0,10 (mesmo traçado de D7), CAM_T18
- T21 limiar: massa menor coxa E, raios x/z × 0,94, CAM_T18
- T22 limiar: farpa 7 px pele sobre pele, peito E → tronco, linha 178, CAM_T18
- T23 deslocamento com vizinho: peito E 5 px para fora (dx = +5), CAM_T18 — direção "mais separado"
- T24 deslocamento com vizinho: coxa D 7 px para baixo, CAM_T19 — "mais baixo"
- T25 deslocamento com vizinho: braço D 4 px para fora (dx = −4), CAM_T18 — "mais separado"
- T26 volume interno com passe de ID: peito E × 0,90 (todos os raios), CAM_T19 — "menor"
- T27 o mesmo, **sem** passe de ID da candidata — tipo esperado "sombreamento"; direção não exigida
- T28 múltiplo, câmera T0c: nádega E 6 px para baixo + vinco 25 px na coxa D ((95,330)→(103,353,7))
  + farpa 4 px no braço E (linha 200, para fora). C3 pela ordem do oráculo; C6 nádega E "mais baixo".

### Resultado v4 (registrado após a única execução do TESTE-4)
NÃO PASSA (C1, C6, C8) — `results/python_mirror_v4/VEREDITO_v4_TESTE4.md`. Nenhum critério ou limiar foi alterado.
Ajuste cosmético no script de veredito (texto do C5), antes de rodar o TESTE-4, sem efeito no resultado.
