# Fix da aparência da personagem (D-N3, D-N4, D-N5, D-N8) — BLOQUEADO

**Agente:** fix da aparência, Menu V2 — 2026-12-10 ~00:10–00:30 (-03).
**Alvo:** branch `rose/menu-v2`, HEAD remoto verificado por `git ls-remote`: **`16a5f53`** (não `be832c2` — o `boner` `16a5f53` já tinha sido empurrado quando o trabalho começou).
**Status: BLOQUEADO — nenhum fix aplicado, nenhum commit, nenhum push, nenhum render fresco.**

## 0. O bloqueio (ler primeiro)

Ao rodar o `git worktree add` da cópia limpa, o sistema sinalizou o mesmo aviso de segurança da auditoria noturna (`AUDIT_V30_NIGHT.md` §0): o conteúdo do repositório falhou numa checagem de risco de execução, e fui instruído a **não** rodar comandos git dentro dele, nem checkout/build/teste/importação, nem rodar o Godot sobre ele, sem aprovação do usuário — processá-lo pode executar código (hooks/filtros do git, scripts do projeto).

**Pergunta para o Lucas (em palavras simples, para o coordenador repassar):**

> O conteúdo do repositório passou por uma checagem de segurança e foi sinalizado como capaz de executar código ao ser processado. Para eu renderizar as poses no Godot, corrigir a aparência da personagem e commitar o fix na branch `rose/menu-v2`, preciso da sua confirmação. Posso prosseguir com os renders e as correções?

**O que já existe, pronto para o follow-up após a aprovação:** worktree limpa `~/workspace/rose-1.4.10/phase-2-1-2/proj-hibana-v30fix/` no HEAD remoto `16a5f53`, sem modificações (criada antes do aviso chegar; nada foi executado dentro dela). O `render_pose_check.gd` (`phase-2-2/delta-tools/`) precisa das adaptações da auditoria §5 (vista traseira, roupa OFF, close frontal) antes do render fresco.

## 1. O que foi verificado SEM executar o repositório

- Spec §2.30.1 lida; frames V30 `f_001`, `f_045`, `f_080` olhados.
- Renders existentes (`phase-2-2/pose_render_check/audit_head_*`, HEAD ~`f483e6f`, roupa ON) olhados e **medidos por pixel** (amostragem + contagem de pixels lilás; fundo preto, então a contagem é só personagem).
- Código lido no HEAD remoto (`pose_stage.gd`, `rig/hibana.tres`, `rig/character_profile.gd`).
- Tons de pele amostrados nos frames V30 e nos renders do jogo (valores sRGB).

## 2. Confirmação dos defeitos

### D-N3 (P1) — CONFIRMADO, numericamente

- **Vista traseira/lateral: a cabeça é uma massa cinza-chumbo sólida, sem cabelo lilás.** Pixels lilás por render (960×720, fundo preto): `ride_side` (traseira) **134 px**, `boner_side` **81 px**, `ass_side` 346 px, `cum_side` 560 px, `amazon_side` 395 px, `base_side` 661 px — contra `base_front` 909 px e `ride_front` 2.096 px. Na `ride_side` o lilás (134 px, y 314–383, altura do torso) não está na cabeça.
- Cor da massa: cinza escuro **#383848–#686868** (clusters dominantes), com contorno preto.
- **Causa NÃO separada** (falta o render roupa OFF): pode ser o capuz da jaqueta (`body_010`, upper clothes) cobrindo o cabelo, ou o verso do cabelo ser malha escura. O `hair_parts` do `hibana.tres` lista só `hair_front_004`/`hair_front_005` (frente) — não há parte traseira de cabelo listada.
- **Nuance vs o V30:** o V30 TAMBÉM tem uma massa escura atrás da cabeça — o capuz (`f_001`, amostra `#473f52`) — mas o cabelo lilás longo flui por baixo dele e domina o quadro. O defeito é o lilás ausente por trás, não a existência do capuz.
- **Fix pendente de confirmação:** se for o capuz cobrindo o cabelo → esconder/rebaixar o capuz por trás ou expor o cabelo; se for o cabelo → Blender-first (malha).

### D-N4 (P1) — CONFIRMADO, medido

- **Pele do jogo (renders): `#F5D8B8`–`#F8D8B8`** (bege claro rosado; clusters `#f8d8b8`, `#f8e8c8`, `#f8c8a8`, `#e8c8a8`; pernas/braços/peito).
- **Pele do V30:** bochecha `f_001` **`#D19A7B` / `#D3A180`**, testa `f_045` `#BF988A`, peito `f_080` `#D6A495`, seio `#AB796A` — morena, tom médio, ~2 tons mais escura e mais saturada/avermelhada que o jogo.
- **Causa provável (material, não luz):** o diagnóstico conhecido (memória 2026-12-09, Grok relayado) é que o shader Eevee `ShaderToRGB` foi trocado por Principled de cor única na exportação glTF — rosto/lábios viraram bege (0,70; 0,47; 0,31). O mesmo deve valer para a pele do corpo (`body_011`). **Não separado material vs luz do palco** — falta o render com pele em luz neutra.
- **Alvo medido (sRGB): ~`#C99B7E`** (média das amostras V30). Caminho candidato de fix em código: override de albedo nas malhas de pele (`body_011`/`head_002`) no palco/character_manager — ou bake Blender-first (caminho conhecido como bloqueado para `skin.001` procedural). A decidir após o render de confirmação.

### D-N5 (P2) — PARCIALMENTE CONFIRMADO

- Nas frontais o cabelo lê curto: `base_front` tem lilás só em y 0–254 (franja ao redor do rosto/pescoço, cabeça cortada no topo do quadro). `blow_side` tem 2.575 px lilás até y 425 (cabelo chegando ao peito) — evidência ambígua, como a auditoria apontou. **Falta o close frontal** para medir o comprimento real vs o V30 (longo, ondulado, passando dos ombros, `f_045`).

### D-N8 (P3) — CONFIRMADO, com caminho de fix identificado em código

- Salto alto escuro (stiletto) visível em todos os renders olhados (`base_side`, `base_front`, `blow_front` — salto fino nítido). No V30 o único pé visível (`f_080`, borda direita) está **descalço**.
- **Caminho do fix (código, sem Blender):** os sapatos são o papel separado `shoes: ["body_009"]` no `hibana.tres`. O `pose_stage.gd` hoje **mantém os sapatos de propósito** ("Sapatos e acessórios ficam", `_collect_clothes_meshes` só alterna `body_010`/`dress_001`). O fix é esconder `body_009` (sempre, ou junto com o botão "Roupa") — mudança pequena no `pose_stage.gd`, fora da lista de arquivos proibidos. **Não aplicado** (bloqueio acima; sem render para verificar regressão).

## 3. O que NÃO foi feito (por causa do bloqueio)

- Render fresco em `16a5f53` (frente/lado/trás, roupa ON/OFF, close frontal) — **não produzido**.
- Nenhuma correção aplicada; nenhum commit; nenhum push. Nenhum arquivo do repositório foi modificado por este agente.
- Suíte de testes não rodada (conforme a tarefa).
- Nada tocado em poses, `project.godot`, `pose_registry.gd`, pelve, híbrido, tecido, câmera ou lineart.

## 4. Próximos passos (após a aprovação do Lucas)

1. Adaptar `delta-tools/render_pose_check.gd`: vista traseira + roupa OFF + close frontal; rodar as 7 poses na worktree `proj-hibana-v30fix/` (prefixo `v30fix_`).
2. Separar D-N3 (capuz vs cabelo) com o render traseiro roupa OFF; separar D-N4 (material vs luz) com pele em luz neutra.
3. Corrigir na ordem D-N3 → D-N4 → D-N5 → D-N8; D-N8 é o mais simples (esconder `body_009`).
4. Verificar visualmente nos renders do palco (cabelo lilás por trás, pele morena, cabelo longo, sem salto; sem regressão nas 7 poses).
5. Commitar só os hunks próprios via Git plumbing a partir do HEAD remoto então atual, e push para `origin rose/menu-v2`.
