# Menu V2 — verificação final (agente 12)

- Branch: `rose/menu-v2`
- Commit verificado: `561055a` ("Enter the pose when clicking it in Menu V2")
- Base: `672e446`
- Data: 2026-12-09
- Método: import headless do Godot 4.7.2 + duas sondas SceneTree headless
  (estática e de runtime) + leitura do código das poses, do palco e do menu.
  As sondas eram temporárias e foram removidas; só este relatório foi commitado.
- Sem prova no aparelho (Galaxy S25). Headless não é aprovação no aparelho.

## Resumo

O Menu V2 abre, lista as 7 poses novas (sem legadas, sem escolha de
personagem) e o clique numa pose entra no palco e carrega a Hibana com
o esqueleto. **Mas o Menu V2 ainda não está completo nem fiel ao objetivo:**
a peça nova e a lineart não existem, o V1 não é acessível pelas
configurações, a postura base do corpo não é aplicada (a personagem fica
em pé, em repouso) e o palco não tem toque/interação. Ou seja: o menu e
o palco funcionam como estrutura, mas a pose não está como no render e
não dá para interagir com ela.

## Resultado por área

| Área | Resultado | Detalhe |
|---|---|---|
| Menu V2 abre (cena principal) | PASS | `project.godot` aponta para `res://ui/menu_v2/menu_v2.tscn`; a cena carrega e instancia sem erro. |
| Lista de poses (7 novas) | PASS | Registro retorna `["amazon", "ass", "base", "blow", "boner", "cum", "ride"]`. Nenhuma pose legada (`oral`, `rear`, `prone`, `chair`, `stand_lean`, `chest_close`, `low_front`, `free`) aparece. |
| Sem escolha de personagem | PASS | Menu V2 é só Hibana; não há seletor de personagem (o comentário do código confirma "Hibana only, no character selection"). |
| Clique na pose entra no palco | PASS | O menu liga o clique ao `pose_stage.tscn`; o palco instancia e carrega a personagem. |
| Palco carrega a Hibana (7 poses) | PASS | Runtime: as 7 poses carregam modelo + esqueleto (`character_manager.prepare`, mesmo mecanismo do V1). 24 PASS, 0 FAIL na sonda de runtime. |
| Pênis novo (`penis_hibana.glb`) | **FAIL** | O arquivo não existe em `assets/`. Todas as poses o referenciam (`res://assets/penis_hibana.glb`), mas só existe o `penis_burnice.glb` antigo. O palco não quebra por isso (documentado no próprio `pose_stage.gd`), mas a pose fica sem a peça. Agente 2 pendente. |
| Lineart (`hibana_lineart.glb`) | **FAIL** | O arquivo não existe em `assets/`. Só existe o carregador (`ui/menu_v2/lineart_loader.gd`, que procura `res://assets/hibana_lineart.glb`). Sem o GLB, a pose fica sem o contorno. Agente 3 pendente. |
| V1 acessível pelas configurações | **FAIL** | `PoseRegistry.open_menu_v1()` existe (muda a cena para `res://gameplay/main.tscn`), mas **não há nenhum chamador**: não existe item "Menu V1" nem tela de configurações no Menu V2 (`menu_v2.tscn` / `menu_v2.gd` não têm configurações). A função é código morto até alguém ligar um botão a ela. |
| Postura base do corpo | **FAIL** | As poses medem o MOVIMENTO (offsets do ciclo via `sample(t)` / mandíbula / quadril), mas **não definem a postura base** (ajoelhada, de quatro, etc.). `apply_to_character` (base, blow, boner, cum) só zera posição/rotação/escala — não posa nenhum osso. `ride`, `amazon` e `ass` **nem têm** `apply_to_character`. O palco aplica só os offsets de movimento por cima da pose de repouso. Confirma o defeito que o Lucas viu no aparelho (personagem parada em pé, vestida). |
| Toque / interação no palco | **FAIL** | O palco não tem `adult_interaction`, nem controle da peça, nem entrada de toque — só o botão "Voltar ao Menu V2". É um visualizador passivo. O Lucas espera tocar nela na pose. |
| Movimento da pose | PASS (parcial) | Os canais de movimento existem e o palco os aplica: `sample(t)` (ride, amazon, ass), `jaw_angle_deg` ~10° (blow), `hips_pitch_deg`/`hips_rise_mm`/`hips_depth_mm` (boner), fluido como estado (cum, só no rótulo). Mas como a postura base não é aplicada, o movimento roda por cima do corpo em pé. |
| Fluido | PARCIAL | Só no rótulo (`fluid_amount` no `StatusLabel`). O visual do fluido não existe no palco. |
| Arquitetura (Active Body) | DIVERGÊNCIA | O palco aplica a pose com `set_bone_pose_rotation/position` direto no esqueleto, desviando do Active Body (a autoridade motora documentada em `AGENTS.md`). Por isso não há toque/ragdoll. A integração híbrida (animação como ALVO do Active Body + `adult_interaction` no palco) é o próximo passo, não parte desta verificação. |

## Números das sondas

- Sonda estática (cena, registro, scripts, recursos): **38 PASS, 9 FAIL**
  (resumo da própria sonda). Correções após leitura do código:
  - 4 dos FAILs eram artefato da sonda (nomes de método errados:
    `jaw_angle_deg`, `hips_pitch_deg` etc. existem; e o "sem escolha de
    personagem" era o comentário "Hibana only, no character selection"
    contendo as palavras "character" e "select").
  - 3 dos FAILs são inconsistência real de interface: `ride`/`amazon`/`ass`
    usam `penis_available`, enquanto `base`/`blow`/`boner`/`cum` usam
    `piece_available`. O palco testa com `has_method`, então não quebra,
    mas a interface das poses não é uniforme.
  - 2 dos FAILs são reais e bloqueiam: `penis_hibana.glb` e
    `hibana_lineart.glb` não existem.
- Sonda de runtime (palco por pose, headless): **24 PASS, 0 FAIL**.
  As 7 poses carregam modelo + esqueleto e o palco se mantém vivo.
  (Os checks de "peça/lineart ausente" foram escritos esperando a ausência,
  para confirmar o gap conhecido — não são um passe da funcionalidade.)

## O que falta (não está no branch)

1. **Agente 2 — pênis novo:** `assets/penis_hibana.glb` (`penis.001` do
   `hibana_blow`, 860 v / 866 f). Sem ele, nenhuma pose tem a peça.
2. **Agente 3 — lineart:** `assets/hibana_lineart.glb` (Line Art bakado
   para malha, skinned no rig). Sem ele, nenhuma pose tem o contorno.
   O carregador já existe e espera esse caminho.
3. **Agente 11 — V1 nas configurações:** criar o item "Menu V1" nas
   configurações do Menu V2 e ligá-lo a `PoseRegistry.open_menu_v1()`.
   Hoje a função existe mas ninguém a chama.
4. **Postura base (defeito encontrado pelo Lucas):** as poses precisam
   definir a postura base do corpo (ossos), não só os offsets de
   movimento. Sem isso, a personagem fica em pé em todas as poses.
5. **Toque/interação no palco:** ligar o `adult_interaction` (e, depois,
   o Active Body como alvo da animação — o híbrido) para a pose deixar
   de ser um visualizador passivo.

## Não verificado

- Nenhum teste no Galaxy S25 (só headless aqui).
- Não existe suíte de testes do Menu V2 no repositório; a suíte do V1
  (`adaptive_pose_control_test`, `dynamic_pose_test`) não foi rodada
  porque testa o sistema de estações do V1, que o palco do Menu V2 não usa.
- O visual da pose no aparelho (a personagem em pé é um relato do Lucas
  com print, confirmado pelo código aqui).

## Conclusão

**Não está pronto para o Lucas usar como produto.** A estrutura (menu,
registro, palco, carregamento da Hibana) funciona, mas as poses estão
incompletas: sem peça, sem lineart, sem postura base e sem interação.
O próximo trabalho é: agentes 2 e 3 entregarem os GLBs, o agente 11 ligar
o V1 nas configurações, e um conserto da postura base + toque no palco.
