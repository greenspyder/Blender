# Blow: anel labial de contato (do zero) — 2026-12-17

Base `708ed3b`, refs `docs/phase-2-2/reference_frames/blow_novas/`
(d9988248/5edcd3fc): labios palidos selando a haste, bochecha cheia
cobrindo a peca, lingua por baixo na retirada.

## Causa medida

O anel labial usava o raio maximo por setor da haste (`rads[0]`,
72,7 mm) — inflado porque a origem do frame fica fora do centro da
haste (raio real p50 = 32,3 mm). Resultado: argola palida grossa ao
redor da bochecha inteira, nao labio selando a haste.

## Mudanca (`pose_stage.gd`, so selo oral)

- Raio do anel limitado ao contato real: 34-43 mm (era 62-72 mm).
- Tubo do labio mais fino (0,052-0,160 -> leitura de labio, nao argola),
  projecao maior na retirada (sucao acompanha, -18/-32 mm).
- Lingua reposicionada sob a haste com o novo raio (ponta rosa visivel
  na rasa).
- Bulge da bochecha mais suave e largo (16 -> 9 mm, queda 55 -> 80 mm):
  massa cheia sem enrugar.

## Variantes renderizadas (Godot real, retrato/paisagem funda+rasa)

- A anel 38 mm: argola some, labio some junto (rejeitada).
- B anel 43 mm + projecao + lingua: arco palido no topo da haste na
  funda, ponta da lingua na rasa (ficou).
- C = B + bochecha suave (final).

## Medidas

Profundidade funda 142,0 mm, lateral 0,0 mm, dobra 6 graus,
compressao do selo 8,2 mm — inalterados. Anel 72 -> 43 mm.

## Testes PASS

`blow_grossa_xray_test` (FAILURES 0), `internal_anatomy_test`,
`male_body_toggle_test`, `pose_registry_contract_test`,
`erection_model_test`.

## Residuais honestos

Bochecha ainda enrugada/massa marrom no centro do selo; olhos grandes
laranja e franja serrilhada longe da ref; marcas amarelas no peito;
saliva le fio com gota solta. Sem prova no S25; 0.1 aberto.
Folha ref/base/final no scratch do agente
(`blow-zero-708ed3b-2026-12-17/folha_ref_base_candC.jpg`).
