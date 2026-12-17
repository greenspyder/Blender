# Rosto do zero na blow (2026-12-17)

Lucas: rosto feio, olho feio, nada a ver com a ref blow_novas;
fazer rosto+lingua+garganta do zero como a vagina, antes do Kimi
(que fica com o papel principal do rosto bonito/seios).

## Variantes renderizadas e lidas (Godot real, zoom rosto)
- A palpebra 0,38/0,26 rad: abre mais, esclera maior. Rejeitada.
- B olho da malha escondido (alpha 0): buraco escuro. Rejeitada.
- C/D/E/F amendoa desenhada + iris pequena: patch palido flutuante
  + crescente escuro da orbita; iris pequena leu, resto nao.
  Rejeitada.
- G recolor: esclera tom de pele rosado, iris castanha escura,
  glare fora, blush alpha 0,44->0,62. Ficou.
- H/final: G + arcos desenhados de cilios/palpebra baixa/
  sobrancelha ancorados em DEF-brow.B.*.002/DEF-cheek.T.*.001,
  so na blow_grossa.

## Medidas inalteradas
Funda 142,0 mm, rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6 graus.
Raio-X funda: lingua rosa sob a haste dentro da boca/garganta.

## Testes PASS
blow_grossa_xray (FAILURES 0), internal_anatomy, male_body_toggle,
pose_registry_contract. 0 SCRIPT ERROR no render final.

## Residual honesto
Olho ainda grande e sobrancelha triangular da malha continuam --
geometria, nao desenho; franja capacete segue. E o teto local:
rosto bonito igual a ref e papel principal do Kimi, como Lucas
definiu. Sem prova no S25, 0.1 aberto.
