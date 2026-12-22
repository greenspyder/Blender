# Raio-X: peça visível dentro (2026-12-22)

Base: `bcfad53c`. Julgamento de Lucas (06:24 BRT): "Nao vejo a
peca la dentro." Folha: `folha_raio_x_peca_2026-12-22.jpg`
(base raio-X / atual raio-X / atual normal; funda t=1,40 +
retirada t=0,95; mesma câmera/luz/ciclo, zoom na cabeça; sem
frame de referência de raio-X equivalente — declarado).

## Causa provada

O tubo `canal.garganta` desenhava com `no_depth_test`,
`render_priority` 4 e alfa 0,32 por cima de tudo, enquanto a
peça inserida é opaca e ocluída pela cabeça: o tubo lia placa
rosa e a peça dentro não existia na imagem. Render do raio-X é
runtime (física × pose), não forma congelada.

## Correção (só render, só raio-X ligado, só blow)

- Tubo: alfa 0,32 → 0,20 (contorno da garganta, não placa).
- Overlay duplicado da malha da peça (mesmo esqueleto/skin),
  shader unshaded teal (glande mais clara), `depth_test_disabled`,
  prioridade 6 (depois do tubo), expansão de vértice 5 mm e
  recorte no plano da boca (uniforms entry/axis do
  `_canal_state`): só a parte inserida pinta; a de fora segue a
  peça original opaca, sem vazar sobre o corpo dele.
- Desligar remove o overlay; modo normal byte-quase-idêntico
  (diff 42 px de ruído em 691 mil na funda).

Variantes rejeitadas na folha: tubo só mais transparente (peça
continua ocluída); peça fantasma translúcida cor de pele (haste
lavada, lia vareta fina); peça teal inteira sem recorte (vazava
sobre a coxa dele).

## Leitura honesta da folha

A peça agora lê dentro sem explicação: funda, haste teal cruza
a cabeça com a glande clara curvando pra baixo na mandíbula;
retirada, glande teal dentro da boca/bochecha com a haste de
carne fora. Residual que o raio-X expôs (não é render): o
caminho da peça na funda lê horizontal pela bochecha e o tubo
rosa desce vazio pelo pescoço — desencontro entre a linha da
peça (ponta a −69 mm x / −42 mm y / +145 mm z dos lábios) e a
linha do tubo ancorado nela. Próxima frente é geometria/física
desse desencontro, sem ancorar o tubo na peça pra disfarçar.
Boca da funda segue parcialmente ocluída pela coxa dele nesta
câmera.

## Medidas e testes

Funda 150,9 mm `no_limite`, lateral 0,0 mm, dobra 25,0°,
retirada 45,9 mm — sem regressão; 29,8 mm fora aceito por
Lucas, intocado. Seis testes mínimos PASS, `FAILURES 0`, 0
`SCRIPT ERROR` (`blow_grossa_xray` ganhou checks do overlay
presente no ON e removido no OFF; limiar de alfa do tubo
0,3 → 0,1 porque o tubo ficou mais transparente de propósito).
Sem prova no S25; 0.1/0.0.5 abertos.
