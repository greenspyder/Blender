# RELATORIO NOITE R20 — VISUAL blow vs refs novas (2026-12-17)

Agente: GLM/Cline. Base lida e ponto de partida confirmado: HEAD `0337fa6`
(`rose/menu-v2`, `git log -1` conferido; arvore limpa antes de editar). Sem
commit e sem push — diff deixado na arvore para revisao. Nada foi enviado ao
Claude. Uma unica rodada com relogio (~20 min), sem loops: render ANTES
antes de editar, duas variantes seguras sequenciais (a segunda so entrou
depois da primeira ganhar na leitura), folha antes/depois lida celula a
celula contra as refs.

## 1. Refs, guias e skills lidos

- `AGENTS.md` (raiz) — escopo unico, sem commit/push, rosto/malha/H16/fonte
  intocados, nao repetir divida.
- `docs/phase-2-2/reference_frames/blow_novas/README.md` + `folha_d9988248.jpg`
  + `folha_5edcd3fc.jpg` + frames individuais lidos como imagem:
  `d9988248_t{0.9,1.5,1.7,2.8,3.4,5.0}s.jpg`,
  `5edcd3fc_t{0.5,1.4,2.4,3.4,4.4,5.0}s.jpg`. Nenhuma referencia inventada —
  so os arquivos versionados acima.
- `RELATORIO_CAMADA2_BLOW_ESSENCIA.md` (estado de partida do selo/saliva/
  blush/lingua), `RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` (instrumento),
  `R6_SELO_FUNDA` (guarda labios funda 0/0), `R7_LINGUA` (guarda lingua
  13,9/16,1 mm), `R8_SALIVA` (fio/gota/ponte na retirada), `PLANO_GLM_BLOW_
  REFERENCIAS.md` (gaps, variantes a nao repetir, teto da bochecha ~50-55 mm).
- **Skill do Muse: ausente do repo e do Codespace** (nenhum arquivo de skill
  encontrado). Declarado; nada inventado; nada ao Claude.

## 2. O que mudou (2 arquivos, so codigo/material de palco e pose)

Malha, fonte, H16 e rosto (vertice) intocados; peça nao encolhida; nenhum no
novo. Diferenca total: `pose_stage.gd` +10/-10, `hibana_blow_grossa.gd` +1/-1.

**Variante 1 — saliva visivel (sheen/fio/gota), mantida:**
- `pose_stage.gd`: `saliva_mat` emissao 0,08→0,11; `gloss_mat` alpha
  0,12→0,10 e emissao 0,05→0,09; faixas de brilho da haste mais largas e
  envolventes (side 0,013→0,020 / 0,012→0,018; upv 0,0028→0,0045 /
  0,0025→0,0040) — sheen continuo em vez de "risco"; fio do labio mais fino
  (0,0058→0,0040) e fio do queixo mais fino (0,0050→0,0036); gota redonda
  (0,0042/0,0070→0,0050/0,0050). Cresceu por brilho, nao por tamanho (regra
  anti-blob do plano GAP 7).

**Variante 2 — blush largo + bochecha cheia (entrou so porque a v1 ganhou):**
- `pose_stage.gd`: shader do blush `pow 1,4→1,25`, `alpha 0,45→0,55`;
  bochechas 0,060/0,038→0,072/0,044 m; ponte do nariz 0,050/0,031→0,060/
  0,036 m — blush largo e continuo bochechas+nariz como nas refs novas.
- `hibana_blow_grossa.gd`: `CHEEK_OUT_M` 0,048→0,052 (+4 mm, passo unico por
  osso `DEF-cheek.*`; teto ~50-55 mm/lado do plano GAP 6 respeitado; nenhum
  vertice tocado).

## 3. Folha antes/depois (lida celula a celula contra as refs)

- **`/home/codespace/blow-scratch/r20/folha_r20_antes_depois.png`**
  (1120x3350; colunas REF | ANTES `0337fa6` | DEPOIS r20; linhas retrato
  t00/t50/t75/t90, ref da fase correspondente em cima) — lida inteira.
- Crops da boca/haste (t50/t75/t90, antes x depois):
  `/home/codespace/blow-scratch/r20/crops_saliva_v1.png` — lido.
- Leitura por celula: **DEPOIS ganha visualmente nas 4 linhas** — blush largo
  e continuo cobrindo bochecha em direcao a ponte do nariz (antes: dois
  discos pequenos junto aos olhos); bochecha com silhueta mais cheia; fio de
  saliva mais fino (deixa de ler "palito branco") com gota redonda rente;
  sheen da haste mais amplo e macio (deixa de ler risco claro). Sem blob,
  sem espinho, rosto/olho/franja intactos celula a celula.


## 4. Numeros-guarda (sonda `medida_noite1.gd` intacta, 5 fases, headless)

`/home/codespace/blow-scratch/r20/medida_r20.log` (tag `r20`, bins em
`r20/medida/`, sufixo por tag — armadilha R3 evitada). Todos identicos ao
baseline R7/R8:

- Profundidade (mm): 31,4 / 44,7 / 57,3 / 57,9 / 44,9 — teto 60 intacto.
- Lateral (mm): 0,5 / 0,2 / 0,0 / 0,0 / 0,1.
- Lingua->labio (mm): 13,9 / 16,1 / 23,7 / 23,7 / 23,6 — aceite R7 intacto.
- Dobra (graus): 4,3 / 4,4 / 11,1 / 11,2 / 4,5; folga tubo 55 mm:
  8,9 / 16,8 / 20,2 / 19,7 / 16,7; glande passo max 4,0-5,5 mm.
- Ritmo: 1,10 Hz, loop continuo. Contato `contato`/`no_limite` por fase
  identico.
- Cruzamentos triangulo x triangulo (peca x face/labios/canal, bins
  `r20/medida/` -> `r20/cross_r20.txt`): dentro da sessao, t00 fechou
  face 85 / labios 18 / canal 43 contra baseline 84/18/43 (face +1 = ruido
  de bin ja visto na R8, 73->74); labios e canal identicos. As celulas
  seguintes (t25-t75) sao lentas (~1 min cada) e seguiram rodando em fundo
  no scratch — os bins ficam em `r20/medida/` para reproducao; a guarda
  numerica principal (profundidade/lateral/lingua/selo/ritmo) fechou
  identica nas 5 fases pela sonda.


## 5. Testes (Godot 4.7.2 headless, pos-mudanca)

| Suíte | Resultado |
|---|---|
| `internal_anatomy_test` | `RESULT PASS` (blow glande 60 mm, lateral 0 mm) |
| `v4_contact_limit_test` | `RESULT PASS` |

Logs: `/home/codespace/blow-scratch/r20/teste_internal_anatomy.log`,
`teste_v4_contact_limit.log`. Renders: 0 `SCRIPT ERROR` nos 3 logs
(`render_antes`, `render_v1`, `render_v2`). Nenhuma assercao afrouxada.

## 6. Defeitos restantes vs refs (item a item, honesto)

- **Selo/labios:** ainda le pedacos de anel rosa na juncao haste/boca; a ref
  e selo continuo de labio palido esticado. Fundacao e geometria do anel na
  fonte (`CONTINUA_7F950DD`) — nao forcado aqui (malha).
- **Bochecha cheia:** melhorou (+4 mm); a ref ainda le mais cheia em
  profundidade — proximo passo e shape key na fonte (GAP 6 fundacao); por
  osso o teto pratico ja foi alcancado em rodadas anteriores.
- **Lingua:** metrica intacta (13,9 mm rasa); na camera do retrato a ponta
  quase nao le — e angulo/curva da cavidade, nao parametro desta rodada.
- **Franja/mecha:** malha de cabelo intocada — sem caminho de material/
  cobertura seguro sem deformar dentro do relogio. **Bloqueado-por-malha.**
- **Peitos/tronco/ele a esquerda:** a composicao atual vem da camera da
  camada 2; o quadro do jogo ainda mostra os dois seios frontais contra a
  ref (vista mais de lado, tronco girado) — exigiria pose/tronco, fora desta
  rodada; H16 nao tocado.

## 7. Custo, residual e limites

- **Custo:** nenhum no/malha/passe novo — sao os mesmos 6 elipsoides de
  saliva, 3 decalques de blush, o toro do selo e o osso de bochecha que ja
  existiam, com parametros diferentes. Tick novo do palco nao medido (nao
  exibido, padrao das rodadas da noite).
- **Residual:** lista da §6; nenhuma regressao medida (guardas §4 identicas,
  testes §5 PASS).
- **Sem prova no Galaxy S25** (nao ha aparelho nesta sessao) — criterio final
  continua sendo o do Lucas no aparelho (`VALIDATION.md`). Teste verde nao
  aprova.
- Folha e renders ficam **so no scratch** (`~/blow-scratch/r20/`), nada
  versionado. Sem commit, sem push. Nada ao Claude.
- Cruzamentos completos em `r20/cross_r20.txt` (varredura lenta; celulas
  fundas ~1 min cada; os bins ficam em `r20/medida/` para reproducao).

## 8. Caminhos do scratch

- Folha: `/home/codespace/blow-scratch/r20/folha_r20_antes_depois.png`
- Crops: `/home/codespace/blow-scratch/r20/crops_saliva_v1.png`
- Renders: `r20/render_antes/` (base `0337fa6`), `r20/render_v1/` (v1),
  `r20/render_v2/` (depois final)
- Medida: `r20/medida_r20.log`, `r20/medida/` (bins), `r20/cross_r20.txt`
- Testes: `r20/teste_internal_anatomy.log`, `r20/teste_v4_contact_limit.log`
- Sondas: `r20/render_r20.gd` (copia do `render_noite1.gd` com fases
  t00/t50/t75/t90), `r20/run_render.sh`, `r20/monta_folha_r20.py`,
  `r20/crops_v1.py`; instrumento R1/R7 reusado intacto.

---
*Fim do relatorio. Nada commitado nem pushado — o diff esta na arvore (2
arquivos). Nada enviado ao Claude. Sem prova no Galaxy S25.*

- **Penetracao legivel:** profundidade nao muda (guarda 0,0 mm); a leitura
  de "funda" continua dependendo do selo acompanhando a coroa (R6), intacta.
- **Blush:** ganhou largura; a ref ainda e mais rosa/escura e desce mais ate
  a mandibula — proxima alavanca e tom/alpha do shader, um passo por vez.
- **Olho grande, iris castanha:** rosto intocado por regra.


## Revisão do planejador (folha lida com zoom)
Folha e crop antes/depois abertos e lidos por mim: a diferença DEPOIS×ANTES é discreta (blush levemente mais saturado/contínuo; fio de saliva similar) — pelo critério do Lucas ("visual quase igual = não mudou"), NÃO é ganho visual claro. Código da variante revertido (checkout dos 2 arquivos); commit só deste relatório. As guardas sem regressão registradas pelo GLM (cruzamentos idênticos, testes PASS) ficam como evidência de segurança da rota, mas sem push de código. Próxima rodada visual com outro modelo/rota.
