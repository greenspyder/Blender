# ROSE · instruções para agentes (porta de entrada)

Estado: vigente (2026-12-21). Este arquivo só aponta; um fato, um dono —
o detalhe mora nos documentos linkados, não aqui.

## Estado em 5 linhas

- Repo `greenspyder/Blender`, branch `rose/menu-v2`. Confira `ls-remote`
  antes de cada rodada; worktree velha não é a ponta.
- Hibana é a personagem, Menu V2 é o jogo (`DynamicInteraction/game/`,
  Godot 4.7.2). V1/BUBUROSTO/Burnice são legado preservado, não o foco.
- Foco vigente: terminar a `blow_grossa` (física + aparência); outras
  poses só checagem de regressão.
- 0.1/0.0.5 abertos: sem prova no Galaxy S25, nada está aprovado.
  Teste verde e métrica sem ganho visual não contam como progresso.
- Medidas que não regridem e decisões pendentes: ver [docs/ESTADO.md](docs/ESTADO.md).

## Leia conforme a tarefa (só o que ela exigir)

| Tarefa | Documento dono |
|---|---|
| Qualquer rodada de código/visual | [docs/phase-2-2/GUIA_IA_CODIGO.md](docs/phase-2-2/GUIA_IA_CODIGO.md) |
| Mapa de toda a documentação | [docs/INDEX.md](docs/INDEX.md) |
| Rodar testes / import / pacote | [docs/RODAR_E_TESTAR.md](docs/RODAR_E_TESTAR.md) |
| Folha / validação visual | [docs/FOLHA.md](docs/FOLHA.md) |
| Bake / malha fonte | [docs/BAKE_MALHA.md](docs/BAKE_MALHA.md) |
| Estado, medidas, decisões pendentes | [docs/ESTADO.md](docs/ESTADO.md) |
| Física de contato, canais | [docs/FISICA_CONTATO.md](docs/FISICA_CONTATO.md) |
| Causa provada / sintoma estranho | [docs/ARMADILHAS.md](docs/ARMADILHAS.md) |
| Quem chama quem no Menu V2 | [ARCHITECTURE.md](ARCHITECTURE.md) (topo; «Legado V1» não conferido) |
| Malha × remendo, casca velha | [docs/phase-2-2/CRITERIO_MALHA_VS_REMENDO.md](docs/phase-2-2/CRITERIO_MALHA_VS_REMENDO.md), [docs/phase-2-2/APRENDIZADO_CASCA_VELHA.md](docs/phase-2-2/APRENDIZADO_CASCA_VELHA.md) |
| O que uma rodada anterior provou | `docs/phase-2-2/fisica-0.0.5/RELATORIO_005*.md` (mais recente primeiro) |
| Princípios de validação | [VALIDATION.md](VALIDATION.md) |
| Era 1.4.10/BUBUROSTO | [docs/HISTORICO.md](docs/HISTORICO.md) — histórico, não instrução vigente |

Se o código divergir do documento, o código manda: corrija o documento
no mesmo tipo de commit ou declare a divergência.

## Regras duras (resumo; detalhe no guia)

- Rosto intacto primeiro; queixo nunca avança; olho visível e grande.
- Antes de alterar, decida: malha × remendo e física do motor × pose.
  Contato é física em runtime, nunca forma congelada/autorada.
- Folha antes de anunciar: render no Godot real, referência/base/atual
  com zoom na parte julgada, folha lida inteira, defeitos nomeados.
  Variante feia é rejeitada e revertida; folha quase igual = sem ganho.
- Um Godot por vez; um dono por área; não pise em worktree de outro agente.
- Testes são SceneTree, não gdUnit4. Mínimos da área no guia.
- Bake antes de exportar GLB; editar GLB na mão não dura.
- Não versionar `.godot`, `__pycache__`, `*.uid` solto nem sonda temporária.
- Não regravar tag nem ZIP de `v1.4.9`–`v1.4.10`.

## Commits e pacote

- Commits pequenos, mensagem no imperativo em inglês, push só sem
  regressão visual/de teste, com render pós-push conferido.
- Autor sem `git config` (o prefixo vale só para o primeiro comando):

```bash
GIT_AUTHOR_NAME=ROSE GIT_AUTHOR_EMAIL=dev@local \
GIT_COMMITTER_NAME=ROSE GIT_COMMITTER_EMAIL=dev@local \
git commit -m "message"
```

- Pacote só via `DynamicInteraction/package_integration.py`, de um
  commit limpo, nunca da árvore suja. Não declare validação no Android
  sem o aparelho.

## Encerramento

Diga o que mudou, a prova (testes/folha/medidas), o residual e se houve
ou não prova no S25. Atividade sem resultado não conta: se a rodada não
rendeu, diga isso plainamente.
