# Prompt — Corrigir a Hibana quebrada no jogo (mesmo problema da Burnice)

**Contexto:** ROSE 1.4.10, Godot 4.7.2, branch `rose/hibana-integration`, revisão `e83d7fd` (nada enviado). A Hibana é a personagem padrão. A Burnice está depreciada. **Foque só na Hibana.** Não ajuste a Burnice nem a BUBUROSTO.

## O problema

A Hibana está toda quebrada no jogo (testada no aparelho, pose `free` em pé, sem estação). Captura: `workspace/user/files/1796790231953_38_yo5h.jpeg`.

O que se vê na captura:
- O corpo está inclinado para o lado, o tronco torcido.
- A cabeça está inclinada ~90° para o lado.
- Um braço está levantado por cima da cabeça; o outro pendurado.
- A barriga parece inchada; o pescoço parece longo e fino.
- A pele está plana (cor Principled, sem o toon — esperado).

É semelhante ao que aconteceu com a Burnice: o modelo no Godot não correspondia ao arquivo Blender — o corpo ficava "horroroso", torcido, diferente da fonte.

## O problema da Burnice (referência)

Na Burnice, a causa raiz foi: o modelo no Godot vinha da **pose de repouso de edição** do Blender, não da **pose de viewport** (dirigida por constraints). A pose de viewport e o repouso de edição são corpos diferentes. A correção foi: congelar a pose de viewport, restaurar a hierarquia DEF, e escrever o GLB (commits `a8bb0f0`, `93de207`, `2402738` na branch `rose/burnice-integration`; detalhado no `BURNICE_HANDOFF.md`).

## O que investigar (nesta ordem)

O handoff da Hibana (`HIBANA_HANDOFF.md`) diz que a pose de viewport foi aplicada (ação `kat.001`, quadro 2) e que só ~5 ossos DEF foram posados (maioria os seios, ~10–16°). Mesmo assim, a personagem está quebrada no jogo. Diagnosticar qual destas é a causa (medir, não assumir):

1. **A pose exportada está errada?** O quadro 2 de `kat.001` é uma pose torcida (a ação é de uma animação, não uma pose neutra em pé)? Comparar a pose de viewport aplicada com o repouso de edição e com uma pose neutra em pé. Se o quadro 2 for torcido, congelar outra pose neutra.
2. **O re-mapeamento dos pais DEF está certo?** 85 ossos DEF foram re-parentados para um ancestral DEF (o mapa de pais do Godot). Verificar se algum osso ficou com pai errado (em especial: coluna, pescoço, cabeça, ombros, braços) — um pai errado torce o corpo inteiro.
3. **A pose de repouso do jogo está torcida?** Os músculos, solas, câmera, massa e colisor da Hibana são **cópias da Burnice, não re-ajustados** (dito no handoff). O corpo físico (Active Body) pode estar segurando ela numa pose torcida porque os ângulos de repouso / as forças são da Burnice (1,79 m) e não da Hibana (1,595 m). Medir os ângulos de repouso da Hibana no jogo (tronco, cabeça, ombros, braços) e comparar com uma pose neutra em pé.
4. **A escala do armature (1,02052) foi aplicada nos ossos e nos vértices?** O handoff diz que foi. Confirmar que não há escala residual torcendo o corpo.

## O que corrigir

- Corrigir a causa encontrada (re-exportar com a pose certa e/ou corrigir o mapa de pais DEF e/ou re-ajustar os ângulos de repouso e as forças dos músculos para a Hibana). Não inventar forma nem mudar a malha.
- Não mudar a Burnice (depreciada) nem a BUBUROSTO.
- Não mudar o desenho da pelve nem o rig (só a pose / o mapeamento / os ajustes).

## Verificação básica apenas

Não rode as suítes de testes; elas são rodadas por aqui.

- `main.tscn` abre com 0 `SCRIPT ERROR`, com a Hibana como padrão.
- Medir e registrar: ângulos de tronco, cabeça, ombros e braços da Hibana em pé na pose `free` (devem ser ~0°, pose neutra em pé, sem torção).
- Empacotar o ZIP candidato via `DynamicInteraction/package_integration.py` a partir de um commit limpo. Registrar commit, tamanho, SHA-256 e contagem de arquivos.
- Documentar em `HIBANA_HANDOFF.md` (adicionar seção): a causa encontrada, o que foi corrigido, e os ângulos medidos antes/depois. Não remover nem alterar o restante da documentação.

## Regras

- **Foque só na Hibana.** Não ajuste a Burnice (ela está depreciada) nem a BUBUROSTO.
- Linguagem neutra no texto e nos commits.
- Não rode as suítes de testes; só a verificação básica acima.
- Commits pequenos, em inglês, no imperativo.
- **Sem push** — o dono decide. Não envie o ZIP ao usuário; deixe para o Muse entregar.
- Se a causa não for nenhuma das listadas, registrar exatamente o que foi medido e por quê, com evidência — não inventar e não contornar.
