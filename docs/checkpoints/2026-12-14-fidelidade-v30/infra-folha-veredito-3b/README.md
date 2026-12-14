# infra folha/veredito ID 3b — largura + passe ID real preparado

Scratch, sem integração/commit/push. Baixa prioridade: não compete render
com perna/braços/mãos/rosto. Continua a infra3
(`../infra-folha-veredito-id-2026-12-14/`), sem forkar código dela.

- `RELATORIO.md` — estratificação por largura, limites, aprendizado.
- `RECEITA_PASSE_ID_REAL.md` — sequência conferível do 1º passe de ID
  real em janela exclusiva futura (**não executado**: Godot ocupado).
- `ADOCAO_MANIFESTO.md` + `out/manifesto_exemplo.json` — adoção pelas
  frentes prioritárias copiando snippet, sem tocar no trabalho delas.
- `scripts/conferir_passe_id.py --cor v.png --id v.id.png
  [--espera-regioes 3,4,5]` — confere passe real offline (0..12, IoU
  silhueta, regiões, centroides E/D).
- `scripts/validar_manifesto_estrito.py manifesto.json` — normativo
  infra3 + motivo do sem-equivalente + célula com ID + hide exato.

Retomar (checkpoint desde o nascimento, biblioteca única):
`export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`
`python3 -m checkpoint_frentes plan .` (só leitura) / `run .` (retoma;
hash confere ou refaz). Nunca editar `checkpoint.json`/`DONE` à mão.
