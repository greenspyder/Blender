# ROSE · validação

O gargalo das edições 1.4.9.1, 1.4.9.2 e 1.4.9.3: o teste automático passou e o usuário reprovou no Android. A 1.4.9.2 foi reprovada por postura. A 1.4.9.3 também foi registrada como insatisfatória no aparelho antes da 1.4.10. A 1.4.10 melhorou números de tecido no Linux e não tem aprovação no Galaxy S25.

Teste verde não é experiência aprovada.

## Princípios

- Grave um baseline antes de mudar o sistema. A 1.4.10 só se lê porque a 1.4.9.3 foi medida de novo, com a mesma sonda.
- Reproduza o defeito conhecido antes de corrigir. Na 1.4.9.3 a sonda de integridade antiga passava enquanto 32/32 quadros do gesto rápido ainda atravessavam a calça. O teste que não vê o defeito não serve.
- Mostre que o teste falha no código ruim e passa no corrigido. A sonda detalhada falhava sustentação e soltura na base e registrou 0/7 e 0/11 na candidata. Isso não apaga o pico de 52,62 mm que a outra coluna ainda mede.
- Meça o que aparece: malha desenhada, apoio do corpo, quadro da câmera, tempo de tick. Estado interno, base do compositor ou flag de pose não bastam.
- Compare o mesmo gesto, a mesma cena, o mesmo relógio, antes e depois. Não misture captura de editor com número de aparelho.
- Cubra geometria, física, estabilidade, aparência e custo. Um tick médio menor com P99 maior fica registrado dos dois lados, como na tabela do [CHECKPOINT.md](CHECKPOINT.md).
- Use cena de diagnóstico quando a câmera de jogo esconde o defeito. Foi o caso do primeiro enquadramento da roupa na 1.4.10.
- Captura do Godot quando a imagem for o critério. Anote commit, cena, perfil gráfico e o que estava vestido.
- Não apresente estimativa como medição. Se o S25 não rodou, o custo no S25 está pendente.
- Não declare aprovação no Android sem o aparelho e sem o usuário.

## O que não repetir

- Aceitar frequência agregada de penetração se o gesto visível continua errado o tempo todo.
- Dar o teste por encerrado porque a injeção de uma partícula inválida foi detectada. Isso prova o teste de integridade, não o arraste.
- Afrouxar asserção para ficar verde. A câmera traseira de `adult_position_test` continua vermelha de propósito.
- Trocar a câmera para esconder flutuação ou roupa atravessada.
- Publicar por cima de uma release já apontada. Hashes no checkpoint.

## Pacote

O método de distribuição está em [AGENTS.md](AGENTS.md). Conferir extração, importação e arranque faz parte da validação do ZIP, e também não substitui o aparelho. Para a sequência pendente de validação da branch `rose/piece-initial-entry-1.4.10`, ver [NEXT_STEPS.md](NEXT_STEPS.md).
