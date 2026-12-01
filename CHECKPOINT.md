# ROSE 1.3.5.1.3 · Physics & Postural Integration

## Referências e integração

| Origem | Commit confirmado |
|---|---|
| Codex · conteúdo da 1.3.5.1.1 | `95ceff2ea54780a3a372f2374cf5386c26ffe62f` |
| Codex · documentação e ponta remota | `4cd6a372104c98dc3e820e761b325e1f159f906b` |
| DeepSeek · implementação 1.3.5.1.2.3 | `138f298f5cd86a9183eb0484542f3a07860f14a5` |
| DeepSeek · checkpoint e ponta remota | `2f071122967fc0b53695d81b571cdb537a9bf0a2` |
| Merge com os dois pais | `bd521fbb9460f0c6f40a07d4092223320e9df999` |

O ancestral comum `87cad7877e9697491f61c9712237569c3312031a` já continha a restauração do figurino. O merge foi limpo, sem conflitos textuais. O diff da integração confirma que `cloth/`, `assets/` e o perfil da BUBUROSTO são idênticos aos da referência Codex. `lab.gd`, `gameplay.gd`, `pose_reference.gd` e `validate_gameplay.py` mantêm a implementação DeepSeek e a parametrização das regressões de vestuário.

A cena principal ativa a memória postural em `gameplay.gd`. A referência é aplicada no Active Ragdoll existente. O tecido recebe os volumes do esqueleto após `core.present()`. O teste de integração exerce pega e liberação com toque emulado, mudança para a postura sentada, atualização do colisor do tronco, continuidade da roupa solta, restauração pelo catálogo, troca de personagem e reinicialização da cena. As duas personagens passaram com 16 segmentos físicos e um controlador de vestuário por personagem.

## Validação

| Ensaio | Resultado |
|---|---|
| Regressão completa no Godot 4.7.2 Linux | 61/61 execuções e 157/157 verificações de scripts |
| Ensaio combinado na cena principal | Rosé e BUBUROSTO passaram. Memória formada após soltar, colisor acompanhou a transição, tecido continuou ativo, catálogo restaurou a blusa e a troca e o reinício liberaram as instâncias anteriores |
| Toque emulado no catálogo | 20/20 restaurações em cada personagem |
| Ciclo de vida | Dez trocas de personagem com descarte do corpo e da cena anteriores |
| Sessão prolongada | 90 segundos de física por personagem, 12/12 pegas por perfil, sem falhas registradas |

Execute a suíte com `python3 DynamicInteraction/game/tools/validate_gameplay.py --output /tmp/rose-regressao`. O ensaio combinado rodou separadamente porque foi adicionado após o início da suíte. Para repeti-lo, use `godot --headless --path DynamicInteraction/game --fixed-fps 60 --script res://tests/physics_postural_integration_test.gd` após a importação e com um diretório de dados novo, por exemplo `XDG_DATA_HOME=$(mktemp -d)`.

## Pacote e verificação

| Item | Valor |
|---|---|
| Arquivo | `ROSE_1_3_5_1_3_Physics_Postural_Integration.zip` |
| Conteúdo | 223 arquivos, `project.godot` na raiz |
| Tamanho | 40.439.633 bytes |
| SHA-256 | `1a4529471eafcc5e517b3159d86447f044fb9e1ecf9a7d2db6e916e47ea7053d` |

CRC, nomes únicos e bytes de todas as entradas extraídas foram conferidos. A importação em pasta limpa e a abertura da cena com Rosé e BUBUROSTO passaram no Godot 4.7.2 em Linux, em modo headless e com OpenGL Compatibility. A geração a partir do commit publicado no GitHub produziu um ZIP idêntico. O pacote inclui os recursos usados pelo jogo. O repositório preserva os arquivos de autoria, os testes, as ferramentas e os relatórios.

## Reprodução no Codespaces

A sessão desta entrega encontrou a página de autenticação do GitHub. O arquivo foi entregue pelo link privado da conversa. Em um Codespace autenticado para este repositório, confirme que a porta 8765 está livre e mantenha a visibilidade **Private** na aba **Ports**. Os comandos abaixo geram o arquivo numa pasta temporária e mantêm o checkout atual do Codespace.

```bash
rose_temp=$(mktemp -d)
rose_ref=bd521fbb9460f0c6f40a07d4092223320e9df999
git fetch origin "$rose_ref"
git worktree add --detach "$rose_temp/source" "$rose_ref"
python3 "$rose_temp/source/DynamicInteraction/package_integration.py" \
  "$rose_temp/download/ROSE_1_3_5_1_3_Physics_Postural_Integration.zip"
python3 -m http.server 8765 --bind 127.0.0.1 --directory "$rose_temp/download"
```

Abra a URL autenticada da porta 8765 e selecione o ZIP na listagem.

[Encaminhamento de portas no GitHub Codespaces](https://docs.github.com/pt/codespaces/developing-in-a-codespace/forwarding-ports-in-your-codespace)

## Limitações preservadas

- O arraste rápido da calça da BUBUROSTO ainda registrou 62,1 mm de penetração máxima e 8,96 ms por tick de física têxtil neste host Linux. O resultado geométrico coincidiu com a 1.3.5.1.1. A aceitação do ensaio de regressão mede preservação da referência de colisão. A penetração residual continua registrada.
- A acomodação regional dos braços em pé passa a atuar após a manipulação e a liberação, conforme o checkpoint da 1.3.5.1.2.3.
- Android físico sem execução nesta entrega. Validação no aparelho permanece pendente.
