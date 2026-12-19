# 0.0.5ez — foco rosto fonte: crânio pintado, domo baixo, bochecha, queixo

Base `4841fad6` autorizada por Lucas. Foco total em melhorar o rosto
independente da referência.

## Defeitos nomeados na base
Franja domo capacete alto, bochecha plana longa, terço inferior longo,
halo pálido sobre o olho, boca/língua rosa procedural na retirada.

## Rota (fonte, não remendo)
Cap-folha morreu na 0.0.5ey. Aqui o crânio é pintado na própria pele:
COLOR_0 escuro acima da linha do cabelo em `skin.face.003/.004`
(smoothstep y 1.688→1.716), runtime liga `vertex_color_use_as_albedo`
para `skin.face.` (branco onde é pele). Baixar o domo expõe cabelo
pintado no crânio — topologia contínua, sem folha nova.
Bochecha: volume nos vértices da pele (gaussiana z+x, `CHEEK_VOL`).
Queixo: compressão abaixo da boca (`CHIN_SHORT`).

## Variantes lidas no Godot real
- A `SCALP_PAINT=1 LAYER_HM=2.9` — domo mais baixo, sem crescente
  pálido. Crânio pintado funciona.
- B `LAYER_HM=2.55` — domo ainda mais baixo, faixa do layer marca
  como banda; moderado.
- C A + `CHEEK_VOL=0.009 CHIN_SHORT=0.14` — bochecha ganha vida.
- D `LAYER_HM=2.7 CHEEK_VOL=0.016 CHIN_SHORT=0.22` — forte demais
  na faixa/queixo; moderado para o final.
- Final (defaults do bake): `LAYER_HM 3.6→2.8`, `SCALP_PAINT=1`,
  `CHEEK_VOL=0.013`, `CHIN_SHORT=0.18`. Rebake A0.22 reproduz o GLB
  por md5 `e4260663`.

## Medidas/testes
Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite; amazon 68,2/99,4,
t25 67,6/62,3. PASS: contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact.

## Residual honesto
Rosto ainda falta muito: franja ainda domo (mais baixo), faixa do
layer visível no topo, halo pálido residual, boca ainda procedural
(fenda/bolsa na pele limpa é a rota definitiva), língua rosa na
retirada. Sem prova no S25; 0.1/0.0.5 abertos.
