# Bake da malha fonte (Hibana)

Estado: vigente (2026-12-22, rascunho sobre a ponta `fda54382`).
Dono de: como `DynamicInteraction/game/assets/hibana.glb`
(`res://assets/hibana.glb`) é gerado, o que é durável e o que
não é reproduzível só do repo. Decisão malha×remendo mora em
[`phase-2-2/CRITERIO_MALHA_VS_REMENDO.md`](phase-2-2/CRITERIO_MALHA_VS_REMENDO.md);
regras gerais em [`phase-2-2/GUIA_IA_CODIGO.md`](phase-2-2/GUIA_IA_CODIGO.md).

## Regra dura

Forma durável entra no bake, nunca editando o GLB na mão: rebake apaga
edição manual. Contato (selo, bochecha seguindo a boca, garganta/canal)
é física runtime e nunca congela em forma assada.

## Onde mora

- `docs/phase-2-2/malha-limpa/malha34/bake_rosto_glb.py` (~1.458
  linhas) — bake principal: olho/sobrancelha/nariz/franja/mecha/blush
  como primitivas skinned no GLB, mandíbula/bochecha estreitas na
  fonte, cabelo preto e lábio no material. Relatório de origem:
  `malha34/RELATORIO.md`.
- `docs/phase-2-2/malha-limpa/malha34/fix_face_source_005hf.py`
  (~858 linhas) — etapa final durável (buracos da pele do rosto,
  bico/testa/olhos, cabelo Mint limpo). Roda sozinha no fim do bake;
  sem ela o rebake regenera os defeitos antigos e apaga o ganho.
- `malha34/cabelo_mint_cc0.glb` + `cabelo_mint_cc0_LICENCA.md` —
  cabelo Mint CC0 usado pela etapa final.
- A docstring gigante no topo de `bake_rosto_glb.py` é o histórico de
  doses por rodada (0.0.5gq…hh): leia a cauda antes de mexer num
  default, o valor atual já é o «final moderado» de várias rodadas.

## Como rodar (e o que falta pra ser reproduzível)

```bash
python3 docs/phase-2-2/malha-limpa/malha34/bake_rosto_glb.py <A> <OUT.glb>
# A = estreitamento da mandíbula (final da malha34: 0,13)
```

**Lacuna honesta (2026-12-22):** o bake NÃO é reproduzível só do
repo. `SRC`, `PATCH` e `WT` estão hardcoded no topo do script para
caminhos absolutos de scratch da máquina onde nasceu
(`~/workspace/scratch/malha34-2026-12-17/hibana.base.glb`,
`.../base_92ee802e/patch_posed.json`,
`~/workspace/scratch/olhos16-2026-12-17/wt` — este último já não
existe). Antes de qualquer rodada de malha: versionar a base
(`hibana.base.glb` + `patch_posed.json`) ou parametrizar os três
caminhos por env/argv, e provar o rebake por md5. Até lá, quem roda
o bake depende do scratch local — não declare o caminho ausente sem
conferir `git ls-tree -r HEAD <caminho>` (sparse-checkout engana).

## Env vars: o padrão, não a lista

São 494 ocorrências de `E('NOME', default)` no bake e 80 de
`E("NOME", default)` no fix (conferido na ponta `fda54382`) —
parâmetro de dose por env, default = valor vigente. Não copie a
lista pra cá: ela apodrece. Para achar um parâmetro,
`grep -n "E('NOME" bake_rosto_glb.py` (no fix, aspas duplas) e confira a docstring.

Três regras que mordem:

1. **Etapa final só enxerga `HF_*`.** O bake chama o fix com env
   isolado: só variáveis com prefixo `HF_` (prefixo removido) +
   `ORIG_GLB=SRC` + `PATH`. Env do bake (`MINT_*`, `EYE_*`…) sem
   prefixo **não alcança** o fix — sintonia «que não fez nada»
   costuma ser isso.
2. **`FACE_FIX=0`** desliga a etapa final (sonda: reproduz o estado
   pré-fix). Nunca entregue GLB gerado assim.
3. **`SKIP=nome1,nome2`** pula nós cujo nome contém o trecho
   (sonda de esconder elemento). Só diagnóstico.

## Prova de rebake

Defaults devem reproduzir o GLB por md5, mas o md5 vigente NÃO
está registrado: o `6852a3e8` do `RELATORIO_005HF.md`
(21.823.360 bytes) foi superado — o `RELATORIO_005IK.md` registra
rebake por defaults md5 `58630eae` (estável em 2 bakes) e depois o
0.0.5il mudou o default `MOUTH_OPEN_S` do fix (0,78 → 0,90) e o
GLB (21.859.648 bytes na ponta `fda54382`) sem registrar md5 novo.
Na próxima rodada de malha: rebake sem env, confira
`FACE_FIX etapa final aplicada` na saída, compare md5/tamanho com
o GLB da árvore e registre aqui o md5 vigente — divergiu, pare:
ou a base mudou, ou env vazou, ou a etapa final não rodou.
Atualize este md5 no mesmo commit que mudar default de propósito.

## Depois de trocar o GLB

- Cache `.godot/imported` segura GLB velho byte-idêntico:
  reimporte antes de renderizar/testar, senão a folha julga a malha
  antiga (receita em [`RODAR_E_TESTAR.md`](RODAR_E_TESTAR.md)).
- Folha referência/base/atual no Godot real, zoom no rosto,
  funda+retirada, mesma câmera; rosto intacto primeiro, olho
  visível e grande. Variante feia é rejeitada e revertida.
- Testes mínimos da área no guia; commit pequeno só com ganho
  visual claro ou ganho pago interno, sem regressão.

## O que ainda falta neste documento

- Inventário de morphs/primitivas da fonte (`skin.face.003`,
  `boca.fonte`, `head.002`…) e quem gera cada GLB de `assets/`
  além do `hibana.glb`.
- Base versionada + md5 conferido por rebake limpo (lacuna acima).
