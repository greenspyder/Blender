# Implementação 3b (registro)

- `scripts/passo_largura.py`: estratificação por largura 2×EDTmax da
  calibração infra3, foot_px reconferido, retomável, nice 19.
- `scripts/conferir_passe_id.py`: conferidor do passe de ID real
  (x16/cru/auto, 0..12, IoU silhueta, regiões esperadas, centroides E/D).
- `scripts/validar_manifesto_estrito.py`: validação estrita sobre o
  validador infra3 sem forkar (motivo, célula com ID, hide exato).
- `RECEITA_PASSE_ID_REAL.md` + `ADOCAO_MANIFESTO.md` +
  `out/manifesto_exemplo.json`: passe real em janela futura e adoção
  pelas frentes prioritárias sem tocar no trabalho delas.
- Render real NÃO executado: Godot ocupado por frentes prioritárias.
