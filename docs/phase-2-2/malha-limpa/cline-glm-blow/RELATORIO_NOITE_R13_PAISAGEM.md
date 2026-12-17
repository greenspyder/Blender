# R13 — Paisagem do `blow_grossa` com guarda numérica de cabeça inteira (2026-12-17)

| | |
|---|---|
| Agente | GLM/Cline (rodada noturna 13 — paisagem blow) |
| Data | 2026-12-17 |
| Repositório | `greenspyder/Blender`, checkout `/workspaces/Blender` |
| Branch | `rose/menu-v2`, base HEAD `4836305` |
| Escopo | **Só constantes de câmera paisagem do `blow_grossa`** em `pose_stage.gd`. Retrato intocado; H16/rosto/malha/fonte intocados; sem câmera solta além desta guarda. |
| Commit/push | **Nenhum** — diff deixado na árvore para revisão (`git diff --stat`: 1 arquivo, 9+/7−). |
| Claude | Nada foi enviado ao Claude nesta rodada. |
| Skills do Muse | **Não existem no repo nem no Codespace** (nenhum arquivo de skill do Muse encontrado; declarado também na camada 2 §1.2 e em `CONTINUACAO_NOITE.md`). Declaro e não invento. |
| Galaxy S25 | **Sem prova no aparelho** — não há dispositivo nesta sessão (`VALIDATION.md`: critério final é o do Lucas no aparelho). |

## 1. Refs, guias e fontes lidas (nenhuma inventada)

| Fonte | Caminho | Como usei |
|---|---|---|
| AGENTS.md | `/workspaces/Blender/AGENTS.md` | Escopo, uma branch por edição, sem versionar lixo, teste um processo Godot por vez |
| Relatório camada 2 | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_CAMADA2_BLOW_ESSENCIA.md` | Histórico do fracasso da paisagem fov 34 (cortava a cabeça em ON t25/t50, revertida pelo planejador aos valores GAP 1) e das variantes v3/v4 cortando o topo |
| Estado GAP 1 paisagem | **Não existe arquivo `RELATORIO_CAMADA1` no repo** — o estado aprovado da paisagem GAP 1 está no commit `f3872d8` ("GAP1 blow composition: stage camera constants + landscape pair"), nos comentários de `pose_stage.gd` (linhas 171–182) e na revisão do planejador no rodapé do relatório da camada 2. Declaro a ausência do arquivo e não invento referência. |
| Auditoria 0.1, item 3 da fila §4 | `docs/phase-2-2/malha-limpa/cline-glm-blow/AUDITORIA_01_CONTEXT_O.md` (linha 169) | Mandato desta rodada: "nova varredura de câmera com guarda 'cabeça inteira' medida (v3/v4 cortaram o topo; varrer dy/fov medindo o crop antes de assar)" |
| Continuação da noite | `docs/phase-2-2/malha-limpa/cline-glm-blow/CONTINUACAO_NOITE.md` | Regras "o que NÃO repetir" (paisagem fov 34 sem guarda de cabeça), método de folha antes/depois e comandos |
| Constantes de câmera | `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` linhas 171–182 e `_frame_camera()` (ramo paisagem, ~linha 4730) | Ponto exato da edição: `GROSSA_CAMERA_EYE_LAND`, `GROSSA_CAMERA_LOOK_LAND` e `_camera.fov` do ramo `aspect >= 1.0` |
| Refs visuais | `docs/phase-2-2/reference_frames/blow_novas/folha_d9988248.jpg` (coluna REF da leitura de composição) + renders da camada 2 em `~/blow-scratch/camada2/` | Alvo de composição: ela à direita, ele massa cortada à esquerda, haste horizontal, quadro cortando na cintura |

## 2. O que mudou (1 arquivo, 9+/7−)

`DynamicInteraction/game/ui/menu_v2/pose_stage.gd`, só o ramo paisagem do `blow_grossa`:

1. `GROSSA_CAMERA_LOOK_LAND`: alvo y **0,72 → 0,74** (mira sobe ~1,7° — a cabeça desce no quadro).
2. `_camera.fov` do ramo paisagem: **50,0 → 42,0** (fecha o quadro ~16%: menos faixa escura no topo e corte mais perto da cintura, como na ref d9988248).
3. `GROSSA_CAMERA_EYE_LAND` **intocado**; comentário do ramo reescrito com a guarda numérica e o histórico (fov 34 da camada 2 cortava a cabeça).

Retrato (ramo `else`: fov 36 / look.y −0,13 / pull) — **byte-idêntico**.

## 3. Guarda numérica: margem do topo da cabeça por fase (ANTES × DEPOIS)

Método: render 1280×720 paisagem, 8 fases (t00, t25, t45, t50, t60, t75, t90, t95), corpo dele ON e OFF, `motion_on` off, mesma câmera/luz antes e depois. Detector em Python/PIL no scratch: dentro da janela da cabeça (x 520–940), classificador de fundo (banda escura `max<75` e chão cinza saturação<30) → primeira linha com pixel de personagem = **topo da cabeça/franja dela**; margem = essa linha vs y=0. Nos renders OFF, o pixel de personagem mais alto do quadro inteiro é exatamente o topo da cabeça (conferido por fase — o detector global coincide com a janela da cabeça), então a medida não contamina com o corpo dele.

| Fase | ANTES GAP1 (fov 50 / alvo 0,72) | DEPOIS var1 (fov 42 / alvo 0,74) | Guarda ≥ 20 px? |
|---|---:|---:|---|
| t00 | 77 px | **37 px** | sim |
| t25 | 82 px | **43 px** | sim |
| t45 | 81 px | **41 px** | sim |
| t50 | 81 px | **41 px** | sim |
| t60 | 81 px | **42 px** | sim |
| t75 | 83 px | **44 px** | sim |
| t90 | 83 px | **39 px** | sim |
| t95 | 78 px | **37 px** | sim |

- **Pior fase da variante: 37 px ≥ 20 px — a variante VALE.** O valor ANTES maior só reflete o quadro mais aberto, com faixa morta no topo.
- ON × OFF: o topo da cabeça dela é **idêntico** nos dois corpos em todas as fases (antes 77/82/81/81/81/83/83/78; depois 37/43/41/41/42/44/39/37) — o corpo dele não altera a posição da cabeça dela.
- Corpo dele ON: entra cortado como massa no canto superior esquerdo (topo global y=0 nas 8 fases, colunas 0–392) — igual ao ANTES e intencional, como na ref (massa escura à esquerda); **não é a cabeça dela** e não entra na guarda.

## 4. Leitura visual (folha e renders lidos por mim nesta sessão)

Folha montada: **`/home/codespace/blow-scratch/r13/folha_r13_antes_depois.png`** (1288×3114; 8 linhas t00…t95, coluna ESQ = base GAP1, DIR = var1, corpo ON; só no scratch). Lida inteira. Renders individuais lidos: `base_paisagem_on_t25/t50.png` e `var1_paisagem_on_t25/t50.png`.

- **Cabeça:** inteira na moldura nas 8 fases da variante — rosto, olhos e franja sem corte; margem visível no topo em todas as células.
- **Composição vs GAP1 (ganho):** quadro mais fechado — a faixa escura morta do topo encolhe, ela fica maior no quadro (rosto legível), o rodapé desce de "pé/coxa fora do quadro" para corte na coxa (mais perto do corte na cintura da ref d9988248), ele continua massa cortada à esquerda com a haste entrando horizontal na boca dela.
- **O que NÃO fechou (residual):** o corte ainda é na coxa, não na cintura (chegar lá exigiria mira/fov mais agressivos — o fov 34 da camada 2 já provou esse caminho e cortou a cabeça); a faixa escura do topo não zera (o teto do cenário continua entrando ~40 px); tronco dela ainda lê levemente diagonal (GAP 11, fundação); olho grande e franja curva intocados por regra (rosto/malha fora do escopo).

## 5. Testes (Godot 4.7.2 headless, pós-mudança, 0 `SCRIPT ERROR`)

| Suíte | Resultado |
|---|---|
| `tests/internal_anatomy_test.gd` | **`RESULT PASS`** (blow glande dentro da garganta 60 mm, lateral 0 mm) — log `~/blow-scratch/r13/teste_internal_anatomy.log` |
| `tests/v4_contact_limit_test.gd` | **`RESULT PASS`** — log `~/blow-scratch/r13/teste_v4_contact_limit.log` |

Renders base e variante: 0 `SCRIPT ERROR` (`render_base.log`, `render_var1.log`). Nenhuma asserção afrouxada.

## 6. Custos

- **Tick novo de runtime: não exibido** — a mudança é de constantes de câmera (fov + alvo), não cria nó, malha ou passe novo.
- **Galaxy S25: não exibido** — nenhum aparelho executou esta rodada.

## 7. Scratch (fora do repo, nada versionado)

- Folha: `/home/codespace/blow-scratch/r13/folha_r13_antes_depois.png`
- Renders: `~/blow-scratch/r13/base_paisagem_{on,off}_t{00,25,45,50,60,75,90,95}.png` e `var1_paisagem_…` (32 PNGs)
- Sonda de render: `~/blow-scratch/r13/render_r13.gd` (derivada de `~/blow-scratch/render_blow_cam.gd`; paisagem só, 8 fases)
- Logs: `render_base.log`, `render_var1.log`, `teste_internal_anatomy.log`, `teste_v4_contact_limit.log`

## 8. Decisão e limites

- **Variante APROVADA e mantida na árvore** (sem commit, por regra do pedido): guarda ≥ 20 px nas 8 fases + ganho de composição legível na folha.
- Retrato, H16, rosto, malha, fonte, peça: intocados. Sem câmera solta além da guarda desta rodada. Canal/garganta: nenhum parâmetro tocado (testes de anatomia/contato PASS no estado pós-mudança).
- Sem prova no Galaxy S25 (sem aparelho). Sem skill do Muse (inexistente no repo/Codespace). Nada enviado ao Claude. Sem commit e sem push.
