# Folha de validação visual da ROSE

Estado: vigente (2026-12-22, criado sobre a ponta `fda54382`).
Dono da receita da folha — o critério de aceite visual do projeto.
Estado/foco/medidas moram no
[`ESTADO.md`](ESTADO.md); código em
[`phase-2-2/GUIA_IA_CODIGO.md`](phase-2-2/GUIA_IA_CODIGO.md); testes em
[`RODAR_E_TESTAR.md`](RODAR_E_TESTAR.md); mapa de docs no
[`INDEX.md`](INDEX.md); porta de entrada no [`../AGENTS.md`](../AGENTS.md).

## O que a folha é (e o que ela não é)

A folha é a prova de uma rodada visual: render no **Godot real**,
lido inteiro contra a referência antes de qualquer afirmação.
Métrica sem ganho visual claro na folha não conta como progresso;
folha quase igual à base = nada mudou. Variante feia/engraçada é
rejeitada e revertida, e quem entrega nomeia o defeito antes de
anunciar. Prints de entrega são renderizados por quem integra, no
Godot real — executor externo entrega código + medida reproduzível,
nunca o print como prova. Sem prova no Galaxy S25, 0.1/0.0.5 seguem
abertos mesmo com folha boa.

## Montagem padrão (por pose julgada)

Três faixas, nesta ordem, mesma pose:

1. **Referência** (topo) — frame da referência da pose (ver onde
   moram, abaixo), no mesmo enquadramento julgado.
2. **Base** (meio) — render da ponta **antes** da rodada.
3. **Atual** (baixo) — render depois da mudança, **zoom na parte
   julgada ocupando pelo menos metade da largura** da faixa.

Regras de comparabilidade — sem elas a folha não prova nada:

- Mesma câmera, mesma luz, mesmo tempo de ciclo nas três faixas;
  mudou a câmera, a comparação recomeça (base nova).
- Fases que a pose exige, lado a lado: na `blow_grossa`, **funda
  total + penetração média (meio do curso, igual ao vídeo) +
  retirada** (Lucas, 2026-12-26; média t1,17 ≈ 93,7 mm entre
  retirada 41,1 e funda 99,8 (Lucas 2026-12-27: "Pode ser uns 100 mm a funda"; média/retirada redefinidas proporcionalmente abaixo da funda), mesma câmera/luz, ref/base/atual;
  penetração média também onde aplicável nas outras poses);
  raio-X julga com referência de raio-X, não com frame normal.
- Corpo **sem roupa de verdade** ao validar corpo (inclui ocultar o
  casaco `body_010`); parte julgada legível e voltada à câmera —
  render que não mostra a parte não conta.
- Sem UI na imagem; chão visível quando o item julgado é apoio;
  régua de 10 cm quando a medida importa para o julgamento.
- Folha de **forma** (luz de volume, cabelo oculto quando cobre a
  parte julgada) ao lado da folha na **luz do jogo** quando a rodada
  é de forma/malha — uma não substitui a outra.
- Ler a imagem **inteira**, os dois corpos, antes de anunciar:
  defeito fora do zoom (rosto quebrado, parceiro fundido, mão
  garra) reprova a rodada mesmo com o zoom bom.

## Onde moram as referências

Na árvore do repo (checkout sparse pode não materializar; antes de
declarar ausente, confira `git ls-tree -r HEAD <caminho>`):

- `docs/phase-2-2/reference_frames/blow_novas/` — folhas de referência
  da blow (`folha_d9988248.jpg`, `folha_5edcd3fc.jpg`, 12 frames).
- `docs/phase-2-2/reference_frames/blender_hibana/` — prints Blender
  da Hibana sem roupa.

Comparação é contra a referência da pose (V30 na mesma pose para o
corpo), adaptada ao nosso 3D — não cópia literal do 2D. Sem
equivalente direto na referência, declare isso na folha/relatório em
vez de forçar comparação. Defeito de uma pose não se transfere para
outra sem conferir naquela pose.

## Render (o que já é receita, o que falta versionar)

- Binário e import: ver [`RODAR_E_TESTAR.md`](RODAR_E_TESTAR.md)
  (Godot 4.7.2; `--import` após trocar GLB, senão o cache serve
  malha velha). Um Godot por vez no mesmo projeto.
- **Lacuna conhecida (2026-12-22):** não há script de folha/render
  versionado no repo — só as imagens resultantes nos relatórios.
  Câmera/tempos canônicos por pose vivem nos scripts de sonda de
  cada rodada, fora da árvore. Até um script de folha ser
  versionado, cada rodada registra no relatório: câmera, tempo(s)
  de ciclo, pose/fase e comando usados, para a próxima reproduzir.
  Versionar esse script é o próximo passo desta receita; sem ele,
  este documento descreve a montagem e o julgamento, não um
  comando único.

## Nomenclatura e onde salvar

- Folha da rodada junto do relatório dela, em
  `docs/phase-2-2/fisica-0.0.5/` (frente blow) ou na pasta da
  frente: `folha_<rodada>.jpg` (+ `zoom_<rodada>.jpg` quando o zoom
  não couber legível na folha). Relatório `RELATORIO_<RODADA>.md`
  cita a folha, a ponta base, medidas antes/depois e o veredito.
- Prints para o Lucas: pacote final por padrão; zoom na hora quando
  ele pede, e print quando ficar visivelmente melhor — não convidar
  a testar antes de a evolução ser visível na folha.

## Checklist de leitura (antes de anunciar)

1. Referência, base e atual na mesma pose/câmera/luz/tempo?
2. Zoom da parte julgada ≥ metade da largura, funda+média+retirada (blow)?
3. Corpo sem roupa de verdade, parte julgada legível?
4. Imagem inteira lida — rosto intacto, olho visível, boca grudada
   e legível, parceiro sem fundir, nada estranho fora do zoom?
5. Ganho **claro** contra a base, ou é "quase igual" (= sem ganho)?
6. Medidas que não regridem conferidas (guia) e testes mínimos da
   área verdes, 0 `SCRIPT ERROR`?
7. Residual nomeado e próximo passo dito — sem vender esperança?

Se qualquer item falhar, a rodada não está provada: corrija,
reverta a variante feia ou declare o bloqueio plainamente.
