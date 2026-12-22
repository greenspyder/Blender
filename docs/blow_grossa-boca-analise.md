# blow_grossa - boca: insercao completa, abertura e tamanho da peca

Data: 2026-12-21. Branch: rose/kimi-blow-opening-sheet.
Escopo: so analise/documentacao. Nenhum codigo visual alterado.

## Passo a passo
1. git worktree list/status: principal /workspaces/Blender (aa263c31)
   e /workspaces/rose-menu-v2 (46ab68ce, rose/menu-v2).
2. Busca compacta por blow_grossa em DynamicInteraction/game/ui:
   57 ocorrencias (pose_stage_core.gd 37, pose_stage.gd 12,
   pose_stage_camera.gd 4, menu_v2.gd 3, fluid_renderer.gd 1).
3. Leitura de constantes, contato e canais de deformacao.
4. MCP: portas 25463/9876 encaminhadas no VS Code, mas TCP local
   127.0.0.1 fechado nas duas: servidor MCP nao escutava.
5. Cline: webview em branco mesmo apos reload; Helium nao
   confirmado nem usado. Gasto: R$ 0 do teto de R$ 5.

## Insercao completa hoje
- pose_stage_core.gd: blow_grossa, contact=mouth, MOUTH_AXIS,
  insert_past=0.068, PIECE_INSERT_PAST=0.068.
- AIM_GLANDE_DEPTH[blow_grossa]=0.138 (blow=0.085);
  GAG_DEPTH=0.150. Folga de apenas 0.012.
- Sem clamp explicito ligando insercao ao comprimento real da
  peca por personagem; valor fixo nao derivado do tamanho.
- Escala entra via model_scale()/base_scale; sem medir a peca
  em runtime, insercao completa pode sobrar/faltar por escala.

## Abertura da boca/garganta
- Canais: throat_widen, lip_pull, throat_bend, mouth_phys,
  jaw_open, lip_part, cheek_bulge, tongue_press, tongue_down
  (contact_physics.gd, internal_anatomy.gd).
- throat_widen e dirigido por pressao de contato
  (spring/damping), nao por abertura-alvo em mm.
- Nao ha constante de abertura maxima nem relacao
  abertura x diametro da peca encontrada.
- Conclusao: nao da para afirmar abertura = tamanho da peca;
  falta medir diametro na secao de contato x abertura efetiva.

## Riscos e verificacao sugerida
- Folga 0.138->0.150 pequena: escala maior pode passar do limite.
- Logar profundidade, insert_past e escala em runtime.
- Medir diametro da peca e abertura dos labios; capturar frames
  no inicio, meio e insercao completa.
- So depois decidir clamp: profundidade <= comprimento util e
  abertura-alvo proporcional ao diametro medido.

## Git nao commitado (decisao: nao commitar blends/cache)
- Principal: 0 staged, 6 .blend modificados (143-546 MB),
  526 untracked (297 scratch-olhos3, 228 DynamicInteraction
  sendo 138 em .godot, 1 tools/__pycache__/*.pyc).
- rose/menu-v2: 8 entradas (6 M, 2 ??), ahead 1.
- Este documento e o unico arquivo deste commit.
