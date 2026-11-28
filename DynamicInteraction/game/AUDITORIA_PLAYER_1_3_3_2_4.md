# ROSE 1.3.3.2.4 · Experiência do jogador

Base auditada: `64a5fff5f05b65c219a83f17ffa68eee3480cb7f`. A auditoria física anterior continua em [Ações e vestuário](AUDITORIA_ADAPTATIVA_1_3_3_2_3.md).

| Origem | Situação encontrada | Integração da interface |
|---|---|---|
| Gameplay e Active Ragdoll | O jogo herda a seleção por raio, a mola de arraste e a captura de pose. A escolha corpo/câmera precede o toque. | Classificar uma vez no início do ponteiro. Reutilizar o vínculo físico e soltar em cancelamento ou perda de foco. |
| Câmera e HUD | Painel flutuante, seletor de modo e sliders de órbita disputam área com a personagem. | Órbita contextual, pinça, roda e um único atalho de recentralização. |
| Action Library e Composer | O estado público já fornece disponibilidade, motivo, máscara e parâmetros independentes. O menu mostra uma ação por vez. | Gerar cartões por identificador e usar request_action e action_state. |
| Pose Library | O editor de bancada mistura edição de juntas e gerenciamento de arquivos. | Editar a referência corrente na sessão. Manter o editor técnico acessível pela cena de bancada no Godot. |
| Character Profile | O modelo e o esqueleto já são configuráveis. Não há catálogo visual. | Registrar os perfis de personagem e seus retratos em um recurso consumido pela apresentação. |
| Vestuário | O controlador já oferece perfis, troca de conjunto e ajuste por toque. | Usar os comandos existentes e conservar o modo temporário de tecido. |
| Preferências | ConfigFile guarda a câmera, a modalidade antiga e opções de roupa. | Ler as chaves compatíveis, validar os valores e salvar qualidade e câmera automaticamente. |

Cada checkpoint é publicado na branch `rose/player-experience-1.3.3.2.4`. A validação inclui os comportamentos físicos existentes, entrada pelo viewport, alinhamento das categorias e capturas da cena principal em execução.
