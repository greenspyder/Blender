# ROSE 1.3.4.1 · Personagens e vestuário

## Usar no Android ou PC

Extraia o ZIP em uma pasta nova e importe o arquivo `project.godot` da raiz no Godot 4.7.2. Em **Vestuário**, cada botão de peça funciona de modo independente. **Só roupa íntima** veste calcinha e sutiã e retira as peças externas, inclusive quando existem preferências de uma versão anterior. **Restaurar figurino** recompõe o conjunto da personagem atual.

Para tirar uma peça com o dedo, ative **Ajustar tecido por toque**, toque na peça visível e arraste. Um movimento curto ajusta o tecido. Quando o deslocamento alcança 32% do comprimento de referência da perna, aparece **Solte para retirar**. Soltar deposita uma cópia da peça na cena e salva a escolha. Recuar antes de soltar mantém a peça vestida. O cancelamento do toque abandona o gesto. Ao vestir de novo, a cópia solta é recolhida. O chão recebe um corpo rígido com a malha no formato da soltura. A posição desse item no chão dura a sessão, enquanto o estado vestido é salvo por personagem.

## Modelos e encaixe

A túnica de passeio foi retirada do catálogo da Rosé. O recurso de autoria continua arquivado. A seleção de um conjunto antigo indisponível recai no original. As duas personagens compartilham o controlador de tecido e o seletor de peças.

Na BUBUROSTO, o processamento de importação em `assets/refine_buburosto.gd` usa a própria malha corporal em repouso. Os seis componentes de cabelo ficam fora da cena de jogo. A abertura posterior do rosto recebe um fechamento ligado ao osso da cabeça. A armature, os morphs faciais e o arquivo Blender do estúdio permanecem disponíveis.

| Peça | Adaptação da BUBUROSTO |
|---|---|
| Blusa | Recorte do tronco com cavas, decote e folga externa. Conserva a estampa da peça original. |
| Sutiã | Recorte curto com borda e distância do corpo próprias. Usa a área lisa do tecido e tem controle independente. |
| Calça | Novo recorte bilateral sobre a pelve e as pernas, folga por altura, pesos interpolados e amostra repetível do xadrez de autoria. |
| Calcinha | Projeção da peça de renda sobre o corpo e transferência local de pesos entre ossos correspondentes. Mantém materiais, UVs e topologia da peça. |

A blusa, o sutiã e a calça interpolam os pesos nos limites do recorte e usam o mesmo bind do corpo. A resposta ao contato continua a cargo do solver XPBD. O ajuste destina-se às posturas e aos gestos ensaiados. A simulação tem limites de interpenetração, sobretudo em poses extremas e entre camadas sobrepostas.

## Olhos e fidelidade facial

A investigação dos arquivos Blender da base encontrou as referências de imagem na BUBUROSTO. Não foi localizada uma cópia recuperável de `kobeni_eyes.png` nem de `Avatar_Girl_Sword_Furina_Tex_Face_Diffuse.png`. A versão inclui uma íris provisória castanha aplicada à malha original dos olhos quando o material chega sem textura. O rosto continua usando a camada facial alternativa da derivada 1.3.4. A comparação com o rosto de autoria depende dos dois PNGs. Com eles, execute novamente a receita Blender com `--textures` e reimporte o GLB. O importador preserva uma textura ocular já presente.

## Evidências

As capturas em `validation_refinement/capturas/` foram obtidas da cena real com Godot 4.7.2, X11 e Mesa llvmpipe. As imagens 0, 1 e 2 registram cada personagem em pé, sentada e agachada. As demais registram as camadas, o menu vertical e o rosto da BUBUROSTO. O retrato do seletor foi recortado da captura do jogo.

Os 44 cenários de regressão e as verificações de sintaxe estão em `validation_refinement/regressao/`. O teste `garment_removal_test.gd` envia toque, arraste, cancelamento e soltura ao viewport na orientação vertical. Confere visibilidade das peças, presença do objeto removido, permanência da roupa íntima e reposição no conjunto para as duas personagens. A suíte também exercita troca de modelo, referências antigas liberadas, Active Ragdoll, posturas e ações compostas. A execução ocorreu em Linux. Desempenho, entrada nativa e aparência na GPU de um aparelho Android físico continuam sem medição nesta versão.
