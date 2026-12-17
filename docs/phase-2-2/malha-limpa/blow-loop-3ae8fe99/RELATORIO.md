# Loop blow 3ae8fe99 — comissura sem pontinha pálida, risco do selo

Base `3ae8fe99`, refs `blow_novas` (d9988248/5edcd3fc). Folha zoom
`~/workspace/scratch/blow-loop-3ae8fe99-2026-12-17/folha_ref_base_final.jpg`
(ref em cima, base/final funda+rasa embaixo) e folhas por variante
`folha_base_AB.jpg`, `folha_B_*.jpg`, `folha_probes.jpg`.

## Diagnóstico (sondas renderizadas)
- Esconder `canal.garganta` e `skin.lips`: pontinha/risco continuam.
  Esconder `skin.face.003`: somem — o risco marrom é a dobra da
  comissura da malha do rosto ocluindo a haste, e a pontinha pálida
  é o arco superior do anel labial cruzando a silhueta na funda.

## Variantes renderizadas/lidas (Godot real)
- A tubo da comissura afilado (-0,010·|ca|³ → -0,026·|ca|²):
  sozinha sem efeito visível, mantida com B.
- B projeção do anel na funda -6 → +6 mm (comissura atrás da
  haste): arco pálido e fio branco somem da funda, selo continua
  lendo haste entrando na bochecha, rasa intacta — ficou (final).
- C exclusão da face 12 → 22 mm: idêntica, rejeitada.
- D banda labial funda curta (±12 mm): aba maior, rejeitada.
- E teto de disp do lábio 11 → 5 mm: risco mais fino/longo,
  rejeitada.
- F bulge da bochecha 6 → 3 mm: idêntica, rejeitada.
- G cheek_follow menor / K maior: sem ganho, rejeitadas.
- H anel mais largo (0,94 → 1,02): risco igual, rejeitada.
- I/J suavizar dobra da comissura p/ média dos vizinhos (0,6×/2,0×):
  render byte-idêntico, rejeitada.

## Medidas/testes
Profundidade funda 142,0 mm, rasa 63,3 mm, lateral 0,0/0,2 mm,
dobra 6° (inalteradas). PASS: `blow_grossa_xray` (FAILURES 0),
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`.
0 SCRIPT ERROR nos renders finais.

## Residual honesto
Risco marrom curto da dobra da comissura continua (menor, sem a
pontinha pálida); é geometria original do rosto ocluindo a haste —
as rotas de disp/bulge/follow/anel não fecharam sem deformar o
rosto. Franja/olhos longe da ref. Sem prova no S25; 0.1 aberto.
