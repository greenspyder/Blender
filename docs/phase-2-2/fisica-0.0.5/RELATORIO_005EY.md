# 0.0.5ey — foco rosto: cap de escalpo provado e rejeitado, cabelo menos capacete

Base `73e8d869` autorizada por Lucas. Foco total no rosto.

## Variantes lidas no Godot real
- A `CAP=1 LAYER_HM2.9` e B `CAP=1 CAP_COL0.20 LAYER_HM2.75`: folha do cap atrás do crânio não cobre o crescente pálido de escalpo ao baixar o domo. Rejeitadas.
- C `CAP_HM3.4 CAP_FLAT_M0.5 CAP_ZOFF-0.002 CAP_COL0.18 LAYER_HM2.9` e D mais alto/frente: cap cobre o escalpo mas vira placa preta/barbatana no topo — pior que o domo. Rejeitadas, cuidado com o feio. Cap de verdade é topologia na fonte (crânio/cabelo contínuos), não folha assada. `CAP_HM/CAP_FLAT_M` ficam como parâmetros experimentais, default sem efeito (`CAP=0`).
- E mecha pra dentro/longa + blush maior e F estreitamento 0.25: quase iguais na folha. Rejeitadas sem ganho claro.
- G cabelo mais claro + fio/banda fortes + borda ondulada: menos capacete, borda serrilhada demais. Moderado para a final.
- H cílio maior + sobrancelha: quase igual. Rejeitada.
- Final I (defaults do bake): `HAIR 0.26/0.23/0.29`, `STRAND_AMP1.45`, `BAND0.45`, `NOTCH0.004`, `TIP0.0025` — cabelo menos preto chapado, fio/banda legíveis, borda da franja quebrada sem onda. Rebake `A0.22` reproduz o GLB por md5 `976b5aca`.

## Medidas/testes
Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0: `contact_physics`, `blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`, `blow_opening_contact`.

## Residual honesto
Rosto ainda falta muito: franja domo capacete (altura é cobertura do crânio; cap-folha provado e rejeitado, rota é fonte), bochecha plana longa, boca procedural (fenda/bolsa na pele limpa é a rota definitiva), língua rosa. Sem prova no S25, 0.1/0.0.5 abertos.
