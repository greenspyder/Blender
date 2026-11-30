# Personagens e figurinos no Godot 4.7.2

## Jogar no PC ou no editor Android

Extraia um dos ZIPs numa pasta nova e importe o arquivo `project.godot` na raiz. Execute o projeto e abra **Personagem**. O cartão com **Em jogo** identifica a personagem ativa. Toque em **Selecionar** no outro cartão. A câmera conserva zoom e ângulos, e a nova personagem entra em pé. Um perfil com falha de preparação mantém a sessão atual.

Em **Ações**, escolha a postura e ative dois cartões, por exemplo **Elevar braços** e **Olhar ao redor**. Expanda o cartão para ajustar intensidade, amplitude, velocidade, pausa e repetição. A viabilidade do agachamento depende do apoio e da autoridade muscular. Arraste sobre o corpo para movê-lo. Arraste no cenário para orbitar e faça pinça para ajustar o zoom. O botão da câmera recentraliza o enquadramento.

Em **Vestuário**, escolha o figurino e alterne **Calcinha** e **Sutiã** separadamente. As peças ficam sob a roupa exterior e podem estar ocluídas. A seleção pertence a cada personagem. **Ajustar tecido por toque** usa a superfície visível. **Restaurar figurino** repõe o conjunto e as camadas iniciais. Para os demais controles, consulte o [guia da interface](GUIA_JOGADOR_1_3_3_2_4.md).

## Preparar um terceiro modelo

1. **Abra uma cópia no Blender.** Conserve a cena de autoria com seus drivers, constraints e alvos. Confira a unidade em metros, a altura do corpo, os pés no piso e o repouso. Registre os nomes dos ossos deformadores, auxiliares e malhas. Confira se o modificador Armature de cada peça aponta para a armature correta.
2. **Prepare o bind e as expressões.** A hierarquia pode conter ossos intermediários. Pelve, ombros e quadris precisam se situar nas articulações reais. Inspecione pesos perto das costuras, axilas e articulações. Remova grupos de controle sem influência deformadora. Normalize os pesos e compare o resultado em pose com o original. Se houver drivers, preserve seu valor avaliado na derivada e deixe cada shape key editável. Verifique cada alvo após exportar.
3. **Exporte em GLB.** Selecione a armature e as malhas destinadas ao jogo. Habilite skinning, morph targets e conversão para Y acima. Use até oito influências por vértice. Incorpore as imagens usadas pelo material. Converta shaders procedurais em materiais ou texturas compatíveis. Teste a cena importada antes de aplicar modificadores que alteram a topologia. Mantenha as curvas e rigs de controle no Blender original.
4. **Importe no Godot.** Coloque o GLB em `assets/`, abra o projeto e verifique o caminho de Skeleton3D, o albedo e os morphs. Configure uma cena 3D em metros, com +Y acima e +Z à frente. Corrija escala não uniforme na autoria. Um perfil pode declarar uma rotação ou escala uniforme do modelo.
5. **Crie o perfil.** No Inspector, crie um Resource com `rig/character_profile.gd`. Informe `character_id` único, `display_name`, `model_path`, `skeleton_path` e uma miniatura do jogo. Preencha `bones` com os 16 papéis físicos dos exemplos abaixo. Marque pescoço, clavículas, dedos e twists em `optional_bones`. Em `mesh_roles`, identifique a pele, face, roupa superior, inferior e calçados. O adaptador de bind em `rose_131.tres` pertence ao modelo legado.
6. **Calibre a física.** Meça os comprimentos da coxa e perna no repouso. Posicione `sole_offsets` no espaço local de cada pé. Configure as meias dimensões da sola e as caixas em frações do comprimento de perna. Ajuste `mass_kg` e os pesos relativos por região. Crie um recurso de `rig/active/muscle_profile.gd`. No Inspector, ajuste força em N, torque em N·m, amortecimento, raios e referencial das juntas. Observe os pés em pé e o apoio no banco antes de alterar os ganhos. Valide joelhos, tornozelos, recuperação e resposta à tração em ambas as laterais.
7. **Cadastre roupa, rosto e cabelo.** Associe os perfis descritos abaixo. Execute o validador de desenvolvimento. Registre o perfil no array `characters` de `gameplay/ui/characters.tres`. Abra a cena principal, selecione o cartão novo, alterne de volta e confira as preferências. A interface lê o catálogo automaticamente.

| Papel | Rosé | BUBUROSTO |
|---|---|---|
| Pelve, lombar, peito e cabeça | Base, Lumbar, Spine, Head | root_x, spine_02_x, spine_03_x, head_x |
| Braço, antebraço e mão à esquerda | UpperL, ForeL, PalmL | c_arm_twist_offset_l, forearm_stretch_l, hand_l |
| Coxa, perna e pé à esquerda | ThighL, ShinL, FootL | thigh_twist_l, leg_stretch_l, foot_l |

Preencha o lado direito com os nomes reais do GLB. Na BUBUROSTO, o meio da coxa contém um osso de stretch. O pivô do quadril corresponde a thigh_twist_l. Confira a posição de repouso antes de escolher um osso pelo nome.

## Figurinos, face e cabelo

Cada recurso em `cloth/outfits/` associa o identificador da peça a uma ou mais malhas. Configure material, banda de apoio em coordenadas de bind, distância entre partículas por qualidade e curso máximo em comprimentos de perna. Em `collider_roles`, escolha os segmentos que podem tocar a peça. Um conjunto reúne suas peças em `outfits`. As camadas independentes ficam em `layers`. `garment_models` permite anexar um GLB de roupa exportado sobre o rig da personagem. Amostre pose sentada, agachamento e caminhada. Confira UV, costuras, albedo e skin tanto em repouso quanto sob tração. Os controles de tecido usam o mesmo XPBD nos dois corpos.

No perfil facial, associe `smile`, `blink_l`, `blink_r`, `brows`, `jaw`, `gaze` e `emotion` aos alvos que existem. Exemplos reais incluem `Face/smile` na Rosé, `Rosto/Mouth_Smile01` e `@EyeBone_L_A01` na BUBUROSTO. O prefixo @ indica osso. A ausência de olhar ou emoção pode ser informada como opcional. Para cabelo intercambiável, mantenha as malhas e os materiais separados, informe `hair_parts`, o papel de fixação em `hair_attachment` e os ossos auxiliares existentes. Na Rosé as partes são Hair e Locks. A BUBUROSTO usa Cabelo e cinco mechas. Teste a fixação ao girar a cabeça.

## Reproduzir as derivadas

Os comandos abaixo partem da pasta que contém project.godot. Ajuste os caminhos dos arquivos de autoria e crie a pasta de saída. O repositório conserva BUBUROSTO.blend e ROSE_Clipes.blend na raiz. Extraia o projeto para editar uma cópia do pacote.

~~~sh
blender -b --disable-autoexec -P authoring/prepare_buburosto.py -- \
  /originais/BUBUROSTO.blend /saida/BUBUROSTO_Jogo.blend /saida/buburosto.glb
godot --headless --editor --import --quit
godot --headless --script tools/export_rig_base.gd -- /saida/base_rose.glb
blender -b --disable-autoexec -P authoring/prepare_rose_layers.py -- \
  /originais/ROSE_Clipes.blend /saida/base_rose.glb /saida/rose_layers.glb
~~~

Use Blender 5.1.2 para abrir a cena original da BUBUROSTO. A receita reúne os rigs de cabeça e corpo, conserva as formas avaliadas, converte curvas, corrige os pesos incompatíveis da calça e exporta imagens incorporadas. Drivers e shaders toon permanecem na fonte. A derivada usa materiais Principled. Caso recupere as duas imagens originais de rosto e íris, execute a primeira receita com `--textures /pasta/das/imagens`, reimporte, recapture a miniatura e compare o rosto.

## Validar e investigar

~~~sh
godot --headless --script tools/validate_character.gd
godot --headless --script tools/validate_character.gd -- res://rig/buburosto.tres
godot --headless --fixed-fps 60 --script tests/modular_body_test.gd
godot --headless --fixed-fps 60 --script tests/modular_garment_test.gd
python3 tools/validate_gameplay.py --output validation_modular/regressao
~~~

Um erro impeditivo produz saída diferente de zero. Para um osso ausente, confira o nome no Skeleton3D importado. Para hierarquia inválida, confira o ancestral semântico ou corrija a derivada preservando o bind global. Para peso inválido, inspecione a malha e o índice de vértice identificados. Para roupa ausente, compare os nomes de malha do perfil, o esqueleto de destino e os materiais nas superfícies. Declare em `textured_materials` os albedos obrigatórios. Avisos registram limitações como a textura ausente na fonte. Recomendações orientam a apresentação do catálogo. Opcionais identificam canais e ossos auxiliares indisponíveis. Esses diagnósticos ficam fora da interface do jogador.

## Contrato da 1.3.5.1

| Recurso | Convenção de integração | Evidência de aceitação |
|---|---|---|
| Geometria e escala | Usar a pose de bind e coordenadas do modelo. O perfil fornece dimensões corporais e o comprimento de perna para os limites físicos. | Conferir altura, repouso, rotação dos ossos e contatos na cena principal. |
| Rig e expressões | Preservar a skin, nomes de binds, morphs e canais de rosto usados pelo perfil. O observador de recuperação recebe papéis anatômicos pelo rig. | Exercitar cabeça, pescoço, posturas e troca de personagem. |
| Cabelo da BUBUROSTO | A peça de origem é `hair11.002`. O importador da derivada aplica o ajuste no espaço de bind. O módulo exportado usa o osso da cabeça, herda a cadeia do pescoço e conserva os UVs e o atlas de cabelo. | 9.845 triângulos, atlas de 256 px e erro de acompanhamento abaixo de 0,1 mm no ensaio de rotação. |
| Materiais | Usar materiais PBR simples, iluminação da cena e imagens incorporáveis. O rosto aproveita o difuso disponível no Blender e a íris tem textura substituta autorada. | Comparar rosto, orelhas, pescoço, ombros e sobrancelhas no mesmo enquadramento e iluminação. |
| Figurino | Cada perfil registra peças, malhas, banda de sustentação e propriedades de tecido. Após o desprendimento, a geometria é amostrada em espaço de mundo. | Preservar índices e canais UV da peça vestida. Conferir contato com o chão, cancelamento e restauração pelo catálogo. |
| Distribuição | O projeto Godot inclui GLB de entrada, módulos, textura facial, íris e configuração de pós-importação. O GLB autônomo preparado fica em `authoring/BUBUROSTO_1_3_5_1.glb` no ZIP. | Importar o projeto com cache vazio. No GLB autônomo conferir skin e bufferViews das imagens. |

Para reconstruir o GLB autônomo a partir da cena refinada, importe o projeto e execute `godot --headless --path . -s res://tools/export_buburosto.gd -- /caminho/BUBUROSTO_1_3_5_1.glb`. Os arquivos de estúdio originais continuam disponíveis na raiz do repositório. A derivada editável de jogo acompanha a pasta `authoring` da distribuição.
