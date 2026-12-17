# Loop ddd3bcf — franja, cortina, peitos, blush, saliva, tronco, mesa, perna (2026-12-16)

Base: `ddd3bcf` em `rose/menu-v2`. Referência: vídeo `d9988248`
(franja reta baixa, mecha até a mandíbula, peitos grandes redondos
para a câmera, cintura visível, blush grande contínuo, saliva com
brilho molhado). Prints nossos no Godot real, sem roupa, folha
referência × antes/depois lida inteira antes de entregar
(`scratch/loop-ddd3bcf-2026-12-16/folha_ref_antes_depois.jpg`).

## O que mudou (só `blow_grossa`; base/H16 intactas)

- Câmera do palco mais perto e baixa (olho 0,10/0,97/-0,98 →
  0,04/0,94/-0,92, mira y 0,76 → 0,74): peitos maiores no quadro,
  cintura visível, ele cortado à esquerda. Tronco mais ereto
  (`STRAIGHTEN_PITCH` -0,19 → -0,22, `TORSO_YAW` 0,17 → 0,14,
  `ORG-spine.003` yaw 0,72 → 0,58): peitos redondos mais de
  frente para a câmera sem tocar a forma H16.
- Cortina de trás moldada (`_shape_blow_hair_back`): parte baixa
  comprimida para terminar no pescoço, estreitada e recuada.
  Mecha frontal baixa mais para fora (x ±105 mm), terminando na
  mandíbula e recuando mais, sem cobrir bochecha/boca.
- Cabelo preto menos especular (roughness 0,40 → 0,58, specular
  0,74 → 0,45): o brilho branco no topo reduziu.
- Blush mais macio e pálido (falloff `pow(smoothstep,1.6)`,
  alpha 0,38 → 0,32, elipsoide menor e mais fora da bochecha):
  o blob escuro na borda sumiu. Saliva menos oval branco
  (alpha/emissão menores, faixas de brilho mais largas e finas).
- Lençol da cama mais escuro, mesa menos dominante no rodapé.

## Variantes renderizadas e rejeitadas

- Baixar a folha inteira da franja / só a faixa da borda: testa
  exposta enorme e topo cinza. Mantido o molde de `ddd3bcf`.
- `hair_front_005` visível: sem prova (render branco por limpeza
  de quota de outra frente apagando o `.godot`); revertida.

## Medidas (Godot real, 31 renders finais, 0 SCRIPT ERROR)

Canal sem regressão: t=0,25 profundidade 46,2 mm / lateral
0,2 mm; t=0,75 profundidade 30,9 mm / lateral 0,5 mm (iguais ao
antes). Base H16 intacta nos prints frente/perfil.

## Testes

PASS: `blow_grossa_xray_test`, `v4_contact_limit_test`,
`internal_anatomy_test`, `teste_controles_02`,
`male_body_toggle_test`. `erection_model_test` mantém as 2
falhas pré-existentes (blow nasce dura, teste espera murcho →
duro); não afrouxado.

## Residual honesto

Melhorou, não fechou: franja ainda diagonal com triângulo de
testa exposto (referência é reta, baixa e uniforme); cortina
ainda lê massa preta sobre a bochecha e laço longo no perfil;
mesa roxa e perna dele ainda dominam rodapé/esquerda com corpo
ON (OFF resolve); blush e saliva ainda discretos no palco.
Sem prova no S25; 0.1 segue aberto.
