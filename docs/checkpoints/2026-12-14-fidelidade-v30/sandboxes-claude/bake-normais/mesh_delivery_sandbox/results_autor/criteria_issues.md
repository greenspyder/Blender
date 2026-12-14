# Critérios mal especificados ou ambíguos — registrados, NÃO reescritos

O lock (`criteria_lock.json`) continua válido: nenhum número nem definição de `criteria/` foi alterado
depois do travamento. Os vereditos do checklist usam a letra da regra. Os desvios abaixo foram percebidos
ao rodar e ficam aqui para a próxima rodada decidir. Correções de bug de medição (não de critério) também
estão listadas, com o efeito no número.

## 1. A1a / A2c — a métrica mistura erro de bake com serrilhado de rasterização
A definição pré-registrada compara "antes" com supersampling 4×4 e "depois" sem supersampling. Nas bordas
de material que não caem numa aresta da malha (a borda pele/acessório em h=0.9 passa no meio de uma
fileira de quads), o "depois" fica com degraus e o "antes" com gradiente. O pior erro local (18,3/255) está
exatamente nessa borda, não no conteúdo assado.
- Veredito oficial: **FALHA** (p99 19, max_local8 18,3).
- Diagnóstico com o mesmo SS dos dois lados (não é critério): p99 2, max_local8 2,94. Isso isola o erro do
  bake, que fica dentro do limite numérico.
- Proposta para a próxima rodada: dois itens separados, "erro de bake" (mesmo SS) e "serrilhado de borda
  de material" (exigir bordas de material em arestas da malha).

## 2. B3 — a regra não diz qual técnica, e o limite de gradiente parece abaixo do físico
Avaliada com a técnica escolhida, declarada antes de rodar (`B1_chosen_technique = region_sphere`, faixa
0,06 rad, padrão do código). O gradiente máximo de luminância na linha central já é 0,09/px com normais
suaves em geometria **sem** sulco (G=0). Com qualquer sulco geométrico ele fica entre 0,12 e 0,21. Só a
cápsula (0,016) fica abaixo de 0,05, e ela tira a separação da luz e perde em B1 (R=0,92). Ou seja, o limite
0,05 mede a borda do próprio sulco, não um vinco artificial. Fica registrado; o veredito segue **FALHA**.

## 3. B4 — contagem de ilhas inclui pontinhos de 1–3 px
A definição oficial conta todos os componentes conexos. O código chegou a ter um filtro "< 4 px" que não
estava pré-registrado. Ele foi **removido do veredito** antes da rodada final e ficou só como diagnóstico.
Mesmo com o filtro, o resultado é 2 ilhas (> 1): **FALHA** nos dois casos.

## 4. C1 — "p95 de ângulo no LOD1" é ambíguo (por vértice ou por pixel)
O LOD por subconjunto de vértices (como o meshoptimizer faz) mantém as normais exatas nos vértices que
ficam. Por vértice, o p95 daria 0 trivialmente. A rodada mediu **por pixel, na região das massas**.

## 5. Correspondência de vértices para o desvio de normal
`CRITERIA.md` diz "posição+UV quantizados". Com normais planas, vários cantos dividem a mesma chave. A
simulação usa correspondência por canto (o exportador simulado preserva a ordem das faces). O lado Godot
usa chave posição+UV e escolhe a normal mais próxima entre os candidatos.

## 6. B1b — a redondeza R é medida contra a intenção "esfera-proxy"
`round/transfer_sphere` dá R = 1,0 por construção. R mede o quanto a leitura se aproxima da intenção de
esfera, não uma redondeza absoluta.

## Correções de bug de medição feitas durante a rodada (não alteram critério)
- O "antes" de A1/A2 usava a cor azul do acessório como função de h. A atribuição de material real é por
  face. Corrigido para refletir o material autorado. Efeito: max_local8 oficial foi de 10,8 para 18,3 (piorou).
- B4: a referência de serrilhado passou a ser "mesma geometria com normais de esfera", como diz
  `CRITERIA.md`. Antes era sempre a geometria redonda.
- A3 geométrico: a quantização de posição passou a usar uma AABB de personagem (1 m), não a do retalho de
  teste. Sem isso, 8 bits pareciam inofensivos.
