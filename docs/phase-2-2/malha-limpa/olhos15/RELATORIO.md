# Rosto rodada 15 (2026-12-17)

Base `ca43bf41` (olhos14), refs blow_novas d9988248/5edcd3fc.
Lucas: "ta tao feio que ta ate engracado kkkkkk por favor
cuidado" -- so ganho visual claro lido na folha, rejeitar
placa/capacete/blob/cortina/gancho. Local, sem GLM/Kimi/Venice.
Sem sulco/nervura (rejeitados na rodada 14).

## Variantes renderizadas e lidas (Godot real, zoom rosto funda+rasa)
- A pontas irregulares assimetricas na borda da franja
  (mergulhos ate ~2,3 mm, ponta levemente mais clara) + ponta
  da mecha lateral afunilada com fade: reta de tigela quebra
  sem festonar -- ficou.
- B olho/nariz/blush: anel limbico escuro, iris menor
  (10,2 -> 9,2 mm), sombra de dobra da palpebra larga e macia,
  cilio menos carimbo, sobrancelha macia em arco, nariz sombra
  curta larga e clara sem o ganchinho, blush alpha 0,62 -> 0,48
  com queda mais macia e menor: blush deixa de ser oval colado
  -- ficou (maior ganho da rodada).
- C franja 6 mm mais baixa: testa palida menor, sobrancelha
  segue visivel, mais perto da ref -- ficou, mas abriu mancha
  preta no topo da folha.
- D altura da folha compensada (+6 mm, topo mantido): mancha
  do topo some -- ficou.
- E cortina de tras recolhida mais alto (y < 1,68): espinho
  atras da orelha encurta sem abrir buraco -- ficou.

## Medidas (mesma camera)
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral
  0,0/0,2 mm, dobra 6 graus: inalteradas. 0 SCRIPT ERROR.

Testes PASS: `blow_grossa_xray_test` (FAILURES 0),
`internal_anatomy_test`, `male_body_toggle_test`,
`pose_registry_contract_test`.

Residual honesto: franja ainda domo liso (sulco vira nervura
engracada, rejeitado na 14), mecha ainda massa unica preta,
olho desenho planar (menos adesivo), orelha em crescente,
espinho atras da orelha menor mas presente. Sem prova no
Galaxy S25; 0.1 aberto.
