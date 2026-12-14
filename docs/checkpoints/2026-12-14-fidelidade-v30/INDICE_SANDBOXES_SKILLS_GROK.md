# Índice — sandboxes Claude + skills para o Grok (2026-12-14)

Decisão do Lucas (2026-12-14 19:46 BRT): commitar todos os sandboxes/desenvolvimentos
do Claude que estamos usando, para o Grok usar amanhã ao terminar o 0.1, junto da
documentação de passagem. **Sem push** (push do checkpoint aguarda palavra nova do
Lucas, separada). Sem integração no corpo, sem fechar 0.1/0.2. H16 do peito está
perfeito — não iterar. Bico tL rejeitado — não reaplicar.

Documentação de passagem (ler primeiro):
- `~/workspace/scratch/documentacao-passagem-grok-01-v13-2026-12-14/PASSAGEM_GROK_01.md`
  sha256 `352ce222ce80a2c4dd65070bb0fa8dc5e8e7611582c973eebeae5e070224677a`
- `~/workspace/scratch/documentacao-passagem-grok-01-v13-2026-12-14/INDICE_PATHS_HASHES.md`
  sha256 `5ec8eb362da3f0237627bbe7ea6a3b6188b157f27af7979d72db3189c3caf3b9`
- `sandboxes-claude/pipeline-iteracao/RELATORIO_VERIFICACAO.md`
  sha256 `a5bd2c0345902c472313355b16b3781805aea81fa08a2a317053556a2305d70b`

Destino neste worktree (branch `rose/fidelidade-v30-checkpoints`):
`docs/checkpoints/2026-12-14-fidelidade-v30/{sandboxes-claude,skills-grok,infra-ferramentas}/`
Origem intacta: `~/workspace/claude-sandbox/` (2,1 GB com regeneráveis) e
`~/workspace/custom-skills/`. Uploads originais em `~/workspace/user/files/`
preservados intocados (4,2 GB; só referenciados, não movidos/apagados/commitados —
zips originais grandes não entram; o conteúdo extraído curado é o que está aqui).

## O que foi commitado e o que ficou de fora

Curadoria: código (`.gd/.py/.c/.sh/.ps1`), cenas (`.tscn/.tres/project.godot`),
shaders, README/FIXES/VERIFICATION/RELATORIO, criteria, testes e resultados
resumidos (`.md/.json/.txt/.log`, csv ≤100 KB). Excluídos como regeneráveis/bulk:
`.godot/`, `__pycache__/`, `venv-local/` (151 MB no pipeline), `*.uid`, `*.import`,
`*.png` (renders regeneráveis), `*.bin/*.obj/*.npz/*.glb/*.gltf/*.so/*.gz/*.translation`,
csv-trace >100 KB e qualquer arquivo >2 MB. Nada disso é fonte: regenera rodando
o sandbox. Contagem "encontrados" exclui os diretórios pulados (`.godot`, venv).

| sandbox | encontrados | commitados | MB | excluídos |
|---|---:|---:|---:|---:|
| aux_joints | 37 | 34 | 0.16 | 3 |
| bake-normais | 171 | 44 | 0.34 | 127 |
| cabelo | 289 | 156 | 0.59 | 133 |
| cabelo-paridade | 498 | 252 | 0.97 | 246 |
| cabelo-v5 | 336 | 180 | 0.70 | 156 |
| contato-macio | 433 | 70 | 0.58 | 363 |
| contato-macio-r2 | 548 | 72 | 0.57 | 476 |
| controle | 119 | 23 | 0.08 | 96 |
| deformacao | 494 | 28 | 0.30 | 466 |
| jiggle | 38 | 24 | 0.15 | 14 |
| mao-massa | 33 | 24 | 0.20 | 9 |
| mao-massa-r2 | 37 | 26 | 0.16 | 11 |
| pesos | 18 | 18 | 0.82 | 0 |
| pesos-r2 | 40 | 30 | 0.61 | 10 |
| pipeline-iteracao | 637 | 300 | 0.64 | 337 |
| push_brace | 24 | 19 | 0.11 | 5 |
| push_brace_final | 166 | 137 | 2.42 | 29 |
| push_brace_r10 | 110 | 89 | 0.67 | 21 |
| push_brace_r11 | 119 | 97 | 1.11 | 22 |
| push_brace_r12 | 129 | 106 | 1.58 | 23 |
| push_brace_r13 | 140 | 115 | 2.00 | 25 |
| push_brace_r14 | 151 | 124 | 2.37 | 27 |
| push_brace_r2 | 35 | 27 | 0.13 | 8 |
| push_brace_r3 | 42 | 33 | 0.14 | 9 |
| push_brace_r4 | 49 | 39 | 0.16 | 10 |
| push_brace_r5 | 58 | 47 | 0.20 | 11 |
| push_brace_r6 | 68 | 55 | 0.23 | 13 |
| push_brace_r7 | 78 | 63 | 0.29 | 15 |
| push_brace_r8 | 88 | 71 | 0.33 | 17 |
| push_brace_r9 | 100 | 81 | 0.40 | 19 |
| rcompare | 391 | 38 | 0.19 | 353 |
| refcompare | 361 | 289 | 2.01 | 72 |
| refcompare-r4 | 513 | 429 | 3.02 | 84 |
| zipper | 24 | 16 | 0.08 | 8 |
| **total** | **6374** | **3156** | **24.29** | **3218** |


Mais: `skills-grok/` 56 arquivos e `infra-ferramentas/` 87 arquivos
(checkpoint de frentes kit v3, gerador identidade/origem, ponte/fila/watchdog de
render, folha/veredito com passe de ID — desenvolvimentos nossos em uso, não do Claude).

Scan de segredos: nenhum `.env`/`credentials*`/`*secret*`/`*.pem`/`*.key`/`id_rsa*`
nos diretórios commitados; grep de padrões de token/chave (GitHub, `sk-`, AWS,
private key, Slack) = **0 ocorrências** em tudo que foi commitado.
Fronteira do sandbox: grep de nome do produto/personagens nos arquivos commitados
dos sandboxes = **0 ocorrências** — só física/ferramentas genéricas, sem código do
produto, capturas, vídeos ou arquivos de modelo. Nenhum arquivo precisou ser
excluído por fronteira ou segredo.

## Estado honesto de cada família (verificado aqui × só entregue)

Verificado = rodado no Godot real nesta máquina e conferido contra critérios.
Padrão provado porta-se **manualmente**, só se medir melhor no corpo real —
nunca copiar código/params direto, nunca afrouxar PASS.

- **push_brace r2–r14 + final — VERIFICADO, fechado.** Padrão vencedor do híbrido:
  grip de mão 150 N + pega de pé 300 N rígida (k120000), auditados por contato,
  240 Hz; CPU FG300ss 0,9828 ms/passo (23,6% do orçamento a 240 Hz).
- **deformacao — VERIFICADO.** Helper antes do PSD/corretivo ganha em tudo
  (joelho 11,96→4,44 mm, ombro/quadril 9,36→1,41); driver swing/twist > RBF;
  máscara de corretivo obrigatória; portão `max_local`. Foi o método do peito H10→H16.
- **refcompare / refcompare-r4 / rcompare — VERIFICADO como motor.** Comparador de
  referência em uso só como motor Python + validação visual do Lucas nos prints
  lado a lado (Godot só renderiza). Folha/veredito com passe de ID em `infra-ferramentas/`.
- **contato-macio-r2 (R2C) — VERIFICADO.** Canal lateral + máscara do bojo +
  ativação por proximidade passa em D=0,04–0,12 (canal 1,17–1,20×D, zero
  interpenetração). `contato-macio` (r1) é a rodada anterior, superada.
- **pesos-r2 — VERIFICADO.** Consistência geodésica derrubou a costura
  virilha-tronco para 0,586 cm. `pesos` (r1) anterior.
- **cabelo-paridade — VERIFICADO (paridade em engine real).** Causa do defeito:
  gatilho inelástico por arredondamento float32; decisão sobre redefinir overshoot
  pendente sobre números reais. `cabelo`/`cabelo-v5` rodadas anteriores.
- **controle — VERIFICADO.** Dois corpos: eixo quem-move-quem e controles
  valor+faixa aprovados com paridade total.
- **mao-massa-r2 — PARCIAL, agarre FALHA.** Contato corrigido (penetração
  0,19 mm, volume 1,1%) mas retidos 0/16, slip 190,9 mm; rodada 3 =
  fechamento/força por dedo, ainda não feita. Não tratar como provado.
- **pipeline-iteracao — VERIFICADO, adoção aprovada pelo Lucas (2026-12-14 12:51).**
  Checkpoint em toda frente (44 mortes, saídas byte-idênticas); plano por ganho:
  ponte corrigida + watchdog → fila como único caminho de render → folha/veredito
  sobre comparador real com passe de ID → orquestrador. Armadilha `--headless`
  confirmada; partida real 15–29 s sob contenção. Ver RELATORIO_VERIFICACAO.md.
- **bake-normais — VERIFICADO com ressalvas.** Normal responde por ~94% da leitura
  redonda; normal de esfera por região corrige a prateleira (R 0,978, platô 2,9%);
  normais editadas sobrevivem ao glTF e ao Godot real (p99 ~0,0036°). Ressalvas:
  LOD derruba a técnica do sulco; bake no Godot real tem bug de espaço de cor
  (linear 0,5 lido como 128, esperado 188); simulação 16/24 pela letra com 6
  critérios mal especificados registrados, não reescritos. Ver RELATORIO_VERIFICACAO.md.
- **jiggle / aux_joints / zipper — ENTREGUES, sem verificação declarada aqui**
  (sem FIXES/RELATORIO de verificação nesta máquina). Usar como referência,
  medir antes de confiar.

## Skills — instalar todas as importantes (Godot + Blender)

Cópia commitada em `skills-grok/custom-skills/` (origem `~/workspace/custom-skills/`,
572 KB, 14 skills) + `skills-grok/godot-skills/` (INSTALLATION.md, LICENSE MIT,
README do pacote upstream).

Blender (8, em `custom-skills/`): `blender-animation-rigging`,
`blender-compositing-nodes`, `blender-geometry-nodes`, `blender-modeling-modifiers`,
`blender-physics-simulation`, `blender-python-scripting`, `blender-scene-rendering`,
`blender-shader-nodes`. Cada uma é uma pasta com `SKILL.md` (+ `references/`).

Godot (5 instaladas de `@vl4dt/godot-skills`, MIT, commit pinado
`1ae280d35f2cc3931d4d8eb63f4bac82d6acf4a0`, fonte em `~/workspace/rose-1.4.10/godot-skills/`):
`godot-physics`, `godot-debugging`, `godot-gdscript-patterns`, `godot-code-review`,
`godot-headless-workflow` — cada `SKILL.md` local começa com "ROSE rules first" e
preserva o upstream integral em `references/upstream-SKILL.md`.
Mais `rose_visual_validation` (skill da casa).

Como instalar/usar:
1. Copiar as pastas desejadas de `skills-grok/custom-skills/` para o diretório de
   skills do agente (`~/workspace/custom-skills/` nesta máquina; no Grok, o
   equivalente dele — pasta por skill contendo `SKILL.md`).
2. Usar = ler o `SKILL.md` da skill antes da tarefa correspondente (rigging/shape
   keys → animation-rigging; bake/export glTF → scene-rendering + python-scripting;
   física/contato → godot-physics; headless/import → godot-headless-workflow).
   Não há dependência de código: são guias em Markdown.
3. Pacote godot-skills completo (22 skills upstream) não foi copiado inteiro —
   só as 5 instaladas/usadas + docs de instalação/licença. Se precisar de outra
   (animation, shaders-vfx, performance, ui…), a fonte local é
   `~/workspace/rose-1.4.10/godot-skills/` e o INSTALLATION.md lista todas.

**Regras da casa prevalecem sobre qualquer guia genérico** (skill nenhuma as revoga):
testes ROSE são SceneTree, não gdUnit4; empacotamento só via
`package_integration.py`; validação visual SEM ROUPA (hide normativo só
`dress_001*`+`panties_001*`, nunca `body_010*` exceto exceção rotulada do Lucas),
V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem
equivalente direto — print isolado não basta; portão `max_local`; bake antes da
exportação (shader Eevee não vai para glTF); um Godot por vez no mesmo projeto;
checkpoint kit v3 em toda frente (nunca editar checkpoint.json/DONE à mão);
nunca afrouxar PASS; nunca copiar parâmetros de outra personagem; Lucas/PC/S25 é
o portão final.

## Commits desta entrega (locais, sem push)

Base: `15d803fb1057e106f345aa0020f554e728082806` (rodada 23).
1. `1e098a570f89f27a02d2b0a7ff613bbe879d5784` Archive Godot and Blender skills for Grok handoff
2. `b7c8f7635ddc5ad8d31877d554f1b158fa5fd090` Archive checkpoint render-queue and sheet tools
3. `50f0a1c81d5623a6b5de0500695c0025d6fba23d` Archive push brace sandbox rounds
4. `02e7edeb88ca8a586fc57adc96424a048bea6860` Archive deformation and skin weights sandboxes
5. `e678551032e19fa14da71a0c12b18988b0596109` Archive reference comparator sandboxes
6. `4cafecfbadd2120276e207fb36fccba7aeb3332f` Archive soft contact hand and control sandboxes
7. `cfa6c99b88d01a77792489ee91b2142419aae321` Archive hair parity sandboxes
8. `48830fa3a0de19afcc5a7735e1f8437590b82f9d` Archive iteration pipeline and bake normals sandboxes
9. `c34fa4da5a57daf12e10a3667d8427f43bce6984` Archive jiggle aux joints and zipper sandboxes
10. Este índice (hash no relatório da frente em scratch).

## Grok amanhã, passo a passo

1. Ler PASSAGEM_GROK_01.md (v13) e este índice. Não iterar no peito H16 nem no bico tL.
2. Instalar as skills (copiar pastas, ler SKILL.md por tarefa) respeitando as regras da casa acima.
3. Terminar o 0.1 pelo critério do Lucas: prints sem roupa lado a lado com o V30
   na mesma pose; quem decide é o print dele no aparelho, não gate numérico.
4. Para cada padrão de sandbox que for aplicar: ler README/FIXES/RELATORIO da
   família, portar manualmente medindo no corpo real, portão `max_local`,
   render sem roupa + V30 lado a lado antes de anunciar.
5. Mão que agarra massa: rodada 3 (fechamento/força por dedo) é o próximo passo
   conhecido — r2 não está provada.
6. Commits pequenos e frequentes, renderizar e olhar antes de empurrar;
   push do checkpoint continua aguardando palavra nova do Lucas.
