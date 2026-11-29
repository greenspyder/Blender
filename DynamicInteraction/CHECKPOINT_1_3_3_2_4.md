# Checkpoint da ROSE 1.3.3.2.4

A versão Player Experience UI/UX está publicada na branch `rose/player-experience-1.3.3.2.4`. A base original é `64a5fff5f05b65c219a83f17ffa68eee3480cb7f` e a entrega do projeto e dos ZIPs está no commit `e2167ed496a5976cb68898613b4eb72fa109fcc0`.

| Etapa concluída | Commit | Entrega |
|---|---|---|
| 1/7 | `f7f3e10` | Inventário dos controles e arquitetura da interface do jogador |
| 2/7 | `fc0096a` | Interação contextual com o corpo e a câmera, com dono do gesto definido no início |
| 3/7 | `0d89d0d` | Tema, navegação responsiva e painéis da cena principal |
| 4/7 | `6fa658d` | Posturas, ações simultâneas com parâmetros individuais e controles de vestuário |
| 5/7 | `4f8122a` | Catálogo de personagens, qualidade simplificada e salvamento automático de preferências |
| 6/7 | `b5d880d` | 39 testes aprovados, 114 scripts verificados, 15 cenas abertas e oito capturas do Godot em execução |
| 7/7 | `e2167ed` | Tutorial em português, relatório, ZIP completo e cópia `Rose_Mobile_Update.zip` |

Os ZIPs são idênticos e contêm os 603 arquivos versionados do projeto Godot. O pacote extraído passou pela importação, pela abertura da cena principal e pelos testes de entrada, interface, ações adaptativas e figurinos no Godot 4.7.2 para Linux. As verificações de integridade e de conteúdo foram refeitas na retomada.

[ZIP completo](ROSE_1_3_3_2_4_Player_Experience_UI_UX.zip) · [Guia do jogador](game/GUIA_JOGADOR_1_3_3_2_4.md) · [Relatório e capturas](game/AUDITORIA_PLAYER_1_3_3_2_4.md) · [Resultados dos testes](game/validation_player/results.json)

## Pendências

A implementação, a documentação e o empacotamento estão concluídos. Resta a validação em um aparelho Android físico. As oito capturas são do Godot em execução no Linux, com leiautes móveis simulados em retrato e paisagem. Em aparelho, resta conferir a área segura em telas com recorte, a convivência com os gestos do sistema, a legibilidade sob iluminação externa e o custo na GPU móvel.
