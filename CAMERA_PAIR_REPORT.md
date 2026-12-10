# Câmeras para o par — relatório de entrega

**Data:** 2026-12-10 ~05:10 (America/Sao_Paulo).
**Branch:** `rose/menu-v2`. **Base:** `6981d0c` (new ass reverse cowgirl).
**Push:** `6981d0c..c4b946f` → `origin rose/menu-v2` (remoto `c4b946f`).

## Commits (1 por pose, só os hunks de câmera, via Git plumbing)

| Pose | Commit | Mudança |
|---|---|---|
| ride | `85fffc1` | `CAMERA_EYE (1.485, 1.148, 1.375)`, `CAMERA_LOOK (-0.071, 0.333, 0.162)` — +14 linhas |
| amazon | `0b60b52` | `CAMERA_EYE (1.895, 0.950, 0.504)`, `CAMERA_LOOK (-0.002, 0.418, 0.091)` — +14 linhas |
| blow | `ef85bda` | `CAMERA_EYE (1.908, 0.666, -1.582)`, `CAMERA_LOOK (0.032, 0.444, -0.341)` — +14 linhas |
| boner | `9ee830b` | `CAMERA_EYE (1.529, 1.102, 1.373)`, `CAMERA_LOOK (-0.129, 0.367, 0.128)` — +14 linhas |
| cum | `c4b946f` | `CAMERA_POS (-1.890, 1.100, 2.230)`, `HIPS_POS (0.242, 0.001, 0.494)` (coords Blender; o `_blender_to_godot` do palco reproduz o olho/alvo Godot) — 4 linhas |

Total: 5 arquivos, 58 inserções, 2 remoções. **Nada mais foi commitado.**
O `ass` NÃO recebeu câmera explícita (ver § "ass").

## Método (medido, não adivinhado)

1. **Direção do render Blender:** `Dolly_Camera` de cada `.blend` (loc + rot `matrix_world`, Euler XYZ = Rz@Ry@Rx) trazida para o quadro do palco por transformada de Kabsch por pose (resíduo mediano 8,7–12,3 mm; rotação 0,29–1,26°). O alvo é o ponto do eixo da câmera mais próximo do centro do par.
2. **Distância (fit enquadrado):** nuvem de pontos dos ossos `DEF-*` dela + dele (todas as fases do ciclo) projetada na câmera (FOV 50°, 960×720), com margem 10% + 0,12 m de malha. Distâncias finais: ride 2,135 m; amazon 2,013 m; blow 2,260 m; boner 2,200 m; cum 2,961 m (Blender: 1,18 / 1,04 / 1,74 / 1,23 / 0,74 m — o Blender corta as extremidades do par; o fit garante os dois inteiros).
3. **Verificação analítica (NDC):** projeção da nuvem pelo olho/alvo final — todos os pares cabem com margem: ride u 0,25–0,75 v 0,19–0,87; amazon 0,26–0,77 / 0,13–0,86; blow 0,17–0,82 / 0,23–0,84; boner 0,28–0,80 / 0,28–0,86; cum 0,30–0,64 / 0,35–0,90.
4. **Verificação visual (palco real):** `delta-tools/render_pair_cam.gd` (novo) — instancia o `pose_stage.tscn` pelo `PoseRegistry` e renderiza **sem tocar na câmera** (a câmera do palco é a `camera_eye`/`camera_look` da pose). Renders em `phase-2-2/pose_render_check/pair_<pose>.png`. O log confirma o olho usado (`stage camera eye=(...)`).

## Verificação visual — o que cada render mostrou

- **ride** (`pair_ride.png`): os dois no quadro, inteiros, centrados; vista 3/4 frontal-direita-alta (direção do render Blender); peça visível (ponta rosa); nada cortado nas bordas. **PASS.**
- **amazon** (`pair_amazon.png`): os dois inteiros; ela de costas, pernas levantadas (pés no topo do quadro), peça visível ao centro; ele abaixo. Nada cortado. **PASS.**
- **blow** (`pair_blow.png`): os dois inteiros; ele sentado, cabeça/rosto visível (barba), ela debruçada com o cabelo lilás ao centro, peça vertical visível. Nada cortado. **PASS.**
- **boner** (`pair_boner.png`): os dois inteiros; ela de costas, pernas dele estendidas à direita, peça visível. Nada cortado. **PASS.**
- **cum** (`pair_cum.png`): os dois inteiros e centrados; ela de frente (rosto e vestido branco visíveis), ele abaixo dela. Nada cortado. **PASS com nota:** duas pequenas manchas escuras no topo do quadro (fora do par) — artefato pré-existente (o "dark blob" no topo-centro das posecams, já anotado pelo agente do masculino), não é corte nem defeito da câmera.

## Decisões

- **`ass`: sem câmera explícita.** O remoto trocou o `ass` (curvo) pela reverse cowgirl (`6981d0c`). A câmera antiga (vista traseira direta) esconderia o corpo dele e a frente dela — o próprio agente do novo `ass` verificou que o enquadramento certo é o perfil lateral via `FRAMING` (`face "back"`) + fit por osso (`a455221`): olho (0,341; 0,503; −2,264), dois corpos inteiros. Não sobrepus.
- **Sobreposição com o fix da câmera principal (`a455221`):** o fit por osso dele já enquadra o par (alturas 0,62–0,75) pela direção do `FRAMING` (vista lateral). Minhas câmeras explícitas **têm precedência** no palco e o substituem nas 5 poses — pela **direção do render Blender** (3/4 diagonal), que é o que esta tarefa pedia. Se o dono preferir a vista lateral do `FRAMING`, basta remover os blocos `CAMERA_EYE`/`camera_eye()` (1 hunk por pose).
- **`blow` mais longe que o "too far" anterior:** 2,260 m (a validação do botão Olhar reprovou 2,29 m como "longe demais" para ela sozinha). O par é mais largo que ela sozinha (2,01 m vs 1,59 m); caber os dois inteiros força a distância. O render mostra o par ocupando 65% da largura — aceitável pelo critério "os dois visíveis", mas é o enquadramento mais folgado do conjunto; se o dono achar longe, o próximo passo é fechar no contato (e não no par inteiro).

## Achados (para outros agentes — não corrigidos aqui)

1. **`_blender_to_godot` é um espelho (bug, NÃO corrigido):** usa `(x, z, y)` (det −1). O certo é `(x, z, -y)`. Prova por Kabsch nos 177 ossos do masculino por pose: conversão correta → resíduo mediano 12,0–12,3 mm, rotação 0,4–1,3°; espelho → 122–146 mm, 37–178°. Afeta a câmera do `cum` (via `camera_pos`/`hips_pos`) e qualquer câmera futura em coords Blender. O `cum` deste trabalho armazena os valores pré-espelhados para a conversão atual reproduzir o olho/alvo Godot — **se o espelho for corrigido, o `CAMERA_POS`/`HIPS_POS` do `cum` precisa ser re-escrito em coords Blender verdadeiras.**
2. **Bug de sinal no fit (corrigido neste trabalho):** a condição certa é `d >= lat/tan − depth` (ponto atrás do plano do alvo, mais perto da câmera, projeta MAIOR). O código antigo usava `d >= depth + lat/tan` e sub-enquadrava esses pontos — o `cum` v1 cortava 6% embaixo (v=1,06). Corrigido em `compute_cameras.py` (3 sítios).
3. **A composição da pose é V3 (o local armazenado SUBSTITUI o local de repouso):** `G[pai]⁻¹ · G[osso]`. V1 (repouso×pose) e V2 (pose×repouso) erram 500–900 mm. Validado: pelve dela no `ride` y=0,428 (exato com a medida pura do palco do agente D1); `DEF-spine` dele erro 0,6 mm.
4. **A sonda `probe_pair_bounds_all.gd` NÃO produz saída:** duas execuções longas (32 min e ~63 min de CPU) sem um PNG nem uma linha — o `print` fica no buffer do stdio (nunca dá flush sem sair) e o carregamento por pose é lento sob carga. Substituída por `render_pair_cam.gd` (mesmo padrão do `render_pose_check.gd`, sem sobrescrever a câmera): ~2 min por pose, olho confirmado no log. **Não reusar a sonda antiga.**
5. **A VM reiniciou 2× durante a noite** (uptime 0 min nas duas vezes), matando sondas longas e limpando `/tmp`. Ferramentas e resultados intermediários precisam viver em `~/workspace`, não em `/tmp`.

## Ressalva (honesta)

As câmeras foram **verificadas visualmente na geometria da árvore** (que difere do remoto em detalhes: `ride` com `BASE_POSE` re-derivada do rig.001 — o remoto ainda tem rig.002; `amazon`/`cum` com valores de braço/mão do trabalho não commitado de outros agentes). As diferenças são de poucos cm; o fit tem margem de 10% (~20 cm) + 0,12 m de malha, e a direção da câmera não depende delas. Quando o rig-fix e os braços pousarem no remoto, o enquadramento continua válido — mas vale um re-render de confirmação nesse momento (o agente de validação da noite pode fazer).

## O que aprendi (regra do Lucas, 2026-12-10 00:35)

- **Fit de câmera: o sinal do `depth` decide tudo.** Pontos atrás do plano do alvo são os que cortam — a fórmula ingênua (`depth + lat/tan`) os ignora. Sempre projetar a nuvem (NDC) depois do fit; o número do fit sozinho mente.
- **Conversão Blender→Godot: `(x, z, y)` é espelho, não rotação.** Verificar com Kabsch sobre os ossos antes de confiar em qualquer câmera vinda do Blender; o erro só aparece como "a câmera está do lado errado".
- **Sonda longa + `print` sem flush = silêncio total.** Em Godot `--script` com saída redirecionada, nada aparece até o processo sair. Render curto por pose + `save_png` (disco) é o único sinal confiável de progresso.
- **A árvore mente sobre o remoto.** Diff `FETCH_HEAD` vs árvore antes de commitar: aqui a árvore tinha rig-fix, braços e um `blow` desatualizado (sem o lip-drive `3931ebf`) misturados com as minhas câmeras. O caminho certo é extrair o arquivo do remoto, aplicar só o meu hunk, commitar por plumbing — nunca commitar o arquivo da árvore.
- **Não commitar câmera de pose que não existe mais.** O `ass` foi substituído no remoto enquanto eu verificava; a câmera antiga teria enquadrado a pose errada. Conferir o HEAD remoto imediatamente antes do push.
