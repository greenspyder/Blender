# malha68 — titjob meio-perfil separa o par + tronco/coxa dele finos

Base `8d747a97` (malha67), ponta conferida por `ls-remote`. Prints guardados pro pacote final (ordem de Lucas).

## Pesquisa
Silhueta/negative space: pose lê como forma preta em miniatura; abrir janelas entre massas e separar contornos dos dois personagens antes de detalhe (sarahclaritystudios.com/chapter-4-pose-readability-and-tangents; charagacha.com/blog/character-silhouette). Encenação dele, não malha nem remendo; contato segue runtime, sem aperto inicial na titjob.

## Variantes (Godot real, retrato 720x1280)
- A tronco/coxa dele finos só na titjob (escala perpendicular spine 0,84, thigh/shin 0,86; pelve/peça intactos): massa menor, leitura quase igual sozinha.
- B A + reclina coluna 0,30→0,38x3: quase igual sozinha.
- C câmera frontal (-0,60/1,60/2,40): encosto da cadeira bloqueia o par — rejeitada.
- D câmera perfil (-2,60/1,50/0,35): perfil ajoelhado dela separa, par pequeno/topo vazio.
- E câmera meio-perfil (-2,15/1,62/0,95, mira y 1,05): corpo/seio/braço dela legíveis, par maior — ganho claro.
- F final = E + joelhos dele abertos +-0,38 + amazon curl dela 0,75/0,90/0,65 + bake EYE_Y 1,70/NOTCH 0,040/BLUSH_A 0,32. Nenhuma variante feia/engraçada entrou.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,4 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 404.270 px (câmera move o quadro), amazon 3.471, blow funda 3.354 / rasa 3.443, ride 195, opening 0. PASS: blow_grossa_xray (FAILURES 0), internal_anatomy, male_body_toggle, pose_registry_contract. Defaults do bake = malha68, GLB sem envs reproduz por md5 `526c8614...`.

## Residual
Titjob peça entre os seios ainda não lê (coxa/tronco dele no centro), rosto dela atrás do cabelo/tronco dele, perna longa dele; amazon indicador ainda apontando e massa dele embaixo; ride ele sem rosto/braço legível e peça não lê no contato; franja domo alto, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia segue. Sem prova no S25, 0.1 aberto.
