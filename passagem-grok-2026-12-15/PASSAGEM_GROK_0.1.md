# Passagem para o Grok — terminar o 0.1 (ROSE/Hibana, 0.0.10)

Estado em 2026-12-14 à noite (BRT), a partir de onde o Muse parou. Leia inteiro antes de mexer. Nada aqui é "fechado" até o Lucas julgar o print no aparelho dele (S25/PC é o portão final).

## O objetivo e o critério de fechamento do 0.1

- Produto: Godot 4.7.2, branch `rose/menu-v2`, Menu V2 só Hibana. 8 poses: `base, ride, blow, amazon, ass, boner, cum, titjob`.
- Versão atual **0.0.10**; vira **0.1** quando o corpo redondo estiver fiel. Roadmap 0.1→1.0 em `~/workspace/rose-1.4.10/phase-2-2/ROADMAP_HIBANA.md`.
- **Critério de fechamento (Lucas, 2026-12-13):** prints **sem roupa**, lado a lado com o **V30 na mesma pose do vídeo**, bem fiéis. Quem decide é o print julgado pelo Lucas, não o calendário nem portão interno. Portão numérico passando ≠ corpo fechado (erro já cometido e corrigido).
- **Não passar para o 0.2** (motor/toque) até o Lucas fechar o 0.1. Se uma parte ficar perfeita, o foco gira para a próxima parte, tudo em paralelo.

## Regras duras (não negociáveis)

1. **Verificação visual sempre:** renderizar no Godot → olhar a imagem → comparar com a referência (V30/Blender). Número sozinho não basta.
2. **Validar sempre sem roupa de verdade:** ocultar `body_010*` (casaco) + `dress_001*` + `panties_001*`. Render "sem roupa" com casaco aparecendo **não conta** como entrega. Declarar o que continua visível (sapatos/cabelo).
3. **Render que não mostra a parte julgada não conta como entrega** (Lucas, 2026-12-14): parte para a câmera em ângulo legível, enquadramento afastado/aberto (nunca close que corta a parte), lado a lado com a referência na mesma pose — ou declarar explicitamente que não há equivalente direto no vídeo. Isso também é o mapa do próprio agente: sem render legível, ele itera no escuro.
4. **Nunca pausar pedindo aprovação:** dúvida de implementação resolve pelo recomendado para máxima semelhança com os vídeos. Exceção única: confirmação de segurança do runtime para conteúdo recém-clonado/buscado — só o Lucas pode dá-la.
5. **Commits pequenos e frequentes autorizados** do estado parcial **verificado no render** (mitiga o reinício recorrente da VM, que mata agentes mas não o disco). Continua proibido: commit feio, anunciar sem renderizar e olhar.
6. **Checkpoint em toda frente** (adotado 2026-12-14): estado retomável em disco por etapa, saídas com hash. Reinício custa no máximo uma etapa.
7. **Bake antes da exportação:** shader procedural Eevee não vai para glTF. Baker/converter tudo em textura antes de exportar o GLB, para todo personagem, e verificar no Godot rosto e pele.
8. **Loop sem parar:** trabalho → render e olhar → comparar com V30 → documentar discrepâncias → otimizar → repetir. Declarar sempre o status de integração: integrado / scratch-only / diagnóstico-only.
9. Testes ROSE são SceneTree (não gdUnit4); empacotamento só via `package_integration.py`; um Godot por vez no mesmo projeto. Regras da casa (`~/workspace/rose-1.4.10/AGENTS.md`) prevalecem sobre guias genéricos de skills.
10. Limpeza de duplicatas regeneráveis sem pedir; proteger originais do Lucas (`user/files`), worktree principal, relatórios e renders únicos.

## Onde está cada frente (2026-12-14 à noite)

Tudo abaixo é **scratch, não integrado, sem commit/push** salvo indicação contrária — exceto o que o Lucas aprovou como direção (registrado, aguardando integração gradual verificada).

- **Peito — ESTACIONADO, julgado perfeito pelo Lucas (13:08 BRT).** H16: base em repouso lê arco redondo bonito; titjob espremida lê grande/junta. **Não iterar mais nele** (H17 só em baixa prioridade na fila, não é frente ativa). Lição do Lucas: no vídeo os peitos não se deformam onde se tocam — cada um aponta levemente para uma direção porque um encontra o outro no meio; caem um pouco pela gravidade com colisão leve. A nossa forma estática grande/espremida = forma do estado apertado por duas mãos (aperto > gravidade+colisão); o repouso divergente é camada de física do 0.2, não defeito do 0.1. Alvo final: peito **grande** redondo do vídeo — "menor" no H14/H15 era só comprimento/projeção para ler redondo de perfil, nunca redução de volume.
- **Bico (aréola/bico) — variante nova REJEITADA pelo Lucas (13:29 BRT):** "se for pra deixar assim prefiro deixar igual antes". Voltar ao bico anterior. O vestido ficou como está (aprovado). Não reapresentar a variante tL como avanço.
- **Perna da titjob — v6 "Bem melhor" (Lucas, 17:20 BRT).** Folhas em `~/workspace/scratch/perna-titjob-aplicacao-v6-2026-12-14/sheets/` e no pacote de decisão v27 (`folha_decisao_50_perna_aplicacao_v6_Q34_Q35.png`). Seguir refinando a partir da v6; perna bugada era prioridade nº1 do Lucas.
- **Nádegas — frente nova v3, causa da escuridão PROVADA** (`~/workspace/scratch/nadegas-domo-entradas-v3-2026-12-14/RELATORIO.md`):
  - Julgamento do Lucas: na pose base a nádega está muito boa; nas outras poses, estranha. Leitura: forma em repouso certa, defeito é de pose/deformação — fazer a forma sobreviver às poses, não refazer a nádega.
  - A escuridão vista nos renders **não veio de nenhum vídeo**: é composta — material/COLOR_0 do sulco (`skin.sulco8`, 2–3× mais escuro numa banda larga) × câmera close herdada (0,55 m) × câmera traseira que fotografava a frente × luz fixa sem fill. **Não** é decal, cabelo nem sombra (provado por toggles).
  - Correção v3 no GLB scratch: material do sulco compensado + piso COLOR_0 0,90; geometria/morph/peito intactos. Folha urgente afastada sem roupa em `sheets/folha_urgente_v3_afastado_doses.png` (doses 0/6/12/18 mm × ass/base/ride, trás e perfil). **Dose não decidida** — é julgamento do Lucas.
  - Referência honesta: V30 **não tem equivalente direto** para trás/perfil sem roupa afastado (f077/f020 são outra família/enquadramento, com uniforme). Declarar isso em toda folha de nádegas; não comparar torto.
  - Método em teste: reaproveitar o domo (helper antes do corretivo, com máscara) nas nádegas, **abrindo caminho lateralmente, nunca afundando/cratera** — critério duro do corpo todo.
- **Círculo preto na barriga (titjob)** — diagnóstico em aberto desde 13:45 BRT, pedido pelo Lucas para identificar e ajustar. Não apresentar causa sem prova por toggle/render.
- **Prioridades nomeadas pelo Lucas:** perna bugada, braços, mãos; mais umbigo, barriga e vagina (desenho externo), nádegas redondas + patch das entradas lendo no render sem roupa. (2026-12-15: "rosto" removido das prioridades por decisão do Lucas; prioridade máxima = semelhança com os dois vídeos enviados em 2026-12-15 — vale `PROMPT_GROK_0.1_REFERENCIAS.md`.)
- **Titjob com peça e mãos bugadas = papel do 0.2** (motor/toque), não do 0.1. Não fechar o 0.1 tentando consertar toque; não deixar o bugado do toque esconder defeito do corpo. Validar o corpo sem roupa e com a parte para a câmera.

## Métodos verificados — usar, não redescobrir

Sandboxes do Claude verificados **aqui no Godot real** (só técnica genérica; ele nunca recebeu nada do produto). Índices e relatórios em `~/workspace/claude-sandbox/<nome>/`:

- **Deformação (`deformacao/`):** helper antes do PSD ganha em tudo (joelho 11,96→4,44 mm; ombro/quadril 9,36→1,41); driver swing/twist > RBF; **máscara de corretivo obrigatória**; delta em rest-space (delta em espaço errado custa o dobro); portão `max_local` (p95 não detecta vinco pequeno).
- **Adequação de forma às poses (`adequacao-poses/`, enviado pelo Lucas 2026-12-14 20:13 BRT, verificado no Godot real 21:00 BRT — `RELATORIO_VERIFICACAO.md`):** veredito pela letra 7 PASSA / 5 FALHA (C2a/b/c, C3, C5 — critérios mal especificados registrados, sem reescrita); Python reproduzido idêntico; porte Godot `parity` pass=true (pior erro 2,5e-6 m), `continuous` pass=true (3600 quadros, 0 NaN/pops), `proof` parcial 242/~276 por contenção/timeout, zero SCRIPT ERROR. Diagnóstico por causa: nádega geometria 76% / normal 23% / peso 0%; coxa 67/22/11; barriga normal 60% — é limite do skinning linear, não pintura ruim. Receita em ordem: (1) twist + helper de ½ swing; (2) corretivos PSD com máscara antes do skinning — extremo de cada direção primeiro (1 corretivo = 73% do ganho, 3 = 91%), intermediário onde o colapso é não linear (corretivo único pela metade piora), combinação nas diagonais frequentes; (3) normal por região presa ao helper **só medindo** — com delta de normal no corretivo piora leve, com corretivo só-posição corta 59% do erro restante. Não-regressão da base é critério duro (repouso intacto, vazamento fora da máscara = 0); pose com massa escondida pelo corpo não se julga por render — declarar sem vista válida. Vigiar blend shapes em tamanho cheio no Godot (~2,9 MB/6 shapes no mesh sintético; escala com os vértices da Hibana) e explosão de combinações. **É o caso exato das nádegas (base boa, outras poses estranhas): helper ½ swing + twist no quadril antes de corretivo novo; não repintar pesos.**
- **Bake + normais (`bake-normais/`, verificado 2026-12-14):** **a normal responde por ~94% da leitura redonda e ~95% do efeito "prateleira"** — geometria só 3,6%/0,7%. Normal de esfera/cápsula por região corrige a prateleira (0,80→0,98) sem mexer na geometria. Normais editadas sobrevivem à exportação (máx 0,006° no Godot real). Recalcular normais na pose apaga a edição (~26°). LOD derruba a técnica na faixa estreita do sulco. Verificação automática detecta rotação ≥0,5° com falso positivo zero. **Aplicação imediata:** onde a silhueta está certa e a leitura está achatada (nádegas/barriga/coxas), testar normal por região antes de mais geometria. Bug real achado no baker do Godot (autoteste de cor sRGB) — corrigir antes de confiar no bake via Godot.
- **Comparador (`refcompare-r4/`):** motor Python é o comparador oficial (decisão do Lucas); Godot só renderiza, quem julga é o Lucas no print. Limites conhecidos: sem passe de ID, volume interno lê "sombreamento"; espinho pele-sobre-pele <~8 px pode rotular "outros".
- **Contato macio R2C (`contato-macio-r2/`):** canal lateral + máscara do bojo + ativação por proximidade; zero interpenetração em D=0,04–0,12. (Camada 0.2/0.3.)
- **Pesos de skinning rodada 2 (`pesos-r2/`):** consistência geodésica derrubou a costura virilha-tronco para 0,586 cm. Limite LBS ~45° quadril/~75° joelho — acima disso precisa helper/corretivo.
- **Cabelo (`cabelo-paridade/`):** paridade engine×réplica fechada (causa: gatilho inelástico por arredondamento float32 dos Vector3; diferença 0). Cone anti-farpa + guarda de franja + física fixa obrigatórios.
- **Pipeline de iteração (`pipeline-iteracao/`, adoção aprovada pelo Lucas 12:51 BRT):** checkpoint já em toda frente (44 mortes, saídas byte-idênticas); depois ponte corrigida + watchdog → fila de render como único caminho (armadilha `--headless` confirmada: sobe mas nunca renderiza; partida real 15–29 s sob contenção) → folha/veredito sobre o comparador real com passe de ID → orquestrador por último.
- **Mão que agarra (`mao-massa-r2/`):** rodada 2 corrigiu o contato (penetração 0,19 mm, volume 1,1%) mas o agarre ainda falha (retidos 0/16, slip 190,9 mm) — rodada 3 = fechamento/força por dedo. É 0.2.
- **Controle dois-corpos (`controle/`):** eixo quem-move-quem + controles valor+faixa aprovados com paridade total. É 0.2.

## Fila do Claude (prompts já montados, um por chat, Lucas cola)

1. **Adequação de forma às poses — ENVIADO, RETORNADO E VERIFICADO** (Lucas enviou 2026-12-14 20:13 BRT; verificação no Godot real concluída 21:00 BRT): ver método em "Métodos verificados" acima e relatório em `~/workspace/claude-sandbox/adequacao-poses/RELATORIO_VERIFICACAO.md`. Saiu da fila: agora é aplicação nas nádegas/poses, não prompt pendente.
2. Modo elemento do comparador (raio-X/canal interno) — futuro, não é o gargalo agora.
3. Prompts antigos ainda não enviados: poses extremas como teste, simetria/espelhamento, boca antecipatória, fluido.

Regra da fronteira: Claude só recebe técnica genérica, **nunca** nome do produto, código, vídeo, referência ou arquivo Blender (grep 0 antes de enviar). Todo prompt manda pesquisar referências na internet e citar fontes no README.

## Skills para instalar (Godot + Blender)

Instrução do Lucas (19:46 BRT): commitar os sandboxes verificados com índice do que cada um provou + como aplicar, e incluir a instrução de instalar as skills importantes de Godot e Blender. Já existem em disco, prontas para uso/commit:

- Blender (8): `~/workspace/custom-skills/blender-{animation-rigging,compositing-nodes,geometry-nodes,modeling-modifiers,physics-simulation,python-scripting,scene-rendering,shader-nodes}/SKILL.md`
- Godot: `godot-code-review, godot-debugging, godot-gdscript-patterns, godot-headless-workflow, godot-physics, rose_visual_validation` (mesma pasta)
- **Regras ROSE prevalecem sobre guias genéricos** das skills (SceneTree, um Godot por vez, empacotamento, verificação visual).

## Estado do repo e onde está tudo

- Branch `rose/menu-v2`, último push conhecido `84c17df` (sem push novo até 2026-12-14 à noite). Worktree principal: `~/workspace/rose-1.4.10/phase-2-2/proj-hibana/` (dirty — nunca sobrescrever).
- Memória durável: `~/MEMORY.md` + detalhes em `~/memory/topics/rose-*.md` (referências/reação, toque/mãos/clipping, gameplay/diálogo, sandbox, malha/reconstrução).
- Pacote de decisão mais recente: `~/workspace/scratch/pacote-decisao-v27-2026-12-14/sheets/` (folhas 25–63: rosto, perna, nádegas, pelve, boca, peça, saia, barriga, círculo).
- Vídeo-alvo V30 (@Code_Arct): `~/workspace/user/media_library/video/11/11fa7664a202d6e00f68037b9eca49fca2e927ff5c880b3ddaf90a39013f7ec9.mp4`.
- Gargalos conhecidos do processo (não são defeito do corpo): reinícios recorrentes da VM; fila serial de render (um Godot por vez); prova visual obrigatória a cada passo. Checkpoint + fila de render atacam os dois primeiros.

## Próximo passo sugerido ao acordar

1. Ler este documento + `~/MEMORY.md`.
2. Pegar a folha urgente das nádegas v3 e o pacote v27 e **julgar com o Lucas** (dose do domo, perna v6, rosto).
3. Aplicar o método verificado em ordem: nas nádegas, helper de ½ swing + twist no quadril primeiro, depois corretivos PSD com máscara nos extremos das direções das poses (ass/ride/amazon) com intermediários onde o colapso for não linear — sem repintar pesos e sem regredir a base; normal por região presa ao helper só onde a silhueta já está certa e só medindo (com delta de normal no corretivo pode piorar) → render sem roupa legível lado a lado com V30 (ou "sem equivalente direto" declarado). Prompt pronto para colar no Grok: `~/workspace/claude-prompts/prompt-grok-0.1.md` (cópia em `PROMPT_GROK_0.1.md` nesta pasta).
4. Commits graduais do que for verificado no render, com checkpoint por frente.
5. Só chamar o Lucas para testar no aparelho quando os prints sem roupa estiverem visivelmente fiéis — prints primeiro, S25 depois.
