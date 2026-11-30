# Distribuição · ROSE 1.3.5.1

**ROSE_1_3_5_1_Character_Physics_Stability_Refinement.zip** contém o projeto Godot, a derivada Blender de jogo, o GLB autônomo atualizado, os documentos, capturas, quatro filmes H.264 e registros dos ensaios. O ponto de entrada é `project.godot` na raiz do ZIP.

| Identificador | Valor |
|---|---|
| Commit do conteúdo no GitHub | `ef992e707d41e4a16ab3cb7cbf17e7b4755a250c` |
| Base 1.3.5 | `cee9b5214c9d557b0d18926fe98149b174e5744e` |
| Entradas no ZIP | 882 arquivos |
| Tamanho | 48.480.148 bytes |
| SHA-256 do ZIP | `20c701966e5095cad89546fec6717bffede0979edb4e61cf11c7873bbd3a348c` |

A verificação leu cada entrada, validou o CRC e comparou seus bytes com o projeto de distribuição. Todas as entradas da versão anterior foram conservadas, exceto o GLB autônomo substituído pela derivada atualizada. A extração final foi importada em uma pasta nova no Godot 4.7.2. Tanto a cena importada quanto o GLB autônomo apresentaram os três mapas esperados de rosto, cabelo e íris, o vínculo da cabeça, 9.845 triângulos no cabelo e 25 morphs corporais. A prova de isolamento de segmento passou na extração final.

Rosé e BUBUROSTO completaram 20 ciclos de suspensão e soltura por personagem e uma sessão de 15 minutos de relógio por personagem no Linux. Toques e multitouch foram emulados na cena principal. A homologação em Android físico continua pendente.

[Relatório com métricas e vídeos](game/validation_1_3_5_1/RESULTADOS.md) · [Checkpoint](CHECKPOINT_1_3_5_1.md)
