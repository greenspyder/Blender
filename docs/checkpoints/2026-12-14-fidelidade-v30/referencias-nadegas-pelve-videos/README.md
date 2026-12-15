# referencias-nadegas-pelve-videos-2026-12-15

Catalogação (scratch ROSE 0.0.10, sem integração/commit/push/0.2) dos dois
vídeos reenviados por Lucas em 2026-12-15 10:16 BRT como alvo
nádegas/pelve. **Veredito: já salvos** — `b1dbcb3e…` é o **V29**
(spec §2.29) e `81209057…` é o **V25** (spec §2.25). Nada novo para
catalogar; o valor é a folha rotulada e o critério visual consolidado.

## Arquivos
- `sheets/folha_referencia_v29_v25.png` — 14 frames rotulados
  (vídeo/timestamp/vista), sha256
  `52870a442f4963f3ec54d63ac421ba73eff0bc5f59ad173bc3774b9b2c92ff1b`.
- `frames/v29_t*.png`, `frames/v25_t*.png` — frames individuais.
- `out/fontes.json` — hashes, ocorrências na spec, reference-frames,
  memória, documentação v67, estado v24/v25 na coleta.
- `out/extracao.json` — metadados/hashes dos frames e da folha.
- `out/analise.md` — análise completa + proposta de adendo Grok.
- `RELATORIO.md` — resumo e hashes. `MANIFESTO.json` — sha256 da frente.

## Reproduzir
```bash
export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14
cd ~/workspace/scratch/referencias-nadegas-pelve-videos-2026-12-15
python3 -m checkpoint_frentes plan .   # leitura, determinístico
python3 -m checkpoint_frentes run .    # hash confere ou refaz
```
Biblioteca única `checkpoint_frentes` (nunca copiar/forkar para a frente);
`checkpoint.json`/`DONE` são do runtime — nunca editar à mão.
