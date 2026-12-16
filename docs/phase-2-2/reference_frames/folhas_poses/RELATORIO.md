# Folhas por pose — noite 2026-12-16 (primeira frente)

8 folhas `folha_<pose>.png` (base, ride, blow, amazon, ass, boner, cum, titjob),
padrão adotado: em cima 3 frames de referência do V30 com rótulo
(frame/tempo aprox./o que mostra), embaixo 3 quadros do jogo
(posterior, zoom posterior, três-quartos pair) com rótulo pose/vista,
rodapé com a diferença declarada quando não há equivalente direto.
Tempos do V30 são aproximados (frames `f_001`–`f_100` a ~1 fps da spec §2.30;
mapeamento pose↔ato da §2.30.10). Rótulos das folhas sem acento (fonte do script).

## Ressalva de origem (importante)

- **Não houve render fresco em `74ee32f` nem verificação `ls-remote`.** Ao inspecionar
  o checkout local `~/workspace/rose-1.4.10/repo`, o resultado falhou numa verificação
  de segurança de execução do runtime, com instrução de não executar/clonar/checkout/
  rodar git naquele conteúdo. Conforme a tarefa ("se segurança bloquear conteúdo
  buscado, pular e reportar, não travar"), pulei fetch/checkout/render fresco.
- Quadros do jogo reutilizados dos renders Godot reais mais recentes já em disco:
  - posterior + zoom posterior: `scratch/contornos-brancos-2026-12-16/render_v3/`
    (ela sem roupa de verdade, luz do jogo, homem oculto; ~17 min antes desta tarefa);
  - três-quartos pair: `scratch/poses-zoom-de2a3f6-2026-12-15/render/`
    (blow: `scratch/pair-masculino-b93b02e-2026-12-15/render_pair/`), anteriores —
    o masculino neles pode já ter mudado nas frentes da noite.
- Consequência: os defeitos abaixo valem para **esses renders**, não como veredito
  sobre a ponta `74ee32f`. Frente seguinte deve re-renderizar fresco (com a palavra
  do Lucas sobre o bloqueio, se o checkout for o caminho) e conferir item a item.
- Tom de pele: a ref V30 é morena e o jogo é pálido — **não listado como defeito**,
  é decisão vigente (pele dela acompanha o rosto claro).

## Defeitos priorizados (global, para as frentes da noite)

1. **Masculino/pair ilegível em todas as poses com homem** (quadro 3 de cada folha):
   corpo magro/deformado, pernas longas demais, mãos em garra penduradas,
   engajamento e apoio não legíveis; ele some/funde atrás dela. É o maior desvio
   visível contra o V30 (onde ele é POV parcial, nunca corpo inteiro quebrado).
2. **Nádegas/quadril fundidos com a coxa** (base/amazon/titjob): massa única em
   sino, sulco fraco ou ausente na luz do jogo, sem as duas bandas redondas
   separadas do ato 4; transição cintura→quadril abrupta, pernas finas em contraste.
3. **Ride/boner: bandas como duas bolhas laterais baixas** com vale em V profundo
   no meio — lê "duas bolhas", não massa redonda alta; sem homem/apoio ela flutua
   (ride sobre a mesa, boner no vazio), pernas finas abertas sem suporte legível.
4. **Patch/abertura inconsistente entre poses**: na base o patch rosa lê pendurado/
   proeminente demais no zoom (não é fenda fina); na amazon é só um risco preto;
   em ride/boner não aparece. Ref: fenda fina, bandas não abrem em cratera.
5. **Cabelo curto e liso em lâminas** vs longo ondulado do V30; em perfil (ass)
   lâminas finas atrás/ao lado da cabeça; na blow cobre o rosto.
6. **Enquadramento/câmera das poses blow/cum/titjob não mostra a parte julgada**:
   blow cortada à esquerda e zoom inútil; cum vista de cima/de costas sem fluido;
   titjob de costas na cadeira sem mãos/seios/peça. Sem vista frontal equivalente
   ao ato 3/5, essas três poses não são julgáveis nestes renders.
7. **Mãos dela pequenas em garra** (base/amazon/ride), braços curtos; pés tortos/
   sem apoio (base/titjob, solas grandes no zoom da titjob).

## Defeitos por pose (lidos folha a folha)

### base — `folha_base.png`
Sem equivalente direto (V30 não tem base em pé nua; ref ato 1 vestida).
- Patch rosa pendurado/proeminente no zoom posterior; sulco quase invisível.
- Quadril/coxas fundidos, cintura estreita com degrau; pernas finas, pés tortos.
- Cabeça cortada no enquadramento posterior; cabelo curto/liso.
- Frontal (quadro 3): barriga lisa sem umbigo legível, mãos em garra.
  (Forma do peito H16 estacionada — não iterar.)

### ride — `folha_ride.png`
Ref ato 2 lateral engajada; jogo posterior fixa.
- Duas bolhas laterais baixas + vale em V; massa não redonda/alta como a ref.
- Sem homem nos quadros 1–2: flutua diante da mesa, apoio ilegível; mesa/monitor dominam.
- Pair: homem deformado atrás, mãos em garra, engajamento ilegível.
- Patch/abertura não legível; braços curtos, mãos sem função visível.

### blow — `folha_blow.png`
Ref ato 3 close frontal 3/4; jogo sem vista equivalente.
- Ela cortada à esquerda; zoom posterior mostra só um pedaço de pele (inútil).
- Boca aberta escura sem peça legível; cabelo cobre metade do rosto; um olho só.
- Pair minúsculo e confuso: corpos fundidos, engajamento oral ilegível.
- Não julgável para fidelidade ao ato 3 nestes renders — precisa close frontal.

### amazon — `folha_amazon.png`
Ref ato 4 close traseiro (nádegas 2/3 do quadro, fenda fina).
- Quadril/coxas em sino fundido, sem sulco nem bandas separadas.
- Patch só risco preto no centro; abertura não lê.
- Mãos na cintura em garra, pernas finas, pés sem apoio.
- Pair: homem magro de pernas longas atrás, engajamento ilegível.

### ass — `folha_ass.png`
Ref ato 4 close + ato 1 olhar mantido; jogo em perfil sentado.
- Perfil: nádega é uma massa única alongada/achatada embaixo, sem redondeza alta;
  costas com degrau/rolo na cintura; seio pontudo no perfil.
- Cabelo em lâminas finas; rosto de perfil sem olhar para trás (ref ato 1).
- Sentada no vazio, sem apoio legível; pé grande/torto.
- Pair: homem reclinado deformado, perna longa demais, mãos penduradas.

### boner — `folha_boner.png`
Ref ato 2 lateral; jogo posterior.
- Mesmo defeito da ride, mais marcado: duas bolhas baixas, vale central profundo.
- Ereção/engajamento não legíveis nesta vista (sem homem/peça nos quadros 1–2).
- Tronco/costas lisos sem volume, braços retos pendurados, mãos sobre as bolhas.
- Pair: homem deformado atrás, apoio/engajamento ilegíveis.

### cum — `folha_cum.png`
Ref ato 5 frontal do torso com fluido; jogo sem equivalente.
- Vista de cima/de costas: só cabelo e duas massas laterais; fluido ausente/ilegível.
- Zoom mostra manchas rosadas nas massas (patch/textura?) sem leitura de forma.
- Pair: ela de quatro/deitada com cabelo em lâminas, homem sem cabeça visível
  atrás, corpos fundidos — pose não lê como o ato 5 nem como reclinada.
- Não julgável sem vista frontal do torso + fluido como estado.

### titjob — `folha_titjob.png`
Ref ato 5 frontal, duas mãos na peça entre os seios.
- Jogo de costas na cadeira: mãos/seios/peça invisíveis — a parte julgada não aparece.
- Quadril/coxas fundidos em sino (como amazon/base); solas dos pés grandes no zoom.
- Cadeira domina o quadro; cabeça cortada no posterior.
- Pair: homem sem cabeça sobre ela, corpos fundidos, aperto/mãos ilegíveis (0.2,
  mas a leitura da pose já falha no 0.1).
