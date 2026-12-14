# ROSE 1.3.3.2.3 · Contratos de ações e figurinos

## Solicitação de movimentos

A cena principal oferece duas operações para um chamador que tenha a instância do jogo. O exemplo executa um único ciclo e consulta o próximo estado disponível.

```gdscript
var answer: Dictionary = game.request_action("squat", true, {
    "intensity": 0.8, "amplitude": 0.75, "speed": 1.2, "repeat": false
})
if not answer.accepted:
    print(answer.reason)
var state: Dictionary = game.action_state()
var squat: Dictionary = state.actions.squat
```

| Campo consultado | Significado |
|---|---|
| `actions` | Mapa por identificador estável. Cada entrada contém nome, categoria, máscara, prioridade, requisito, estratégia e limite. |
| `enabled / available / suspended / reason` | Pedido ativo, viabilidade atual, suspensão por perda de condições e motivo legível em português. |
| `phase / weight / paused / repeat` | Fase em radianos, peso de transição, pausa e repetição independentes por ação. |
| `intensity / amplitude / speed` | Intensidade e amplitude entre 0 e 1. Ritmo entre 0,1 e 3. Os intervalos também estão em `state.parameters`. |
| `base / supports / transition` | Índice da base, observações físicas e transição de referência com progresso entre 0 e 1. |

`request_action` devolve `accepted` e `reason`. Uma chave desconhecida, valor inválido ou pedido inviável preserva o estado anterior. Para desligar, envie o mesmo identificador com `false`. O próximo controlador comportamental poderá observar o estado, emitir essa mesma solicitação e aguardar a recuperação quando faltar apoio. A escolha de intenções e a autonomia ficam a cargo desse controlador futuro.

A biblioteca descreve as cinco ações. O compositor acumula contribuições por máscara em ordem de prioridade. A flexão usa o curso restante da pelve após o agachamento. Os relógios independentes e a subida ou descida gradual do peso mantêm as demais camadas em funcionamento. Na pose personalizada, a contribuição entra numa cópia. O IK resolve as pernas apoiadas e interpola o retorno à orientação editada.

A cada 50 ms, a cena consulta os contatos do Active Ragdoll, o polígono de apoio, o centro de massa, a direção do tronco, a força do estado muscular e a geometria das pernas. Para a elevação sentada, o banco delimita o apoio e uma consulta acima da cabeça limita o curso. O núcleo existente continua responsável por juntas, colisões, forças e recuperação. Essa avaliação local não planeja trajetórias pelo cenário.

## Contrato do vestuário

Consulte `game.cloth.wardrobe_state()` para obter `active`, `default`, `outfits`, `quality`, `material` e `accessory`. Cada figurino fornece nome e peças com malhas, material de autoria, faixa de apoio, curso, mola, retenção do comprimento de repouso, colisores e tamanho das células por qualidade. `set_outfit(id)` devolve sucesso ou falha. Um identificador inválido preserva a roupa atual. `set_quality(0..2)` reconstrói a grade vestida e transfere movimento e ajustes locais. `set_accessory_enabled(bool)` controla a simulação independente.

Para cadastrar outro personagem, configure `character_id`, esqueleto, geometria de sola, limites e zonas de ajuste no Character Profile. Registre recursos de `outfit_profile.gd` na lista `outfits` e coloque o conjunto padrão primeiro. Cada `garment_profile.gd` declara os nomes das malhas compatíveis, material, campos de apoio em coordenadas de bind, raios de movimento e colisores por papel anatômico. Uma malha substituta precisa ser preparada para o esqueleto e os índices de skin do personagem. Valide o mapeamento no Godot antes de habilitar o perfil para outro modelo. BUBUROSTO ainda não tem perfil validado nesta versão.

A camada vestida constrói partículas e ligações por peça e interpola o deslocamento às superfícies com base nos três representantes mais próximos. Aceleração do corpo, gravidade, limites elásticos, restituição local e colisões alteram a simulação. As costuras compartilham tratamento de deslocamento. O toque entra no solver e move a região de ajuste antes da escrita da posição e das normais na malha. Com renderização gráfica, cinco malhas usam o envio parcial. O caminho headless reconstrói superfícies para permitir a leitura dos mesmos canais em testes.

O pano independente mantém 88 partículas, ancoragem, superfície, toque e materiais próprios. Compartilha o integrador XPBD com as peças vestidas. A roupa usa acoplamento à skin e curso local limitado para preservar cobertura. A grade reduzida limita o detalhe das dobras que uma peça justa consegue representar.

[Resultados e medições](AUDITORIA_ADAPTATIVA_1_3_3_2_3.md)
