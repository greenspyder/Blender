# Relatório — infra 3c: desenho C2 pré-registrado + gerador + biblioteca única

Scratch, sem integração/commit/push/fetch/clone, `proj-hibana`/protegidos e
frentes prioritárias intocados. Baixa prioridade declarada: nenhum render do
corpo foi executado nem travado (etapa 01 registrou 27 processos Godot de
render vivos de outras frentes — janela exclusiva inexistente); peito H16
perfeito não foi tocado. Nasceu pelo gerador kit v3 (`gerar_frente/3`),
`--validar . --estrito` ok, biblioteca de checkpoint única não copiada.
Demo/piloto sintético ≠ print do jogo; Lucas/PC/S25 segue portão final.

## Fontes conferidas (01_fontes)

Base 3b por sha256 integral: RELATORIO
`a42759ea052d27bcb8a1b118150afe18e7a107740f76759beb576526781fd0da`, RECEITA
`56e59f71adb81c1972034d141aa0c52fb23fb0b61174ddb2a5872c644f6c5f41`, ADOÇÃO
`7d2bdc09565efd57cacbc2000520e6ae625949a9b56c741ffa0dc6646c1a5e7a`, MANIFESTO
`a4450f696db2935fdd3278388bdbeb9600b7291f63aeb91e1ee7b4b121bde40f`; manifesto
3b íntegro **18/18**. Calibração herdada: largura 2,0 entregou 6/17, acima de
2,0 entregou 11/11, falhas inclusive com d_vis 17,77, pele inconclusivo,
C2 aberto n≥20/faixa×categoria, passe de ID real preparado não executado.

## Desenho pré-registrado (02_desenho_poder)

`DESENHO_C2_PREREGISTRADO.md` legível + desenho canônico em
`biblioteca/kit_folha_id.py` com hash em `out/desenho_c2.json`
(`2693f2d21d818c9cb89fad08c00dc806b0ac33ee899931b686507bb98a4dcbf2`).
Estratos: largura exata {2,0; 2,828; 4,0} × categoria {borda, pele} ×
d_vis {[6,10); [10,14); [14,∞)}, n=30 por estrato primário (10/célula d_vis),
**180 jobs**. Desfecho congelado: top-5, peak `max_local`>0,04, bbox sobrepõe
pegada ±2px. Dois critérios nomeados sem misturar: **herdado** taxa ≥0,95
(≥29/30, continuidade C2) e **forte90** 30/30 ⇒ CP inferior unilateral 95%
0,905 (análogo a90/95). Limiar = menor largura com borda+pele no herdado e
guarda de monotonicidade na largura seguinte (agrupada ≥0,90).

Poder/IC medidos (`out/poder_ic.json`): herdado n=30 passa com prob. 0,184 se
POD verdadeira 0,90; 0,554 se 0,95; 0,964 se 0,99. O n=20 herdado original
(19/20) tem CP inferior bilateral 0,751 — não demonstra POD 95% a 95% (isso
pede 59/59, 93 com ≤1 falha, 124 com ≤2). Simulação da decisão (4000 reps,
seed fixa): cenário salto-3b declara limiar 2,828 com prob. ≈0,59, 4,0
(conservador) ≈0,38, sem limiar ≈0,03; cenário gradual quase nunca declara
2,828 (≈0,01); tudo-0,90 gera falso limiar ≈0,07. Erro típico do desenho é
limiar maior que o verdadeiro, não menor.

## Gerador determinístico e plano (03_gerador_plano)

`out/plano_c2.json`: **180/180 jobs, 0 falhas de aceitação**, 30/estrato,
10/célula. Aceitação só por geometria medida pré-desfecho (largura exata,
categoria pela pegada, faixa d_vis, 1 componente, margem ≥3px); seed textual
determinística, retomável por job (cache atômico chaveado pelo hash da
biblioteca). Tentativas de aceitação: 9.533 no total, máx. 1.673 num job
(elipse dentro longa em largura 2,0/d_vis≥14 — fita fina comprida abraçando a
silhueta é o caso geométrico duro; colocação guiada por normal da borda e
orientação vertical para fitas longas derrubou o pior caso de 4.294 para
dezenas/centenas na maioria dos slots). Realizado: vista 90/90 frente/costas;
forma cápsula 72/elipse 54/arco 54; subfamília fora 54/dentro 36, sombra
54/fronteira 36 (balanceamento por slot é 60/40, declarado, não 50/50);
hospedeiro `outros` 66/180 e peito só 2/180 — região peito fica
sub-representada no plano, limite registrado para a leitura por região.
Piloto `out/plano_piloto.json`: 18/18, namespace de seed separado, excluído.

## Auditoria de adoção do manifesto (04, somente leitura)

Método limitado e declarado em `out/auditoria_adocao.json` (dirs de topo do
scratch, nomes conhecidos de manifesto, marcadores só em dirs recentes;
manifesto com outro nome/caminho não é visto). Snapshot: 855 dirs, 97 com
`front.json`, 48 manifestos encontrados — **só 1 é manifesto de folha**
(o demo da infra3, `frente/out/manifesto_demo.json`, estrito ok) e o único
dir recente com marcadores de adoção é a própria 3b. Leitura: **nenhuma
frente prioritária adotou ainda** o manifesto de folha dentro do método da
auditoria; os outros 47 manifestos são de outro tipo (slot/decisão/pacote).
Nada foi tocado/migrado; adoção continua sendo copiar o snippet da receita
quando a frente montar a folha. Controle positivo: exemplo 3b estrito ok.

## Testes e piloto (05_testes): 35/35

Estatística com valores conhecidos (Wilson 6/17 da 3b, CP 19/20, success-run
59/93/29), exemplo 3b estrito ok + 9 negativos recusados (hide `body_010*`/
incompleto, com roupa, DIAG, sem motivo, célula sem ID/ausente, vistas vazio,
referência sem ID), conferidor de ID x16/cru positivo + 3 negativos,
gerador determinístico (regenerar == plano), as 4 subfamílias sintetizadas,
decisão `analisar` em dados sintéticos (limiar/não-monotono), C1 idênticos
0 discrepâncias frente/costas.

Piloto no comparador real (18 jobs, **excluído do confirmatório, não é
evidência C2**): entregues 12/18. Borda-fora entregou 9/9 em todas as
larguras (peak 0,060–0,322) — silhueta nova com Y de pele é sinal forte, mais
fácil que a massa da calibração infra3, cujas falhas tinham peak 0 na banda
de tolerância; dentro é a subfamília mais próxima da massa menor real.
Pele-sombra na dose do piloto (ΔY +0,08, slot 0): largura 2,0 e 2,828 não
entregaram (`max_local` 0,023–0,039 < tau), largura 4,0 entregou
(0,041–0,064). Leitura permitida do piloto: pipeline ponta a ponta funciona
e **dose manda** — por isso dose é fator balanceado do desenho e covariável
do secundário, e o limiar que sair vale nas doses declaradas. Nenhum critério
foi ajustado por causa do piloto (desenho congelado na etapa 02, antes).

## Biblioteca única e receita

`biblioteca/kit_folha_id.py` consolida num arquivo só: validar manifesto
(normativo+estrito, sem importar código de outra frente), conferir passe de
ID, desenho/poder, gerador, análise. CLI `validar --estrito` é o caminho de
adoção. `RECEITA_C2_E_PASSE_ID.md`: execução do C2 (sem Godot, CPU em janela
livre) e do passe de ID real (Godot, janela exclusiva) — **ambos pendentes
declarados**, passe de ID real não executado nesta frente.

## Limites honestos e aprendizado

- C2 continua aberto até executar os 180 em janela livre; este relatório não
  declara limiar de largura nenhum.
- Limiar da figura procedural nas doses declaradas não transfere sozinho para
  a malha real: exige passe de ID real + defeito plantado na malha.
- Balanceamento por slot realiza 60/40 em forma/subfamília e hospedeiro
  `outros` domina; leitura por região/subfamília é secundária e limitada.
- Contenção mediu o custo real: plano levou 870s de parede e testes 742s sob
  dezenas de frentes/Godots concorrendo (nice 10, 1 processo) — em janela
  exclusiva é trabalho de minutos; checkpoint+cache provaram retomada sem
  refazer job pronto nas interrupções desta frente.
- Armadilha registrada: fita fina comprida (largura 2,0, d_vis≥14) é
  geometricamente rara de plantar abraçando a silhueta; sem colocação guiada
  por normal/orientação, a aceitação vira força bruta de milhares de tentativas.
