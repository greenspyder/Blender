# Kimi — blow/opening, revisão por folha real

A branch começou sobre `8d5b61c8`. Na finalização, `git ls-remote` confirmou `origin/rose/menu-v2` em `2124480f`; o diff foi preservado por stash somente dos rastreados e rebaseado sobre essa ponta, sem reaplicar a regressão DeepSeek revertida.

## Finalização sobre 2124480f

- [Folha final referência/base/candidata: funda, zoom intermediário, rasa, retirada e opening aberta](folha_final_2124480.png), Godot 4.7.2, GL Compatibility, Xvfb, mesma câmera e iluminação entre base e candidata, sem UI nem affordances.
- Blow final: bochecha e torus da base; cavidade não encobre o selo. Medidas idênticas à base: funda `120/71,5 mm`, rasa `46/74,7 mm`, lateral `0,0`, `piece_out=0`. Opening: sulco da base `77,3` → candidata `25,8 mm`, perfil `1,002`, mãos `45,6 mm`.
- Rejeitadas nesta integração: bochecha `0,040` (fio nariz–boca grosso e bochecha `84,3 mm`), bochecha `0,024` (resíduo na retirada) e torus `0,070` com centro aumentado (fio vertical e gota inferior). A versão final removeu esses artefatos.
- Opening mantém a forma Kimi, dedos naturais, calcinha oculta e pele sem a mancha. O utilitário de cor por vértice necessário foi preservado após a reversão DeepSeek; as formas/parâmetros DeepSeek não foram reaplicados.
- MCP nesta sessão: `godot-ai__get_godot_version` retornou `4.7.2.stable` e `godot-ai__get_project_info` confirmou o projeto. `blender__get_addon_status` e `blender__look` foram chamados, mas o editor/socket `localhost:9876` está indisponível e não há executável Blender no ambiente; as imagens foram lidas diretamente pela ferramenta de arquivos.
- PASS/`FAILURES 0`: `blow_opening_contact_test`, `contact_physics_test`, `blow_grossa_xray_test`, `internal_anatomy_test`, `male_body_toggle_test`, `pose_registry_contract_test`. O teste legado recuperado do histórico foi atualizado para a API atual; a espera do opening é 30 quadros no headless.
- Nenhuma execução no Galaxy S25/Android. Não há pacote nem release.

## Evidência visual histórica

- [Blow: referência, base, DeepSeek e escolhida, funda/intermediária/rasa/retirada](folha_blow_referencia_base_deepseek_escolhida.png)
- [Opening: referência, base, DeepSeek e escolhida no pico aberto](folha_opening_referencia_base_deepseek_escolhida.png)
- [Todas as variantes de blow na funda](variantes_blow_funda.png)
- [Todas as variantes de opening abertas](variantes_opening_aberta.png)
- [Medidas extraídas das sondas](medidas.txt)

Todas as capturas são Godot 4.7.2, GL Compatibility, mesma cena, câmera, zoom e fase por pose. A sonda espera o contato estabilizar no opening. As imagens foram relidas no MCP Blender.

## Variantes e decisões

### Blow

- **A — tubo moderado:** medidas estáveis, imagem quase idêntica à base. Rejeitada.
- **B — pads superior/inferior:** bico de pato explícito. Rejeitada; só a bochecha moderada foi aproveitada na iteração seguinte.
- **C — anel deslocado para frente:** segunda boca sobre a haste. Rejeitada apesar de 119,8/0,0 mm.
- **D — translação forte dos lábios originais:** lábio inferior solto na retirada. Rejeitada.
- **E — cavidade vertical grande:** oval escuro separado da peça na rasa. Rejeitada.
- **F — abertura dependente da profundidade:** corrigiu a rasa, mas a cavidade ainda encobria o lábio. Não aceita sozinha.
- **G — mais massa no tubo:** continuou encoberta pela primitiva escura. Não aceita sozinha.
- **H — cavidade escura não oculta o selo:** revelou massa labial superior e inferior na haste na funda e no meio do ciclo. Aceita como caminho.
- **I — H + bochecha legível:** escolhida. Não apareceu espinho de queixo nem cruzamento de bochecha/nariz nas quatro fases.

### Opening

- **A:** sulco 16,6 → 25,8 mm, mas ainda elíptico. Ganho parcial.
- **B/C:** lábio externo mais presente e dedos progressivamente menos curvados/aduzidos; ainda havia calcinha e mancha.
- **D:** topo do sulco afunilado e adução completa dos dedos. Escolhida como forma.
- **E:** removeu `panties_001` só no opening; eliminou as grandes áreas brancas, não toda a mancha.
- **F:** restauração de normais do morph, insuficiente. Rejeitada.
- **G:** remoção do AO, insuficiente. Rejeitada.
- **H:** pele sem sombreamento no opening removeu a mancha. Ganho visual claro, sem alterar o sulco.
- **I:** H preservando as cores de vértice originais; mancha continua ausente. Escolhida.

## Antes/depois

| Medida | Base/DeepSeek | Escolhida |
|---|---:|---:|
| Blow funda, profundidade/lateral | 120,0 / 0,0 mm | 119,8 / 0,0 mm |
| Blow funda, bochecha | 71,5 mm | 77,0 mm |
| Blow intermediária, profundidade/bochecha | 116,0 / 72,0 mm | 115,8 / 74,7 mm |
| Blow rasa, profundidade/bochecha | 46,0 / 74,7 mm | 46,1 / 84,3 mm |
| Blow retirada, profundidade/bochecha | 46,0 / 75,0 mm | 45,9 / 84,4 mm |
| Opening sulco aberto | 16,6 mm | 25,8 mm |
| Opening perfil `w_mid/w_hi` | 1,002 | 1,002 |

Referência histórica também registrada: 150,9 mm na base antiga; 118,5 mm de funda e 46,4 mm lateral na rodada antiga revertida. A escolhida não recupera o desalinhamento antigo: lateral 0,0 mm nas fases medidas e `piece_out=0`.

## MCP e testes

- MCP Blender: status e cena inspecionados; `hibana_blow.blend` aberto no frame 660/câmera original; folhas finais e variantes lidas com `look`.
- MCP godot-ai: versão 4.7.2 e estrutura do projeto confirmadas; `run_project` chamado na cena principal e na default, mas o adaptador terminou sem processo ativo para leitura posterior. A validação executável continuou com o mesmo binário Godot por CLI.
- PASS, `FAILURES 0`: `contact_physics_test`, `blow_grossa_xray_test`, `internal_anatomy_test`, `male_body_toggle_test`, `pose_registry_contract_test`.
- Runner completo `tests/run_scenetree_no_stage.sh`: em execução no momento deste registro; resultado será acrescentado antes do commit.
- Nenhuma execução no Galaxy S25/Android. Não há pacote nem release nesta rodada.

## Limites

A referência ainda tem mais detalhe anatômico e deformação que o modelo do jogo. No blow, o ganho é de massa labial e bochecha, não uma reescrita da face. No opening, remover o sombreamento da pele evita a mancha do morph ao custo de uma pele mais plana nessa pose; o sulco e as cores originais ficam preservados.
