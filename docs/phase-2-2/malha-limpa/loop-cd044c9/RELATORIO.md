# Loop cd044c9 — tubo/boca/mecha/bob/tronco/mesa/perna (ref 5e)

Lucas testou o zip cbb1072 no aparelho e achou a pose horrível.
Diagnóstico medido no render em retrato (720x1280): a câmera fixa
de paisagem virava close gigante no celular — cabeça cortada, boca
em pontos rosa, saliva em ovais brancos, mecha em massa sobre a
mandíbula e canto da cama roxa no rodapé. Em paisagem a cabeça
também cortava no topo.

## Mudanças (só blow_grossa, rosto intacto)
- Câmera por aspecto: em retrato afasta pelo aspecto da tela
  (pull = clamp(1,15/aspecto, 1, 2,05)); olho/alvo recuados e
  deslocados p/ ele cortado à esquerda e ela da cintura p/ cima.
  Variantes rejeitadas olhando o print: pull 2,45 (revelou cama e
  perna inteira) e giro dele -1,15 (perna mais diagonal).
- Cama menor, mais atrás/baixa e neutra escura (roxo lia mesa).
- Boca pálida: lábio/interno/língua dessaturados, tubo do anel
  mais fino, raio menor; projeção só na retirada mantida.
- Saliva menos oval branco: alpha/emissão menores.
- Mecha/cortina mais recolhidas p/ bob até mandíbula/pescoço.
- Tubo da garganta mais fino (oval topo 0,40/fundo 0,50, lateral
  0,74, entrada mais recolhida, cauda a 4 mm) e raio-X mais claro
  com alfa 0,32 (teste cobra > 0,3; não afrouxado).
- Tronco mais ereto (STRAIGHTEN_PITCH -0,22 -> -0,25).

## Medidas (Godot real, 9 fases, sem regressão)
Funda t=0,410: profundidade 58,0 mm (teto 60), lateral 0,0 mm,
dobra inserida 11,0 graus; rasa t=0,750: 33,0 mm, lateral 0,4 mm.
Antes idêntico nas medidas; a mudança é leitura/enquadramento.

## Testes
PASS: blow_grossa_xray_test (FAILURES 0), internal_anatomy_test,
v4_contact_limit_test, teste_controles_02, male_body_toggle_test.
0 SCRIPT ERROR nos renders.

## Residual honesto
Melhorou, não fechou contra a ref 5e: perna dele ainda diagonal
dominando a esquerda, mecha ainda massa preta sobre a mandíbula,
faixa de testa exposta sob a franja, tronco ainda diagonal com
pelve no quadro e tubo ainda massa magenta sob a mandíbula no
perfil. Sem prova no S25; 0.1 segue aberto.
