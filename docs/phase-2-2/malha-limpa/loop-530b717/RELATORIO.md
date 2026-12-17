# Loop 530b717 — opening: baixo da bunda, topo, patch, polegar

Base: `530b717`. Referencias b1 1,17s e 81 2,50s/4,33s. Prints Godot
real sem roupa, mesma camera antes/depois (traseira, perfil, palco),
folha lida inteira antes de anunciar.

## Causa raiz

O blend shape `opening` e NORMALIZED (posicao absoluta aberta,
medido: `body_011 mode=0`). O campo analitico so deformava a base
fechada; a aberta julgada ficava identica (depois3=depois4 byte a
byte). Agora `_disp()` e aplicado tambem ao blend, nas coordenadas
abertas dele. Patch/canal (mesma malha) fora do campo da bunda e
vertices de braco/mao mascarados por peso dos binds da Skin.

## Mudancas

- Baixo da bunda (Lucas: duas asas unindo as coxas): arco sob cada
  banda, canto externo/interno sobem e recolhem, ponto baixo perto
  de ax=0,105, coxa alta alarga p/ divisao sutil. Envelope suave.
- Topo/cintura: canto superior desce/recolhe p/ dentro e p/ frente.
- Patch v6 (`editar_patch_opening_v6.py`): folha estreita/vertical,
  anus aberto 22,6 -> 17,9 mm, vagina aberta 31,2 -> 25,4 mm,
  lobos menos saturados, fenda central escura, anus rosado.
- Polegar oposicao leve e alvo do punho mais medial/baixo/tras:
  polegar aberto x +-138 -> +-100 mm, y 954 -> 971 mm.

## Verificacao

8 renders finais Godot real, 0 SCRIPT ERROR. Testes PASS:
blow_grossa_xray 14/14, v4_contact_limit, internal_anatomy,
teste_controles_02, male_body_toggle 9/9.

## Residuais honestos

Melhorou, nao fechou: topo ainda prateleira larga com canto
quadrado; baixo ainda slab/asas embora com arco e cantos subindo;
anus ainda losango escuro pequeno; patch dois lobos em zoom;
maos em garra nas laterais, mao distante flutua no palco 3/4;
perfil com undercut forte. Proximo: geometria da casca
topo/baixo (nao so campo) e rotacao da mao. Sem S25; 0.1 aberto.
