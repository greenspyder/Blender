# malha57 — mãos opening planas, badge frontal morto, blush disco menor

Base: `dd02b9e1` (malha56). Prints guardados pro pacote final (ordem de Lucas);
folha ref/base/final em `~/workspace/scratch/malha57-2026-12-18/folha_ref_base_final.jpg`
(ref `folha_opening` b1/81 × base × final; opening aberta, base frontal, blow funda,
mesma câmera).

## Pesquisa

Mão natural: dedos fechando angulam pro centro da palma, curl escalonado
index→pinky lê orgânico, curl uniforme lê garra (grasp.study, mangaka.app,
wapopo.com — citados na rodada). Aplicado como variante A e rejeitado na folha:
curl mais forte quebra os dedos em cacos nesta malha; a ref 81 é mão plana
espalhada sobre a banda, então a rota certa aqui foi curl baixo.

## Sondas (esconder elemento)

- Sem `PatchLineartEntrada`: badge oval da entrada + alvo do ânus somem
  (4.464 px opening) — o desenho é o lineart inteiro; sem ele sobra cunha
  escura do patch. Entrada segue procedural no zoom (residual nomeado).
- Sem `OutlineDedo`/`Outline`: garra e mancha da coxa persistem (10/227 px).
- Badge frontal escuro (ampulheta na pelve da base) não era lineart nem
  `skin.patch.interior` (material nem existe no GLB — ramo morto): é a
  primitiva `canal.vaginal` visível na frente da pelve. Clarear cor não
  mudava (0 px); alpha 0 só na base mata o badge, contato/opening mantêm.
- Mancha escura na coxa interna: persiste em todas as sondas; suavizar a
  normal da dobra no sulco deu diff 0 na opening (região fora do envelope).
  Não é sombra (palco sem shadow) nem contato — morph/textura da fonte.
  Residual, próxima rota é fonte.

## Variantes (Godot real, opening t0/t2,0 + base + blow funda/rasa)

- A mãos curl escalonado forte + polegar: dedos mais fragmentados em cacos
  brancos — **rejeitada, cuidado com o feio**.
- B entrada suaves (interior/lineart/anel do ânus mais pálidos e finos):
  badge/alvo enfraquecem — ganho modesto; badge frontal intacto (causa outra).
- C blush bake X 2,3/A 0,24 + dobra suave: disco de blush fora da bochecha
  menor na base, mas blush concentra em círculo na blow; dobra diff 0.
- **D final** = B + mãos planas (curl 0,10/0,16/0,08) + `canal.vaginal`
  alpha 0 na base + umbigo tint mais claro + blush bake X 2,6/A 0,20/POW 0,7.
  Na folha: dedos longos pressionando a banda, menos garra/caco; pelve
  frontal limpa sem ampulheta; disco de blush menor atrás da mandíbula e
  blow segue rosa largo; entrada/ânus mais suaves.

## Refatoração/documentação

Defaults do `bake_rosto_glb.py` = malha57 (BLUSH_X 2,6, BLUSH_A 0,20,
BLUSH_POW 0,7); GLB final reproduz por md5 `eb851d40...` sem envs.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. Diff final×base >10: opening fechada 15.059 px, aberta
14.484 px, base 6.758 px, blow funda 5.043 px, rasa 5.590 px.
PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. 0 `SCRIPT ERROR`.

## Residual honesto

Mãos ainda pálidas/fragmentadas no zoom (forma/skinning da mão, não curl),
entrada badge procedural e alvo do ânus menores mas presentes, mancha escura
na coxa interna (fonte), disco de blush ainda visível atrás da mandíbula na
base, umbigo retângulo cinza pequeno, franja domo alto na blow. Diferença
ref×jogo ainda reconhecível — cadeia da noite segue sem parar. Sem prova no
S25, 0.1 aberto.
