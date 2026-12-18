# malha38 — arranhões da bochecha e fio rosa do contato (2026-12-18)

Base: `54f1915d` (malha37). Cadeia local custo zero, 0.1 aberto.
Contato é física runtime (critério malha×remendo): selo/bochecha ficam
runtime, sem remendo novo de forma.

## Sondas
- Sem `TongueTip`: fio rosa persiste. Sem `LipRing`: fio some — é o arco
  lateral/comissura do anel lendo como fio pendurado na funda.
- Arranhões cinza na bochecha/mandíbula persistem sem anel/língua/outline/
  SuckMark: campo da bochecha (normal recalculada 30% + taper 45 mm).

## Variantes (Godot real, zoom rosto funda+rasa, mesma câmera)
- A normal da face 0,30→0,10: arranhão enfraquece.
- B A + taper 45→30 mm com queda mais larga: mandíbula limpa.
- C B + tubo do anel 0,122→0,105 e arco inferior recolhido: fio encurta.
- D final: C + comissura afilada (0,068·|ca|³) e lábio pálido da ref.
  Na folha: mandíbula sem cacos cinza, fio rosa fino/pálido encostado,
  bochecha acompanhando a boca, sem variante feia/engraçada.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas.
Diff final×base >10: 871 px funda / 876 px rasa. 0 SCRIPT ERROR.
PASS: blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract. Sem prova no S25; 0.1 aberto.

## Residual honesto
Franja ainda domo liso, mecha massa única, olho desenho planar na malha,
faixa roxa no cabelo de trás, cunha pálida da orelha, fio rosa fino ainda
presente na funda. Diferença ref×jogo ainda reconhecível — cadeia segue
na forma da fonte.
