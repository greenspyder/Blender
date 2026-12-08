# Auditoria de animação dos arquivos amplected — achados parciais

**Status: INTERROMPIDA pelo dono em 2026-12-08 12:56.** A auditoria completa (incluindo o teste de exportação para GLB) não terminou. Este documento registra só o que foi medido até a interrupção. Nada aqui é conclusão final sobre exportabilidade.

**Método:** sondas `bpy` headless (Blender 4.0.2), somente leitura, sem salvar nada nos `.blend`. Scripts e logs brutos em `~/workspace/burnice-work/animation-audit/` (e commitados junto com este documento).

**Por que foi lenta:** os arquivos têm até 572 MB; os loads do Blender sofreram OOM (2 mortes por falta de memória registradas) e o teste de exportação ainda rodava numa cópia de 445 MB quando foi interrompido. A cópia foi removida após a interrupção (o original está em `~/workspace/user/files/blender-models/extracted/` e no LFS do repo).

## Medido: 7 de 8 arquivos

`burnice_burnice.blend` **não foi sondado** (log vazio). Todos os arquivos são 24 fps.

| Arquivo | Armatures | Ações | Drivers | Faixa da cena |
|---|---|---|---|---|
| `burnice_base.blend` | 7 | 50 | 432 | 1–300 |
| `natsuki_base.blend` | 9 | 49 | 432 | 1–300 |
| `burnice_blow.blend` | 11 | 129 | 576 | 540–845 |
| `yuri_backshots.blend` | 9 | 85 | 432 | 30–200 |
| `yuri_backshots_alt.blend` | 12 | 106 | 576 | 30–200 |
| `burnice_ceasar.blend` | 11 | 126 | 576 | 960–1211 |
| `burnice_lucy.blend` | 11 | 119 | 576 | 1300–1553 |

## Achado central: o movimento vive nos controles do Rigify, não nos ossos DEF

Na sonda principal, **nenhuma ação anima ossos DEF diretamente** (`def_bones=0` em todas as ações listadas). As ações principais da personagem (`juri`, quadros 1–242, 2295 fcurves, 23274 keypoints, 229 ossos; `juri.002`, quadros 1–244, 28203 keypoints) animam só ossos de controle do Rigify. Os ossos DEF são movidos por constraints e drivers (432–576 por arquivo). Consequência: uma exportação direta das ações para GLB **não carregaria o movimento da personagem** — seria preciso assar (bake) o movimento dos controles para os ossos DEF (ou para o esqueleto visual).

Sondas por rig (mais precisas) encontraram **algumas** fcurves DEF nas ações de cena:
- `burnice_blow`, `rig.002`, ação `kat.001`: quadros 0–594 (24,75 s), **1730 fcurves DEF** (2930 keypoints) + 2248 fcurves de controle (69745 keypoints).
- `yuri_backshots`, `rig.001`, ação `rig.001Action`: quadros 2–130 (5,33 s), 40 fcurves DEF (480 keypoints) + 2248 fcurves de controle (27008 keypoints).

Ou seja: há algum dado DEF nas ações de cena, mas o grosso do movimento é controlado. O bake continua sendo o caminho provável.

## Loop: as ações de cena não fecham ciclo

- `burnice_base` (ação ativa): primeiro vs último quadro — max_trans 0,183 m, max_rot 13,97°. Primeiro vs penúltimo quadro — max_trans 0,022 m, max_rot 4,6° (quase fecha se descartar o último quadro).
- `kat.001` (`burnice_blow`): primeiro vs último — max_trans 2,07 m, max_rot 179,85°. Não é loop. Nenhum quadro de retorno limpo (o mais próximo, quadro 12, ainda tem mean_trans 0,27 m).
- `rig.001Action` (`yuri_backshots`): primeiro vs último — max_trans 3,49 m, max_rot 176,02°. Não é loop.

**Leitura provisória:** as animações de cena são sequências lineares, não ciclos. Usá-las como "movimento base" de um híbrido exigiria tocá-las como one-shot ou extrair um ciclo — que não existe limpo nos dados medidos. (A medição de loop dos demais arquivos retornou valores idênticos entre si, 8,15 m / 178,72°, o que indica que a sonda mediu o mesmo rig/ação em todos eles e não é confiável para esses arquivos — não use esses números.)

## Não respondido: exportabilidade para GLB/Godot

**Nenhum GLB foi produzido.** O teste de exportação (`export_test.py`, depois `export_test_light.py`/`export_test_light2.py`) ainda rodava quando a auditoria foi interrompida. Não se sabe, portanto, se as ações sobrevivem à exportação glTF nem como chegam no Godot. Essa é a pergunta que ficou sem resposta.

Também não foram medidos nesta rodada: shape keys animadas, NLA por objeto em detalhe, e o conteúdo de `burnice_burnice.blend`.

## Arquivos desta auditoria

- `audit_animation.py` — sonda principal (ações, armatures, drivers, shape keys, grease pencil, loop).
- `probe_main.py` — sonda por rig/ação (fcurves DEF vs controle, loop, quadro de retorno).
- `export_test.py`, `export_test_light.py`, `export_test_light2.py` — tentativas de exportação GLB (incompletas).
- `find_camera_fcurve.py` — sonda de câmera (não concluída).
- `*.log` — saída bruta das sondas por arquivo.
