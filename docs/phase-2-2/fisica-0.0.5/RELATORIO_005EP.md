# 0.0.5ep — nariz de gato, preto sob o olho, boca estranha (2026-12-19)

Base `8a781481` (0.0.5eo), autorizada por Lucas. Worktree limpa, Godot 4.7.2 real,
folha base×atual mesma câmera (blow funda t1.40, retirada t0.95, opening t2.30).

## Diagnóstico provado por sondas (não palpite)

- **Nariz de gato = arco superior do `LipRing` runtime**, não malha. Esconder o
  anel no shot (reaplicando o hide depois do drive) apaga a tira rosa nariz→boca;
  esconder pads/saliva/língua/cavidade/lineart/cabelo não apaga. Causa: raio do
  anel até 54 mm com escala vertical ~1,0 — o topo do toro sobe 40–54 mm acima
  do centro da boca e alcança o nariz no perfil. Sondas anteriores que
  "descartaram" o anel escondiam antes do drive e o drive recriava/exibia.
- **Preto embaixo do olho = vão entre a primitiva do olho e a borda do buraco
  da pele** no perfil. Sem fill vira buraco preto grande; sem olho piora; sem
  cílio/lineart/cabelo persiste. Olho+fill 8 mm à frente (`CEYE_Z` 0,140→0,148)
  fecha quase todo o vão; resta lágrima fina residual.
- **Boca estranha**: selo é anel+pads+cavidade runtime sobre boca da malha quase
  invisível de frente. Com anel menor a boca lê melhor no perfil, mas massa
  labial cima/baixo separada pela haste continua fina — é teto de remendo
  procedural, não dose. Rota definitiva abaixo (rosto do zero).

## Mudanças que entraram (ganho visual claro na folha)

1. `pose_stage.gd`: anel labial raio máx. 54→40 mm e escala vertical ×0,78.
   Tira do nariz some na funda e na retirada; selo segue legível (pads/cavidade).
2. Bake (`bake_rosto_glb.py` default `CEYE_Z=0.148`) + `hibana.glb` rebakeado:
   preto sob o olho vira lágrima fina. Opening idêntica; base frontal ok.

Medidas intactas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°,
retirada 45,0–45,9 mm; ride 92,6/9,0 e t25 114,9/7,0; amazon 68,2/99,4.

## Residuais nomeados (não vendidos como resolvidos)

- Lágrima fina sob o olho próximo e pontinho preto junto ao cabelo no perfil.
- Boca: pads ainda leem discos pálidos na retirada; língua em pá; massa marrom
  sob a mandíbula. Titjob/ride/amazon sem mudança nesta rodada (ele fundido,
  garra, mobiliário) — staging é a próxima frente depois do rosto/vagina.

## Plano rosto do zero (próxima rodada de malha, fonte limpa)

Critério malha×remendo: silhueta/topologia = vértices da fonte; contato = física
runtime. O rosto atual é pele com buracos + primitivas desenhadas (olho, fill,
blush, nariz) + selo procedural — cada residual novo é remendo sobre remendo.

1. Pele facial contínua sem buraco de olho/boca: loops concêntricos ao redor de
   olho e boca, polos longe de comissura/pálpebra, loop nasolabial isolando a
   boca (topologia facial padrão de jogos).
2. Olho: parede de socket fechada na própria pele + globo castanho assentado,
   pálpebra como loop da pele dirigida por física (teto de abertura), sem fill
   disco nem cílio primitiva solta.
3. Boca: fenda na pele com 4–6 loops rolando pra bolsa oral contínua
   (interior/garganta ligados), lábio superior ancorado no crânio e inferior na
   mandíbula, cantos 50/50; abertura/selo/sucção por contato (canais atuais
   `mouth_open`/`lip_pull`), queixo nunca avança. Anel/pads/cavidade runtime
   saem quando a fenda ler sozinha na folha.
4. Nariz pequeno na silhueta da pele; blush por cor de vértice/bake na pele,
   sem disco.
5. Validação: folha frontal+perfil funda/rasa mesma câmera, olho visível
   semicerrado sem bege/lágrima, boca aberta grudada sem disco flutuante,
   medidas/testes mínimos, só entra com ganho claro; variante feia reverte.

## Vagina na malha da bunda (frente seguinte, mesma lógica)

Topologia contínua no sulco: loops concêntricos rolando pro interior/canal
autoral, pesos por banda L/R (lembrar espelho l/r do jogo), morphs
`entry_open_l/r` dirigidos por contato (mãos dela + penetração), patch/lineart
desligam quando a fonte ler sozinha. Ânus na mesma malha, sem alvo no zoom.
Detalhe em `workspace/proactivity/rota-vagina-fonte-2026-12-19.md`.
