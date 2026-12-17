# Blow loop sobre af33dbe — entalhe menor, anel fecha na rasa

Base: `af33dbe` (autorizada por Lucas apos aviso), refs
`blow_novas/d9988248` e `5edcd3fc`.
Folha: `~/workspace/scratch/blow-loop5-af33dbe-2026-12-17/folha_ref_antes_depois.jpg`
(ref topo-esquerda; antes/depois mesma camera/fase; paisagem mesma camera).

## Variantes renderizadas no Godot real e lidas inteiras
- A franja larga 0,090/fade 0,045: mecha lateral cobre olho/bochecha
  e abre buraco de pele — rejeitada.
- B franja 0,082/fade 0,060: quase igual a base — nao subiu.
- C sem avanco runtime da franja (z+10 mm desligado): identica.
- D massa lateral superior puxada p/ dentro/baixo: racha a massa
  lateral, entalhe piora — rejeitada.
- E anel rasa mais alto (up 0,84->0,97 na rasa, proj -14->-20 mm)
  + camera paisagem deslocada: anel ganha segmento inferior visivel
  na rasa (ficou o anel); camera cortou o topo da cabeca (rejeitada).
- F camera paisagem recuada: cabeca inteira, perna dele igual —
  sem ganho claro, rejeitada.
- G tronco mais ereto (STRAIGHTEN_PITCH -0,30): tronco de perfil,
  peitos somem, massa do queixo cresce — rejeitada.
- H nivelar borda da franja no GLB (y->1,695): identica (zigue-zague
  e topologia/lineart da silhueta, nao altura dos verts).
- I ponte forte do entalhe (topo lateral -45 mm): entalhe fecha,
  mas mecha cobre o canto do olho — rejeitada (na folha).
- J (ficou) ponte fraca (topo lateral -28 mm, 2436 verts, script
  `editar_ponte_entalhe.py` apos o script do loop4 sobre o GLB de
  `689ba02`; reproduz o GLB byte a byte, md5 confere): espinho de
  pele do entalhe fica curto/redondo, olho livre. Pose `base`
  renderizada sem regressao.

## Medidas
Funda 126,0 mm, lateral 0,0; rasa 67,5 mm, lateral 0,2; dobra 12°.
Testes PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
teste_controles_02, male_body_toggle, v4_contact_limit;
0 SCRIPT ERROR nos renders e testes.

## Residual honesto
Entalhe menor mas ainda presente; borda da franja em zigue-zague;
tronco diagonal e perna dele dominam a paisagem (E/F/G rejeitadas);
massa marrom sob o queixo na funda; anel na rasa fecha embaixo mas
ainda le arco pontudo. Sem prova no S25; 0.1 aberto.
