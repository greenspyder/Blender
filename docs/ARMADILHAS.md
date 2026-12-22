# Armadilhas provadas ROSE (não redescobrir)

Estado: vigente (2026-12-22, rascunhado sobre a ponta `fda54382`).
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

## Rosto e boca (causas provadas 2026-12-21)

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
  (2026-12-22, `RELATORIO_RAIO_X_PECA_2026-12-22.md`). Se a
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

## Documentação

- **Documento sem data/ponta/estado parece vigente.** Doc novo
  nasce com cabeçalho (data, ponta, vigente/histórico/superado por
  X) e uma linha no `INDEX.md` na mesma rodada; histórico se
  etiqueta, não se apaga.
- **Número copiado diverge.** Medida mora em `ESTADO.md`, rigidez
  de canal mora no código, receita mora no dono dela; os outros
  documentos apontam, não copiam.
