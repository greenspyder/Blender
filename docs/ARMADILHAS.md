# Armadilhas provadas ROSE (não redescobrir)

Estado: vigente (2026-12-22, atualizado sobre a ponta `273851c4`).
Dono único de: causa provada que já custou rodada e volta se ninguém
registrar. Regra mora no documento dono do assunto (`ESTADO.md`,
`FOLHA.md`, `BAKE_MALHA.md`, `FISICA_CONTATO.md`,
`RODAR_E_TESTAR.md`, `phase-2-2/GUIA_IA_CODIGO.md`); aqui mora o
sintoma → causa → sonda que provou. Armadilha nova entra aqui na
mesma rodada em que for provada, com a rodada/commit que provou.
Se o código divergir daqui, o código manda e este documento se corrige.

## Árvore, ponta e checkout

- **Worktree velha não é a ponta.** Confira `ls-remote` de
  `greenspyder/Blender` branch `rose/menu-v2` antes de cada rodada;
  worktrees em scratch são de rodadas antigas.
- **Sparse-checkout mente sobre ausência.** Auditoria em checkout
  sparse afirmou que bake e `reference_frames/` não estavam na
  árvore; estavam — o sparse é que não materializa. Antes de
  declarar caminho ausente: `git ls-tree -r HEAD <caminho>`.
- **Checkout completo pode estourar a quota de disco.** Use sparse
  (docs + área da rodada) e confira `df -h` antes de clonar.
- **Stubs vazios no `pose_stage_core.gd` não são código morto:**
  são sobrescritos em `pose_stage.gd` (a cena instancia este).
  Auditoria de morto que apagar stub quebra o palco.
- **Um Godot por vez, um dono por área.** Não pise em worktree de
  outro agente; frente já ativa não se duplica.
- **Autorização de ponta não carrega entre pontas/agentes.** Aviso de
  segurança de ponta nova exige palavra fresca de Lucas nomeando a ponta;
  permissão permanente e autorização da ponta anterior não destravam a
  nova. Travou: pedir rápido com a opção pronta e pivotar de frente no
  mesmo turno, sem parar a cadeia.

## Godot, import e teste

- **`--script` não reimporta GLB.** O cache `.godot/imported`
  serve a malha velha byte-idêntica e o teste passa sobre o GLB
  anterior. Trocou `hibana.glb`: reimporte antes de medir/renderizar
  (receita em `RODAR_E_TESTAR.md`).
- **Runner sem palco pula teste que menciona `pose_stage`** (4 dos
  6 mínimos na conferência de 2026-12-22). Verde do runner não
  prova os mínimos; rode os seis nomeados.
- **Teste verde ≠ aprovado.** Sem prova no Galaxy S25, 0.1/0.0.5
  seguem abertos; métrica sem ganho visual na folha não é progresso
  (ganho externo pago integra mesmo interno, regressão visual nunca).
- **Teste ROSE é SceneTree, não gdUnit4; empacotamento só via
  `package_integration.py`.** Receita executável mora em
  `RODAR_E_TESTAR.md` — guia genérico de Godot não prevalece sobre ela.
- **Comentário inline no meio de linha de continuação**
  GDScript/Python anula fórmula/`else` em silêncio. Comentário em
  linha própria; confira render e diff.

## Bake e malha fonte

- **Env do bake sem prefixo `HF_` não alcança a etapa final** do
  `fix_face_source_005hf.py` (que manda no cabelo). `FACE_FIX=0` é
  sonda, não configuração.
- **Editar GLB na mão não dura:** a próxima rodada de bake apaga.
  Forma durável entra no `bake_rosto_glb.py`/fix; defaults devem
  reproduzir o GLB por md5, mas o md5 vigente não está registrado
  (ver `BAKE_MALHA.md` — inclusive os caminhos absolutos de
  scratch ainda hardcoded).
- **Shader Eevee não vai pra glTF:** bake todo procedural em textura
  antes de exportar e confira rosto/pele no Godot.
- **Casca velha não se remenda:** defeito já presente no controle
  sem corretivos e ausente na fonte = reconstruir da fonte, não
  empilhar corretivo (ver `phase-2-2/APRENDIZADO_CASCA_VELHA.md`).

## Malha × remendo / física × pose

- **Dose saturando = ir à topologia/fonte, não aumentar a dose.**
  Rodadas ga–hd (2026-12-21) saturaram sem ganho; o ganho veio de fechar
  buraco na fonte (hf). Residual repetido, deslocamento que só mancha ou
  remendo cobrindo remendo: parar o remendo e ir à fonte (critério e
  sondas em `phase-2-2/CRITERIO_MALHA_VS_REMENDO.md`).
- **Contato é física runtime, nunca forma congelada.** Selo labial,
  bochecha acompanhando a boca, língua, saliva e garganta/canal
  esticando decidem por contato; boca congelada sem ler aberta foi o
  erro que gerou a regra (2026-12-18). Canais e regras em
  `FISICA_CONTATO.md`.
- **Saboneteira/clavícula procedural falhou em 3 variantes.** Não
  repetir geometria procedural ali; rota futura é normais recalculadas
  + lineart.

## Rosto e boca (causas provadas 2026-12-21)

- **Chamada "inútil" que calibra a mira (2026-12-27):** remover
  `_canal_skin_target("garganta")` de `_blow_pin_ring()` por
  parecer sem uso mudou eixo/selo/folha inteira — a coleta da pele
  do canal precisa acontecer em repouso, antes do primeiro flush
  deformar o tubo. Otimização que muda timing de coleta não é
  equivalência; prove diff de imagem contra a base.

- **NORMAL do rosto não aparece na folha:** rosto roda UNSHADED
  + cor por vértice; sonda com NORMAL negado (prims .0–.5 de
  `Plane.011`) deu diff ≈ 0 no render (2026-12-22). Placa/mancha
  visível é geometria + `COLOR_0` + placas de blush/olho, não
  normal — não gaste rodada só de normal esperando a folha mudar.
- **Rebake por defaults ≠ GLB da árvore (2026-12-22):** rebakes
  limpos idênticos entre si (`4236c74e…`) divergem do vigente
  (`23693367…`, +40 bytes). Env de dose não registrada ou base
  de scratch mudada; pare a frente de malha nesse gate, não
  force dose (detalhe em `BAKE_MALHA.md`).

- **Triângulo preto/cunha no rosto eram buracos da pele**
  (`skin.face.003/004`), não sombra nem morph. Sonda: esconder o
  elemento; defeito que fica/cresce sem remendo é malha.
- **Sinal da pálpebra invertido** abria esclera triangular; fenda
  semicerrada demais apaga o olho. Alvo: olho visível, semicerrado,
  sem bege/oval de olho descolado.
- **Estranho que só aparece na inserção, sonde escondendo helpers
  runtime depois do drive**, um por vez, antes de redimensionar:
  "nariz de gato" era o arco do `LipRing` runtime; fita/ponta rosa
  era parede da bolsa vazando pelo fix e depois `LipPadBottom`
  runtime (não língua); oval escuro sob o olho era `OralCavity`
  vazando pela bochecha; boca preta solta é o morph `boca.fonte`.
  Esconder só na cena estática não prova nada — o drive recria.
- **Espeto/lasca rosa na funda é a `boca.fonte`, não a língua:**
  sonda esconder-elemento (2026-12-22) — esconder a superfície
  `tongue` não muda nada; esconder o nó `boca_fonte` mata espeto e
  lascas triangulares. `stretch` do facelab r2: morph `boca_abre`
  estica p99 7,52x, 47 triângulos dobrados. Teto no morph
  (0,5/0,7/0,85) não mata; contenção runtime só na funda (>90 mm,
  pads junto, senão oval rosa na bochecha) limpa sem apagar a
  retirada. Correção durável é topologia em anéis na fonte, atrás
  do gate de reprodução do bake.
- **Diâmetro usado como raio saturou a abertura** (0.0.5ie): a
  abertura segue o raio real da haste no plano do lábio, por física
  (ver `FISICA_CONTATO.md`). Confira unidade antes de dose.
- **Queixo/mandíbula nunca avançam** pra fingir abertura; quem puxa
  os lábios na retirada é a peça, por contato. Rosto intacto
  primeiro: nunca deformar o rosto só pra inserir a peça, e além
  do limite anatômico não entra (29,8 mm fora aceito por Lucas em
  2026-12-22 — não encolher além do ×0,87/×0,77 autorizado).
- **Raio-X ancorado nela, não na peça;** peça gelatinosa curvando
  inserida, reta/dura fora, visível dentro no raio-X.

## Corpo e pose

- **Raio-X sem peça dentro:** tubo `canal.garganta` com
  `no_depth_test` + prioridade alta desenha por cima da peça
  opaca ocluída pela cabeça — tubo lê placa e a peça some.
  Correção é render runtime: overlay da peça sem teste de
  profundidade depois do tubo, recortado no plano da boca
  (2026-12-22, `phase-2-2/fisica-0.0.5/RELATORIO_RAIO_X_PECA_2026-12-22.md`). Se a
  peça ler fora do tubo, é desencontro de geometria/física
  exposto pelo raio-X, não defeito do overlay.

- **`_l`/`_r` do jogo é espelhado vs esqueleto:** "l" do jogo =
  mão anatômica direita. Pegar por lado é requisito; confira o
  lado anatômico antes de dosar.
- **Nádega: abrir caminho, nunca afundar.** Bandas se afastam
  lateralmente; cratera localizada é erro pior que clipping.
- **Validar corpo sem roupa de verdade** (`body_010` oculto
  também); render que não mostra a parte julgada não conta, e
  defeito de uma pose não se transfere pra outra sem renderizar.
- **Cabeça grande pode ser câmera:** confira distância/enquadramento
  e re-renderize mais largo antes de escalar geometria.
- **Folha quase igual = sem ganho visual,** mesmo com métrica
  melhor. Variante feia é rejeitada e revertida; não empilhe
  corretivo sobre rodada que a folha já julgou pior.
- **Peça que afina sem bojo faz massa sumir.** Compressão runtime só
  pode afinar num ponto se a pressão levar a massa pra outro, com bojo
  compensatório visível — conservação de volume (Lucas, 2026-12-22).
  Sonda: perfil de diâmetro medido ao longo do caminho da peça, não
  leitura de um frame; afinamento sem bojo é defeito mesmo com a folha
  "mais limpa".
- **Dobra da peça é rotação distribuída por osso, não escala/shear.**
  Escala não-uniforme ou shear no osso distorce a seção da haste e
  quebra a conservação de volume acima. Sonda: variante de dobra 80°
  por osso na rodada peça×tubo (2026-12-22) jogou a ponta +33,2 mm
  lateral (`side_mm=33.2` em `v_bend80.log`, scratch
  `peca-tubo-2026-12-22/`), esticou o segmento e foi rejeitada.

## Performance

- **Captura só com `_drive_motion` mente no opening:** o drive
  pula lineart/outline quando há controles (a chamada final é
  `_apply_player_controls`, como no `_process` real). Folha que
  só chama drive mostra o patch vagina/ânus na posição fechada
  pendurado entre as coxas (gota/badge) enquanto o morph abre —
  defeito de captura, não do jogo (provado 2026-12-28 escondendo
  `PatchLineartEntrada` e chamando controles: desenho assenta no
  sulco). Captura de opening chama drive + controles antes do
  shot, igual ao frame real.

- **Cache de malha por `get_instance_id()` não acerta entre poses:**
  instanciar o GLB duplica os recursos de malha, então cada carga
  nasce com ids novos e o cache de campos de repouso
  (`buttock_*`/`roupa_fix`) reconstruía tudo mesmo assim (provado
  2026-12-27: tempos iguais com cache por id). Chave estável é
  assinatura da malha (superfícies, contagens, AABB, nomes de
  superfície/blend shape) + nome do nó + pose/parâmetros, com LRU
  pequeno pra não reter malha processada de todas as poses.

## Documentação

- **Documento sem data/ponta/estado parece vigente.** Doc novo
  nasce com cabeçalho (data, ponta, vigente/histórico/superado por
  X) e uma linha no `INDEX.md` na mesma rodada; histórico se
  etiqueta, não se apaga.
- **Número copiado diverge.** Medida mora em `ESTADO.md`, rigidez
  de canal mora no código, receita mora no dono dela; os outros
  documentos apontam, não copiam.
- **Número sem definição vira regressão/ganho falso.** "Profundidade"
  já teve definições diferentes entre relatórios (auditoria de docs
  2026-12-21, §4.3); métrica vigente precisa de definição no dono único
  (`ESTADO.md`), e relatório novo diz qual definição mediu.

## Executores externos e custo

- **Custo exibido no Cline não é confiável:** Helium mostrou US$0,0000
  e custou R$30 reais (2026-12-21). Externa só com teto duro e commit a
  cada ganho.
- **Não confundir OpenCode Go (assinatura) com saldo Zen/avulso nem
  chave Venice.** Verificar qual rota está rodando antes de afirmar
  custo ou saldo.
- **Nunca reiniciar Codespace/prompt em andamento sem necessidade
  provada** — restart já queimou token (2026-12-21).
- **Prints de entrega são do Muse no Godot real;** externo entrega só
  código + medida reproduzível.
- **Sandbox Claude só genérico:** nunca produto/personagem/pose/
  referência, nem disfarçado; grep 0 de nomes do produto antes de
  enviar; token nunca no chat.
