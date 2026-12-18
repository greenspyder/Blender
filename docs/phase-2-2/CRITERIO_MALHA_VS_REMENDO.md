# Critério — malha ou remendo: quando parar de remendar e ir à fonte GLB

Lucas, 2026-12-17 (rosto largo no blow): identificar o que é malha e o
que é remendo, e documentar o método de decisão. Complementa
`APRENDIZADO_CASCA_VELHA.md` (casca velha não se remenda, reconstrói
da fonte) com o teste operacional rodada a rodada.

## Definições

- **Malha (fonte):** vértices autorados no GLB (`hibana.glb`) e na
  fonte Blender. Define silhueta, proporção e topologia em todas as
  poses e ângulos. Ex.: cabeça `head.002`/`Plane.011`, cabelo
  `hair.front.004`, pele `skin.face.003`.
- **Remendo desenhado:** geometria procedural criada em runtime só
  numa pose para cobrir/desenhar por cima da malha. Ex. no blow:
  folha de franja e mechas laterais (`_shape_blow_hair_front`),
  amêndoa/íris/cílio desenhados (`_build_face_draw`), calotas de
  órbita/testa, blush, arco labial (`LipRing`), língua desenhada.
- **Campo/deslocamento:** deformação runtime dos vértices da malha
  (bulge/taper da bochecha em `_blow_cavity`, difusão, teto de
  deslocamento). Move a malha, mas não muda a forma de repouso.
- **Física de contato:** deformação dirigida pelo contato real
  (selo da boca, parede da garganta/canal abraçando a peça). Não é
  remendo: é o comportamento do jogo (0.2). Nunca substituir por
  forma autorada congelada.

## Como identificar (sondas, nesta ordem)

1. **Sonda de esconder:** renderizar sem o elemento suspeito
   (`HIDE` no render). Se o defeito some com o remendo, o defeito é
   do remendo. Se o defeito **fica ou cresce** sem o remendo, o
   remendo estava cobrindo defeito da malha (ex.: sem calotas os
   triângulos pretos da testa crescem — buraco é da malha
   `skin.face.003/004`, calota só cobre).
2. **Teste da silhueta:** o defeito está no contorno contra o fundo?
   Silhueta é da malha (ou do remendo que virou silhueta, ex. folha
   de franja). Cor/mancha dentro do contorno pode ser remendo;
   largura/forma do contorno, não.
3. **Teste do ângulo/fase:** defeito que só lê num ângulo e vira
   placa/decalque em outro é remendo planar (olho desenhado, arco só
   do lado da câmera). Defeito igual em todo ângulo/fase é malha.
4. **Medida da fonte:** medir o GLB antes de opinar. Rosto largo:
   cabeça `Plane.011` mede x ±127,6 mm (255 mm de largura) e cabelo
   fonte ±139 mm, contra franja desenhada de meia-largura 117 mm —
   a largura nasce na fonte; nenhum remendo estreita 255 mm de
   cabeça sem virar máscara.
5. **Controle sem corretivos:** desligar campo/remendo da região e
   renderizar. Se o defeito continua na casca limpa, é malha/fonte
   (prova da "saia derretida", `APRENDIZADO_CASCA_VELHA.md`).

## Quando parar de remendar (sinais de parada)

Parar e ir à fonte quando **qualquer** um destes aparece:

- **Residual repetido:** o mesmo residual fecha 2–3 rodadas seguidas
  sem mudar de natureza. Rosto: "bochecha ainda larga no zoom
  máximo" em olhos31, olhos32 e olhos33; "franja domo liso, mecha
  massa única, olho desenho planar" idem.
- **Deslocamento só mancha:** campo/taper muda pixel mas não a
  silhueta, ou cria caco/mancha cinza ao tentar (olhos33 A/C/D e
  olhos34 A: taper forte = caco na bochecha, silhueta igual).
  Silhueta que não responde a campo é forma de repouso errada.
- **Remendo cobrindo remendo:** calota sobre buraco, folha sobre
  escalpo, mecha sobre orelha exposta pela folha, blush estreito
  para o rosto *ler* menos largo. Cada camada nova nomeando a
  anterior é a pilha denunciando a fonte.
- **Parâmetro brigando:** estreitar a franja expõe lâmina/escalpo;
  alargar cobre a orelha; baixar expõe triângulo. Quando todo valor
  do parâmetro quebra outro ponto, o parâmetro está compensando
  proporção da malha.
- **Ganho só de leitura, não de forma:** blush, sombra, cor e
  lineart melhoram a leitura, mas Lucas continua nomeando a forma
  ("rosto muito largo"). Forma nomeada = fonte.

## Quando o remendo é legítimo (não ir à fonte)

- **Contato/física:** selo, bochecha acompanhando a boca, garganta/
  canal abraçando a peça, saliva, língua na retirada — comportamento
  por fase, impossível autorar congelado.
- **Desenho da referência:** lineart, blush, brilho do olho, contorno
  de entrada — a referência é desenhada; o traço é o alvo.
- **Cobertura temporária declarada:** calota sobre buraco conhecido
  enquanto a fonte não é corrigida, nomeada como residual, nunca
  como fechamento.

## Procedimento ao ir à fonte GLB

1. Medir a região no GLB (largura/altura por faixa, material, osso
   dominante) e registrar o número no relatório da rodada.
2. Editar vértices na faixa do defeito com queda suave (ex.:
   estreitar mandíbula/bochecha por faixa de altura), sem tocar
   região aprovada (H16, selo, profundidade 142,0/63,3 mm).
3. Reimportar (`--import`) antes de renderizar — cache de import já
   mascarou edição de GLB antes.
4. Recalibrar âncoras dos remendos que ficam (franja/mecha/olho
   desenhados usam coordenadas absolutas: se a cabeça estreita, o
   desenho estreita junto, senão o remendo vira a nova largura).
5. Folha ref × base × final, zoom na parte julgada, funda+rasa,
   mesma câmera; só ganho visual claro entra; variante feia/
   engraçada é rejeitada e revertida (Lucas, 2026-12-17).
6. Testes mínimos do mexido + medidas inalteradas declaradas;
   relatório nomeando o que era malha, o que era remendo e o que
   sobrou de cada um.

## Checklist antes de cada rodada visual

- [ ] O defeito é silhueta/proporção ou cor/leitura?
- [ ] Sonda de esconder feita? O defeito fica sem o remendo?
- [ ] Medida da fonte registrada (mm), não só pixel?
- [ ] Este residual já fechou 2 rodadas? Se sim, fonte.
- [ ] A variante muda a silhueta na folha ou só mancha pixel?
- [ ] Estou empilhando remendo sobre remendo nomeado?

Se três respostas apontarem para a malha, a rodada é na fonte GLB —
remendo novo nessa região está proibido até a fonte ser corrigida
ou provada inocente pela sonda/controle.
