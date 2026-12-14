# Barriga/umbigo v10 — fechamento mecânico v9 + receita unificado/pelve/círculo (Hibana 0.0.10, NÃO 0.2, dose/D2 NÃO decididas)

Scratch `~/workspace/scratch/barriga-umbigo-v10-2026-12-14/`, kit v3
(`gerar_frente_v3.py`, `--validar --estrito` ok antes e depois de editar as etapas
reais), biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14` (sem cópia/fork).
Sem integração/commit/push/fetch/clone; nenhum GLB vivo empilhado; **nenhum render
novo** (folha v9 existente olhada; Godot não foi necessário). Peito H16 perfeito não
iterado (disp 0,0 mm), bico tL fora, vestido ok; prioridades perna/braços/mãos/rosto/
círculo não tocadas por esta frente.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Reconciliação e fechamento da v9 (somente leitura primeiro)

`plan`/`status` (somente leitura) na v9: etapas 01–05 `skip (hash confere)`, 06_relatorio
manual sem registro — resíduo puramente mecânico, conteúdo já fechado. Hashes citados
conferidos integrais em disco: RELATORIO
`9c2993c28bbf7b5491eafdddcc3e7616abe8a3f6dfcc21a356cd859b4ba4f324`, folha decisão
`7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510`, zoom material
`cb0dddb76dc069c157958e63e402cb549c23c17ecb85edabb34a4b742590a4a2`, 8 poses
`e0b713a16b1a67e21599fdfa768c9496a801651d4b3c50a9d211372a1f5364b8`, checkpoint pré-fechamento
`8d07cd2e1fb347f12957f36ad8e625f7644dab0344157a95c9aeea0c40d9172c`, receita
`581e94e67f31504f326d39c4609565925e16978a1faf55418118f54c424472ba`.
`--validar --estrito` na v9 recusa o BRIEF legado (nasceu pré-kit v3) — esperado,
somente leitura, nada reescrito.

Como o checkpoint permitia sem edição à mão, o fechamento foi mecânico:
`finalizar.py` (177 arquivos, 0 divergentes na geração; metricas
`6504d8c6a32bdc77a9a709d5fd2cbc67705de1ed0383d8cf91aed92ac9ea14c1`, manifesto
`f58c09ff77ddb379121515bdcbddaba6a0b0ee3b5b43bc2d1cd4ee24d815d338`) →
`mark 06_relatorio` (após olhar decisão+zoom) → `run` no-op. Plano final v9:
`[concluida] DONE e todas as saídas conferem`, 6/6 skip por hash; DONE =
`58a7036238dfce2a4d7d3e344934272072d753f4ef971a8e25f01def1636c881` =
sha256 do checkpoint pós-mark. Única divergência pós-mark no manifesto v9 (177
arquivos): o próprio `checkpoint.json`, hasheado antes do mark — esperado, não é
corrupção; o manifesto v10 exclui checkpoint/eventos/DONE por isso.

## Estado reconferido (zM) e receita

zM intermediária: déficit de corda **1,3 mm**, pinça vs costela **+0,6 mm** (cintura
ainda mais estreita que a costela, sem cintura larga/hourglass), mínimo local +0,7 mm,
umbigo intermediário (fenda vertical pequena/clara), **BLEND eliminado** — OPAQUE
candidato, `max_local` entre materiais **≤0,0045** (24 pares, gate 0,30; máx geral
0,2282 zE×zM belly), domo/H16 disp **0,0 mm**, pelve y<0,99 disp **0,0 mm**, gap
patch máx −0,939 mm (0 positivos). Hide normativo somente
`dress_001*`+`panties_001*` (probe zMmask: 0 `body_010` ocultos); DIAG com
`body_010` oculto separado e rotulado. **Círculo preto ausente nesta base** (uB/zM) —
objeto da base cage+squeeze, frente própria; ao unificar, conferir se sobrevive na
base unificada antes de qualquer correção, sem empilhar.

`receita_unificado_pelve_circulo.json`
(`5f6d640631e0e15362199c5cd9d0a28319ae3369fd54bac44756a6546b66c505`): campo/patch v9
embutidos por cópia hash, guardas invioláveis e listas re-medíveis para
unificado/pelve/círculo — re-medir arco/corda/pinça/disp/gap/`max_local`/px do
umbigo na base unificada, nunca transplantar números zM. Dose zD×zM×zE e D2 seguem
decisão do Lucas; nenhuma dose presumida.

## Arquivos v10 (sha256 integrais pré-manifesto)

- `BRIEF.json` `b87c32ace1067a3fbacfdec1b46637982862f32734d66fd4348a27ff18dd30f7`
- `front.json` `b823f6788f54e47be95c005c30d11939fa2ad3da26a00351dc4a288741849501`
- `out/fontes.json` `14fd226d452a2888500fab93b2199fdaacee1c1250f1549dbb25cc06733e2721`
- `out/verificacao_v9.json` `12f34a7d411ca4252d8141e338c75152f92ec956daac4ab264c698630c176dc1`
- `out/julgamento.md` `63f6e41bcaa1ff74602df63ca5096b4be3fc59845e809b01c9fb4ae5c80a1df8`
- `receita_unificado_pelve_circulo.json` `5f6d640631e0e15362199c5cd9d0a28319ae3369fd54bac44756a6546b66c505`
- `scripts/passo_fontes.py` `df301b088d1d13975b4b3f8c4ea18fbbd2ebee7c5ff1d99e2a44dc3d5c72c712`
- `scripts/gerar_receita.py` `57de862aa69902a30c22722293afff576d06ab1ab0271df1dc09ff599c4dbfc6`
- `scripts/finalizar_v10.py` `5e6c5a17ba70ab4b71634c8a8c26dabf5223b721402e66a3076f7b52710ad1d2`
- `MANIFESTO.json`/`metricas.json`: gerados pela etapa 05 (hashes no checkpoint/DONE).

## Veredito honesto

v9 está **fechada e verificada** (DONE + manifesto, com a divergência única e
explicada do checkpoint pré-mark) e a v10 entrega a receita re-medível sem tocar
geometria, dose ou D2. Isto não fecha 0.1 nem integra nada: dose, D2 e integração
seguem com Lucas/PC/S25 como portão final.

Aprendizado: manifesto que hasheia o próprio `checkpoint.json` nasce divergente após
o `mark` — excluir checkpoint/eventos/DONE do manifesto (DONE já carrega o hash final).
