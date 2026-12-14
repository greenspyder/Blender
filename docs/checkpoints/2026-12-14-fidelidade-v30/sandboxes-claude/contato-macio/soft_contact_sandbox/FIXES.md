# Correções locais (nenhum script do pacote alterado)

1. `--import` antes da rodada (cache de classes globais). Nenhum erro de parse/API no GDScript.
2. A primeira rodada completa foi morta por reinício da VM durante `joint_IMP_V_T8` (25/25 contato + 13/25 silhueta prontos; log preservado em `run_all_tentativa1_morta_vm.log`). Retomada só do restante com flags do próprio harness: `--joint --topos=T8 --methods=IMP_V,PSD` e `--joint --topos=T4J,T4H` (EXIT=0 nos dois). Total final: 50 CSVs de 3601 linhas.
3. `tools/analyze_godot.py` exige cv2 (ausente): instalado `opencv-python-headless` isolado em `/tmp/cv2pkg` (PYTHONPATH), sem tocar no pacote.
4. O analisador integral estourou 3600 s sob contenção (cache de referência da silhueta: 240 amostras × grade 1550²). Análise dividida: contato pelo código original (`analyze_contact`, sem alteração); silhueta pelo mesmo `sample_metrics`/`verdict` do espelho, calculando as métricas só no 1º ciclo de 10 s e replicando — válido porque as posições se repetem exatamente entre ciclos (verificado: maxabs = 0,0 em todas as 25 corridas; script em `../analyze_joint_fast.py`, checkpoint por corrida).
5. CPU: contenção severa durante tudo (load 10–25, várias frentes/Godots). `step_ms`, `deform_ms` e `amp_loop` gravados são teto contaminado — não reportar como custo GDScript. K1/K2 seguem sem medição válida; precisam de janela exclusiva.
