# ROSE · instruções para agentes

Leia nesta ordem, antes de editar: [CHECKPOINT.md](CHECKPOINT.md), [ARCHITECTURE.md](ARCHITECTURE.md), [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md), [ROADMAP.md](ROADMAP.md). Confira `git status`, a branch e o commit. A entrega publicada da postura é `d848ab9` na branch `rose/postural-experience-refinement-1.4.9.3`, árvore de jogo `b0f218c`.

Guias `GUIA_*`, `CHECKPOINT_1_3_*` e `DynamicInteraction/TUTORIAL_ANDROID.md` são histórico. Não instale a 1.4.9.x por eles.

## Escopo

- Faça só o que foi pedido. Não refatore ao redor. Não "melhore" o solver, o colisor ou a câmera para esconder um problema de pose.
- Não invente sistema que não está em [ARCHITECTURE.md](ARCHITECTURE.md). Se o código divergir do documento, o código manda e o documento deve ser corrigido no mesmo tipo de commit, ou a divergência deve ser dita.
- BUBUROSTO é a personagem prioritária. Rosé é legada. hair11 não se troca sem pedido.
- Android é a plataforma que decide a experiência. PC e o Godot headless 4.7.2 servem para desenvolver e testar. O aparelho de referência é o Samsung Galaxy S25.
- Funcionalidade publicada e teste verde não são aprovação. A 1.4.9.3 espera o usuário no Android.

## Arquitetura que não se mexe sem pedido explícito

- Não alterar `cloth/xpbd.gd`, os colisores criados em `active_body.make_segment`, a arquitetura de colisão do vestuário, nem a estrutura de corpos e juntas do Active Body.
- Não chamar `_lift_pelvis`, `_lean_along`, `_lean_chest` nem `_open_thighs`.
- Não fundir `rose/final-cloth-contact-integration-1.4.9.1`. Não supor commit local dessa investigação além da ponta remota `1695463`.
- Não substituir o pose importado de `EyeBone_*_A01` por identidade.
- Não apagar o botão Adulto. Ele é o único interruptor da peça. Não há outra trava de idade.
- Não publicar por cima de `v1.4.9`, `v1.4.9.1`, `v1.4.9.2` ou `v1.4.9.3`. Hashes em [CHECKPOINT.md](CHECKPOINT.md).

## Branches e commits

- Uma branch nova por edição, a partir da ponta publicada que o pedido nomear. Confira o commit. `361eeab` não é a 1.4.9.2 publicada.
- Commits pequenos, cada um recuperável. Mensagem no imperativo, em inglês, no estilo do repositório.
- Autor dos commits de jogo e de documento, sem `git config`:

```bash
GIT_AUTHOR_NAME=ROSE GIT_AUTHOR_EMAIL=dev@local \
GIT_COMMITTER_NAME=ROSE GIT_COMMITTER_EMAIL=dev@local \
git commit -m "mensagem"
```

O prefixo vale só para o primeiro comando da linha. Não use `export` numa linha e `git commit` na seguinte.

- Não versionar `.godot`, `__pycache__`, `*.uid` solto, sonda temporária, nem ferramenta de auditoria facial deixada na árvore.
- Atualize [CHECKPOINT.md](CHECKPOINT.md) quando a edição mudar o que está publicado ou o que foi medido. O hash do ZIP entra num commit só de checkpoint, depois do pacote, para o ZIP não mudar com o texto.

## Testes

- Rode o teste que cobre a mudança e o de regressão vizinho. Um processo Godot por vez no mesmo projeto.
- Binário usado neste ambiente: Godot 4.7.2 estável. Teste de `SceneTree` encerra sozinho. Não passe `--quit-after 1` nesses scripts.
- Teste automático não substitui captura da cena principal. Pose não é válida só porque a base mudou. Confira apoio (pé, joelho, mão, coxa, pelve), centro de massa e se o corpo ainda flutua 10 s depois.
- A câmera não corrige física. Para foto de diagnóstico, pare o processo antes de escrever `camera.global_transform`, senão a órbita apaga o enquadramento.
- Não afrouxe `adult_position_test` para eliminar a falha da câmera atrás das nádegas.
- Diga o que não rodou. Nunca declare validação no Android sem execução real no aparelho.

## Pacote Android

Use `DynamicInteraction/package_integration.py` a partir de um commit, não da árvore suja. O ZIP é um `git archive` de `DynamicInteraction/game` com `LEIA_PRIMEIRO.md`.

- Barras normais. Não use `Compress-Archive`.
- Sem `.godot`, testes, ferramentas, `.py` e `.md` de jogo. `project.godot` na raiz do ZIP.
- Extraia, importe com `--import --quit` e suba a cena principal com `--quit-after`. `Malformed message!` no adaptador de debug é inofensivo. O import da BUBUROSTO deve repetir `queda_labio_mm -15.8` e `verts_boca 435`.
- Informe commit da entrega, commit da árvore de jogo se forem diferentes, tamanho, SHA-256 e URL direta da release. Não anexe o ZIP numa release antiga.

## Encerramento

No fim, diga o que mudou, o que ficou de limite, e se houve ou não prova no Android.
