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
repo. `SRC`/`PATCH` são parametrizáveis por `BAKE_SRC`/`BAKE_PATCH`
(default = scratch local histórico
`~/workspace/scratch/malha34-2026-12-17/hibana.base.glb` +
`base_92ee802e/patch_posed.json`; o `WT` morto foi removido), mas a
base em si não está versionada. Quem roda o bake depende do scratch
local — não declare o caminho ausente sem conferir
`git ls-tree -r HEAD <caminho>` (sparse-checkout engana).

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

Md5 vigente do GLB da árvore (2026-12-22, ponta `1451fd61`):
`236933674d7ca5a3c6724c37e8f934cf`, 21.859.648 bytes (última
mudança do GLB no 0.0.5il, `5849c47b`).

**Gate de reprodução REPROVADO (2026-12-22, frente D):** dois
rebakes limpos por defaults (`A=0.13`, env vazia, `FACE_FIX etapa
final aplicada` conferido) saíram idênticos entre si
(md5 `4236c74ec1addf5dc82cd371146a45e2`, 21.859.688 bytes) mas
divergem do GLB da árvore (+40 bytes, geometria diferente já no
accessor 126). Ou o GLB da árvore nasceu com env de dose não
registrada, ou a base do scratch mudou depois. **Frente de malha
parada nesse gate**: não force dose pra igualar md5, não edite o
GLB na mão. Próximo passo é achar a env/base que reproduz
`23693367…` ou aceitar um rebake novo como base com folha
completa comparando contra o vigente.

**Sonda NORMAL (2026-12-22):** GLB-sonda com NORMAL das prims
.0–.5 de `Plane.011` negado renderizou diff ≈ 0 contra a base
(8 px na funda, 1 px na retirada) — o rosto roda UNSHADED + cor
por vértice (`_override_skin_hair_albedo`), então rebake de
NORMAL sozinho não muda a folha. Normais em cone/nariz pra
trás/winding do olho/`boca_abre` sem NORMAL são correção de
arquivo e pré-requisito de sombreamento futuro; ataque visual é
material/`COLOR_0` proxy + blush, depois do gate de reprodução.

**Facelab r2 verificado aqui (2026-12-22):** import no Godot 4.7.2
limpo (erro de tangentes/UV do r1 sumiu), `tests.tscn` 20 PASSA mas
1 `SCRIPT ERROR` (`golden["chin"]` lido de `golden["head"]`; 2
critérios não rodaram), driver 0,362 ms/passo medido aqui. Sondas
novas no nosso GLB: UV rosto 99,975% sobreposto e corpo 91,8%
(`Plane.011`/`Plane.017.1`), sem `TANGENT`, `stretch` da
`boca.fonte` em `boca_aberta` p99 7,52x com 47 triângulos dobrados,
`seam` rosto×corpo sem anel compartilhado. Porte na fonte (quando o
gate fechar): boca em anéis com bolsa soldada reescalada ao nosso
selo (abertura dele 54,2 mm interincisal; nosso eixo/raio medidos no
runtime), morphs com NORMAL, olho/socket com winding corrigido,
unwrap único não-espelhado antes de mapa SDF/normal. Até lá, a
contenção runtime na funda (>90 mm) esconde `boca.fonte`+pads e o
fundo escuro/rim leem o selo; retirada mantém a boca da fonte.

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
