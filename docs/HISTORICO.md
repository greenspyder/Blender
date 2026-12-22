# Histórico — AGENTS.md da era 1.4.10/BUBUROSTO

Estado: histórico (preservado verbatim em 2026-12-21, ponta `8130701a`).
Não é a porta de entrada vigente: comece por [`../AGENTS.md`](../AGENTS.md)
e [`INDEX.md`](INDEX.md). Regras daqui que ainda valem (commits pequenos,
autor sem `git config`, pacote só via `package_integration.py`, tags/ZIPs
1.4.9–1.4.10 intocáveis, teste verde ≠ aprovado no S25) foram resumidas
no `AGENTS.md` novo; o resto descreve a era superada. Links dentro do
texto preservado são relativos à raiz do repo (um nível acima daqui).

---

# ROSE · instruções para agentes

Leia nesta ordem, e só o que a tarefa exigir:

1. [CHECKPOINT.md](CHECKPOINT.md) — o que está publicado e o que falta aprovar.
2. [GUIDELINE.md](GUIDELINE.md) — o que a experiência deve parecer. Separe desejado, sugestão e decisão aprovada.
3. [ARCHITECTURE.md](ARCHITECTURE.md) — os sistemas que a tarefa vai tocar.
4. [VALIDATION.md](VALIDATION.md) — como provar o resultado.
5. [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md) — o que já falhou e não se repete.

Confira a branch e o commit antes de editar. A ponta publicada da integração de tecido é `rose/final-cloth-contact-integration-1.4.10` em `dc66ecb`. Não parta de `361eeab`.

Guias `GUIA_*`, `CHECKPOINT_1_3_*` e `DynamicInteraction/TUTORIAL_ANDROID.md` são histórico. Não instale a linha 1.4 por eles.

## Escopo

- Faça só o que foi pedido. Não refatore ao redor. Complexidade técnica a mais não é evolução do produto.
- Não invente sistema que [ARCHITECTURE.md](ARCHITECTURE.md) não lista. Se o código divergir do documento, o código manda. Corrija o documento no mesmo tipo de commit, ou diga a divergência.
- BUBUROSTO é a personagem prioritária. Rosé é legada. hair11 não se troca sem pedido.
- Android decide a experiência. PC e o Godot 4.7.2 headless servem para desenvolver. O aparelho de referência é o Samsung Galaxy S25.
- Teste verde não aprova. A 1.4.10 está publicada e sem aceite no aparelho.

## Arquitetura

- Active Body é a única autoridade motora do corpo. Não passar esse papel ao tecido, a um soft-body novo ou a um grip de apresentação.
- Não alterar `cloth/xpbd.gd`, os colisores de `active_body.make_segment` nem a estrutura de corpos e juntas, sem pedido que cite o defeito medido.
- Não chamar `_lift_pelvis`, `_lean_along`, `_lean_chest` nem `_open_thighs`.
- Não substituir o pose importado de `EyeBone_*_A01` por identidade.
- O botão Adulto foi removido (decisão do dono, 2026-12-07, rodada 4): o produto é só adulto; não há interruptor da peça nem modo Normal jogável.
- Não regravar a tag nem o ZIP de `v1.4.9`, `v1.4.9.1`, `v1.4.9.2`, `v1.4.9.3` ou `v1.4.10`. Hashes no checkpoint.
- Não repetir a correção só de borda nem a difusão por vizinhos do contato têxtil sem uma medição nova. As duas ficaram piores ou insuficientes. Ver a dívida.

## Branches e commits

- Uma branch nova por edição, a partir da ponta publicada que o pedido nomear.
- Commits pequenos. Mensagem no imperativo, em inglês.
- Autor, sem `git config`. O prefixo vale só para o primeiro comando da linha:

```bash
GIT_AUTHOR_NAME=ROSE GIT_AUTHOR_EMAIL=dev@local \
GIT_COMMITTER_NAME=ROSE GIT_COMMITTER_EMAIL=dev@local \
git commit -m "mensagem"
```

- Não versionar `.godot`, `__pycache__`, `*.uid` solto, sonda temporária nem ferramenta de auditoria facial deixada na árvore.
- Atualize o checkpoint quando mudar o que está publicado ou o que foi medido. O hash do ZIP entra depois do pacote, num commit que não altere o jogo, para o ZIP não mudar com o texto.

## Testes e pacote

Siga [VALIDATION.md](VALIDATION.md). Um processo Godot por vez no mesmo projeto. Teste de `SceneTree` encerra sozinho. Não passe `--quit-after 1` nesses scripts.

O pacote sai de `DynamicInteraction/package_integration.py`, de um commit, não da árvore suja. `git archive` de `DynamicInteraction/game`, barras POSIX, sem `.godot`, `tests`, `tools`, `authoring`, `tutorial`, `.py` e `.md`. `project.godot` na raiz. Não use `Compress-Archive`.

Extraia, importe com `--import --quit` e suba a cena principal. `Malformed message!` no adaptador de debug é inofensivo. O import da BUBUROSTO deve repetir `queda_labio_mm -15.8` e `verts_boca 435`.

Informe commit, tamanho, SHA-256 e URL direta. Não anexe o ZIP numa release antiga. Não declare validação no Android sem o aparelho.

## Encerramento

Diga o que mudou, o que ficou de limite, e se houve ou não prova no Android.