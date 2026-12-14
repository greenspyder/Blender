# ROSE 1.3.4.1 · Personagens e vestuário

## Usar no Android ou PC

Extraia o ZIP em uma pasta nova e importe o arquivo `project.godot` da raiz no Godot 4.7.2. Em **Vestuário**, cada botão de peça funciona de modo independente. **Só roupa íntima** veste calcinha e sutiã e retira as peças externas, inclusive quando existem preferências de uma versão anterior. **Restaurar figurino** recompõe o conjunto da personagem atual.

Na primeira abertura, ambas começam com calcinha e sutiã. As escolhas salvas continuam valendo por personagem. Em **Vestuário**, vista o short e ative **Ajustar tecido por toque**. Pegue a borda, puxe para baixo, pare, solte e toque no tecido na posição em que ele ficou. A peça solta conserva a forma exibida e as velocidades dos pontos de tecido na transição para o solver XPBD livre. Gravidade, chão e colisores corporais atuam durante o arraste e depois de soltar. As colisões são aproximadas e a posição da peça solta dura a sessão.

Para testar o contato corporal da BUBUROSTO, feche Vestuário, use **Voltar ao corpo** se o ajuste de tecido estiver ligado, gire a câmera para trás e pressione um dos lados do quadril. Um segundo dedo atua no outro lado. Um toque curto ou um arraste curto e rápido aplica um impulso. Os canais locais também deformam calça e forro.

## Modelos e encaixe

A túnica de passeio foi retirada do catálogo da Rosé. O recurso de autoria continua arquivado. A seleção de um conjunto antigo indisponível recai no original. As duas personagens compartilham o controlador de tecido e o seletor de peças.

Na BUBUROSTO, o processamento de importação em `assets/refine_buburosto.gd` usa a própria malha corporal em repouso. O módulo padrão é o objeto original hair11.002. Os seis componentes antigos ficam fora da cena de jogo. A abertura posterior do rosto recebe um fechamento ligado ao osso da cabeça. A armature, os morphs faciais e o arquivo Blender do estúdio permanecem disponíveis.

| Peça | Adaptação da BUBUROSTO |
|---|---|
| Blusa | Recorte do tronco com cavas, decote e folga externa. Conserva a estampa da peça original. |
| Sutiã | Recorte curto com borda e distância do corpo próprias. Usa a área lisa do tecido e tem controle independente. |
| Calça | Novo recorte bilateral sobre a pelve e as pernas, folga por altura, pesos interpolados e amostra repetível do xadrez de autoria. |
| Calcinha | Projeção da peça de renda sobre o corpo e transferência local de pesos entre ossos correspondentes. Mantém materiais, UVs e topologia da peça. |

A blusa, o sutiã e a calça interpolam os pesos nos limites do recorte e usam o mesmo bind do corpo. A resposta ao contato continua a cargo do solver XPBD. O ajuste destina-se às posturas e aos gestos ensaiados. A simulação tem limites de interpenetração, sobretudo em poses extremas e entre camadas sobrepostas.

## Olhos e fidelidade facial

A investigação dos arquivos Blender da base encontrou as referências de imagem na BUBUROSTO. Não foi localizada uma cópia recuperável de `kobeni_eyes.png` nem de `Avatar_Girl_Sword_Furina_Tex_Face_Diffuse.png`. A versão inclui uma íris provisória castanha aplicada à malha original dos olhos quando o material chega sem textura. A pele facial e o pescoço usam uma cor contínua. As sobrancelhas mantêm a geometria e os canais de expressão. A comparação com o rosto de autoria depende dos dois PNGs. Com eles, execute novamente a receita Blender com `--textures` e reimporte o GLB. O importador preserva uma textura ocular já presente.

## Evidências

As capturas em `validation_refinement/capturas/` foram obtidas da cena real com Godot 4.7.2, X11 e Mesa llvmpipe. As imagens 0, 1 e 2 registram cada personagem em pé, sentada e agachada. As demais registram as camadas, o menu vertical e o rosto da BUBUROSTO. O retrato do seletor foi recortado da captura do jogo.

Os 44 cenários de regressão e as verificações de sintaxe estão em `validation_refinement/regressao/`. O teste `garment_removal_test.gd` envia toque, arraste, cancelamento e soltura ao viewport na orientação vertical. Confere visibilidade das peças, presença do objeto removido, permanência da roupa íntima e reposição no conjunto para as duas personagens. A suíte também exercita troca de modelo, referências antigas liberadas, Active Ragdoll, posturas e ações compostas. A execução ocorreu em Linux. Desempenho, entrada nativa e aparência na GPU de um aparelho Android físico continuam sem medição nesta versão.


## Cabelo e verificação desta revisão

O original hair11.002 tem 6.995 vértices, 9.845 triângulos, um material (Material.002) e UVMap por canto. Era filho de rig, com influências de braços e ombros e 323 vértices sem peso. A adaptação preserva os triângulos e as coordenadas UV, ajusta a escala por eixo e prende o módulo ao mesmo osso facial da cabeça. O material opaco usa uma textura de cor de 256 × 256 com mechas e reflexos pintados, embutida em assets/hair11.glb. O pescoço conduz a cabeça pela hierarquia do esqueleto.

As quatro vistas atuais estão em validation_refinement/hair11. O rosto anterior está em validation_refinement/capturas/buburosto_rosto.jpg. Os vídeos em validation_refinement/interacao mostram o short e a resposta corporal pela entrada do viewport. O exportador tools/export_buburosto.gd grava a cena já importada com as texturas no GLB. No ZIP, esse modelo completo está em authoring/BUBUROSTO_1_3_4_1.glb. A pasta authoring é ignorada pelo importador do jogo.

Em Linux, o teste de contato mediu 19,57 mm de deslocamento local sob pressão e 10,77 mm após o gesto rápido, descontando o movimento do esqueleto. O teste do cabelo girou cabeça e pescoço e comparou a posição esperada com a posição de vértices após o skinning. O erro máximo amostrado foi inferior a 0,001 mm. A validação física em Android continua pendente.

Com os pés apoiados, o short pode continuar preso a um tornozelo. O vídeo mostra essa condição e a retomada da pega.
