# Loop cbb1072 — tubo/anel/mecha/olhos/massa (ref 5e)

Base: `cbb1072` em `rose/menu-v2`. Referência: vídeo `5edcd3fc…a092.mp4`
(introdução completa) e `d9988248`. Prints nossos no Godot real, sem roupa,
antes/depois mesma câmera (palco normal corpo dele ligado + perfil raio-X),
folha lida inteira antes de entregar:
`scratch/loop-cbb1072-2026-12-16/folha_ref_antes_depois.jpg`.

## Diagnóstico lido no antes
- Tubo magenta ainda massa sob a mandíbula no perfil/palco.
- Boca com listras/arco vermelho sobre a haste; ref sela com lábios pálidos.
- Mecha/cortina pretas em massa larga sobre bochecha/mandíbula/peito;
  ref é bob curto emoldurando até mandíbula/pescoço.
- Olhos estourados brancos no palco, íris castanha invisível.
- Massa dele dominando a esquerda e topo da cabeça cortado.

## Mudanças (só `blow_grossa`, rosto intacto)
- Tubo da garganta oval mais fino (topo 0,46×, fundo 0,58×, lateral
  0,82×), entrada mais recolhida atrás dos lábios, cauda afinando a
  6 mm mais cedo; alpha do raio-X 0,31 (teste exige > 0,3 visível).
  Canal/profundidade/limite intactos — só a leitura do tubo.
- Anel labial menor e mais pálido, tubo inferior menos pendente,
  centro mais no plano dos lábios; escala de `skin.lips` dessaturada
  (sem listra vermelha), projeção só na retirada mantida.
- Mecha lateral mais fina/recuada terminando na mandíbula; cortina
  (`hair_back` + superfícies de cabelo de `head_002/003`) comprimida
  para bob curto, sem tocar superfície de pele/olho.
- Olhos: branco/glare sem estourar (albedo/specular menores, glare
  translúcido), íris castanha clara visível mesmo com olhar no limite
  v3; fechamento extra de pálpebra reduzido.
- Câmera do palco recuada e deslocada: cabeça inteira, cintura no
  quadro, ele mais cortado à esquerda.

## Medidas (Godot real, 9 fases, iguais ao antes)
- Funda t=0,410: profundidade 58,0 mm (teto anatômico 60), lateral
  0,0 mm, dobra inserida 11,0°, contato `no_limite`.
- Rasa t=0,750: profundidade 33,0 mm, lateral 0,5 mm, dobra 3,6°.
- 8 renders finais, 0 `SCRIPT ERROR`.

## Testes PASS
`blow_grossa_xray_test` (FAILURES 0), `internal_anatomy_test`,
`v4_contact_limit_test`, `teste_controles_02`, `male_body_toggle_test`.

## Residual honesto
Melhorou, não fechou contra a ref 5e: tubo ainda lê massa magenta
compacta sob a mandíbula no perfil (topologia do tubo autorado);
boca ainda pequena com pontos vermelhos no palco; mecha ainda massa
preta sobre a mandíbula e rabo de cavalo longo no perfil (ref é bob);
massa/perna dele ainda dominam a esquerda com corpo ON (OFF resolve);
tronco diagonal com mesa no quadro. Sem prova no S25; 0.1 segue aberto.
