# Análise — referências nádegas/pelve (Lucas, 2026-12-15 10:16 BRT)

Scratch ROSE 0.0.10, sem integração/commit/push/0.2. Folha inteira olhada:
`sheets/folha_referencia_v29_v25.png`
sha256 `52870a442f4963f3ec54d63ac421ba73eff0bc5f59ad173bc3774b9b2c92ff1b`
(14 frames rotulados por vídeo/timestamp/vista observada; sem equivalente
de pose do jogo presumido — nenhum frame é declarado "a pose X do jogo").

## Veredito: JA SALVO — nenhum dos dois é novo

| Arquivo (nome = sha256, conferido) | Já é | Prova |
|---|---|---|
| `b1/b1dbcb3ed10323ee9dd14c7a93034176bce10a74353840522ff46d0518d25aa4.mp4` (628.824 B, 6,92 s, 368×368@24) | **V29** | spec §2.29 linha 6764 (+ apêndice linha 7523); `reference-frames/v29/` com 28 frames; memória diária 2026-12-08/09/12 (enviado 2026-12-08 22:44) |
| `81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4` (528.451 B, 6,83 s, 640×362@24) | **V25** | spec §2.25 linha 6225 (+ apêndice linha 7519); memória diária 2026-12-08 (V23–V25) e tópicos `rose-references-and-reaction.md:31` / `rose-touch-hands-and-clipping.md:24` (tamanhos de abertura) |

Spec conferida por hash: `VIDEO_REPRODUCTION_SPEC.md`
sha256 `f919f98a4a71661503d0ab04dea770e7096f6a17418bf595fe84cbb36ef2266d`.
`reference-frames/` (hífen) só tem `v29/`; `reference_frames/` (underscore)
tem `hibana_code_arct_main/` + `ui_game/` — **não há pasta de frames do V25**
no disco hoje (a memória de 2026-12-08 fala em 5 frames em
`reference-frames/v23/`–`v25/`, que não estão mais lá; esta frente supre
frames do V25 em scratch, sem tocar na spec).
Documentação v67 (`documentacao-passagem-grok-01-v67-2026-12-14`):
RELATORIO/PASSAGEM/INDICE têm **0 menções** aos dois hashes — a passagem
não cita V25/V29 por hash (cita o estado das nádegas v23→v24). Lacuna de
citação, não de catalogação: a fonte primária (spec §2.25/§2.29) já cobre.
Spec e memória **não foram editadas** (proposta abaixo).

## O que cada um mostra (folha olhada, timestamps)

### V29 (b1) — trás, bandas abrindo/fechando, peça fora
- t=0,00 / 1,50 / 5,00 / 6,50 s: vista de trás, região central clara exposta
  com **desenho externo distinto de ânus (acima) e vagina (abaixo)**,
  lendo em luz normal, sem preto; peça retirada no canto inferior direito.
- t=0,75 / 3,25 s: bandas fechadas — **duas massas redondas com outline
  contínuo e divisão/sulco central legível** pela silhueta e pelo sombreado
  suave, não por mancha escura.
- É a referência já registrada de **abertura por afastamento lateral da
  banda inteira, nunca cratera** (spec §2.29, critérios V29-C1..C4).
- Sem perfil nem três-quartos verdadeiros: câmera traseira fixa o clipe
  inteiro. Não usar como referência de perfil.

### V25 (81) — três-quartos/trás + close de inserção
- t=0,50 / 3,45 s: três-quartos traseiro — outline de uma banda redonda
  dominante, divisão parcial; t=1,75 s: trás com **duas bandas redondas e
  sulco central** em luz quente normal (não preto). t=6,50 s: três-quartos
  com peça engajada, bandas juntas ao redor, sem flare/folha.
- Close t=4,17 s: fenda vertical estreita com **pregas internas visíveis**,
  **ânus desenhado acima** (forma rosa em estrela), mãos do parceiro
  espalhando as bandas lateralmente.
- t=4,58 s: **a abertura já se abriu em oval antes do contato** (glande
  ainda fora) — abertura antecipatória ajudada pelas mãos.
- t=5,00 s: glande entrando, abertura esticada ao redor dela;
  t=5,42 s: haste (mais fina) dentro, abertura **fecha parcialmente ao
  redor da haste** — largura segue o diâmetro local (spec §2.25.2:
  fenda ~30–35 px → oval ~45–47 → ~60+ na glande → ~40 na haste).
- **Interior/canal: só as pregas da entrada são visíveis.** Não há canal,
  profundidade, parede interna nem vista tipo raio-X em nenhum frame —
  o interior fiel (pré-requisito do raio-X/fricção) **não** pode ser
  extraído destes vídeos; continua dependendo de geometria autorada.

## Alvo Lucas, contra os vídeos
- Bandas redondas + divisão por outline/sulco em luz normal, não preto:
  V29 fechada (0,75/3,25) e V25 trás (1,75) mostram exatamente isso —
  divisão por forma/silhueta, sulco como linha fina sombreada.
- Entradas lendo: V29 aberta e close do V25 mostram ânus e vagina
  distintos, proporcionais, sem virar buraco preto.
- Abertura guiada por tamanho sem cratera, bandas para o lado: V25
  4,17→4,58→5,00→5,42 é a sequência-modelo (abre antes, máximo na glande,
  fecha na haste); V29 confirma o afastamento lateral sem peça dentro.

## Comparação descritiva com v24/v25 (sem render Godot, sem disputar)
- **nádegas-pose v24** (fechada, DONE; RELATORIO sha256
  `5d78ac448cc15c737c8d66e2eb6f32a4bcb58b9727c359bef78caccbf3eac282`):
  domos L/R com geometria própria deram divisão na base rear, mas ass/ride
  rear ainda com folha central larga/escura e costura de cap legível,
  ride profile com bola destacada, ass profile com regressão (aleta).
  Contra V29/V25: o que falta não é "mais sulco escuro" — é a divisão
  lendo por outline em luz normal como nos vídeos, sem folha central.
- **nádegas-pose v25**: viva na coleta desta frente (sem DONE/RELATORIO/
  MANIFESTO no disco ao conferir) — estado conhecido só até aí; nenhuma
  conclusão sobre o seam dela é tirada aqui, e esta frente não renderizou
  nem disputou Godot com ela.
- Leitura para o próximo passo (descritiva): os vídeos reforçam o eixo já
  declarado da v24 (seam blending real + orientação do domo por flexão),
  com o critério visual de aceitação sendo o das folhas acima — duas
  bandas redondas separadas por sulco fino em luz normal em todas as
  vistas de trás, entradas desenhadas lendo, abertura seguindo o diâmetro
  local sem cratera.

## Proposta de catalogação / adendo Grok (não executada aqui)
1. **Não criar V31/V32**: reenvio de 2026-12-15 é V29+V25 já catalogados;
   registrar só o reenvio como reforço de prioridade (nádegas/pelve).
2. Adendo curto na passagem do Grok (próxima versão da documentação):
   "Lucas reenviou 2026-12-15 10:16 BRT V29 `b1dbcb3e…` + V25 `81209057…`
   como alvo nádegas/pelve; folha rotulada em
   `scratch/referencias-nadegas-pelve-videos-2026-12-15/sheets/` sha256
   `52870a44…`; critério: divisão por outline/sulco luz normal não preto,
   entradas lendo, abertura guiada por diâmetro sem cratera bandas
   lateral; interior/canal não visível nos vídeos (só pregas V25 close)."
3. Opcional, decisão de quem mantém a spec: repor frames do V25 em
   `reference-frames/v25/` (hoje ausentes) a partir de `frames/v25_*.png`
   desta frente — sem mudar §2.25.
