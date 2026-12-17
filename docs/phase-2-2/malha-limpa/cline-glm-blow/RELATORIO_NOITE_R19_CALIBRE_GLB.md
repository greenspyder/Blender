# Rodada 19 — Calibre do canal vaginal via script GLB reproduzível

- Base: HEAD 1759b24 (branch rose/menu-v2), 2026-12-17 ~06:40 -03.
- Nota de recuperação: a tarefa do GLM foi abortada por outro cliente durante os polls de cruzamento (mesmo padrão da R8). O estado persistido foi inspecionado e as conclusões abaixo vêm dos logs/cruzamentos gravados no scratch ~/blow-scratch/r19/.
- Script versionado: tools/alargar_canal_glb.py (pygltflib instalado via pip; alarga a malha canal.vaginal radialmente em torno da centerline medida na R3 — entry y 0.9575, eixo quase vertical; alvo parametrizável por argumento, padrão raio mínimo 53mm = peça 48 + margem 5; nunca sobrescreve o GLB de entrada).
- Validação em cópia (hibana_alargado.glb no scratch): a sonda ANTES reproduziu exatamente os números da R3 (t00 853, t25 538, t50 573 cruzamentos) — sonda validada. DEPOIS do alargamento uniforme para 53mm: t00 1110, t25 1159, t50 1102. Os cruzamentos SUBIRAM ~2x nas 3 fases: a parede alargada encontra os flancos/base da peça em mais lugares.
- Decisão: NÃO aplicar no GLB do repo (critério era perto de zero; o resultado foi o oposto). GLB do repo intocado; a peça continua sem encolher (raio 48mm).
- Caminho seguinte concreto: alargar só a seção profunda do tubo (ou seguir raio-alvo por anel = raio da peça naquela profundidade + margem pequena, a partir de tabela medida da peça), remedindo por fase. O script já aceita o alvo por argumento — falta a tabela raio×profundidade.
- Testes rápidos: testes.log presente no scratch da rodada; não relido após o abort (não afirmo PASS sem reler).
- Custo: não exibido pelo Cline nesta rodada.
