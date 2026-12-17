# RELATORIO NOITE R8 — succao do fio de saliva

Nota de recuperacao: a tarefa do GLM foi abortada por outro cliente duas vezes no meio (medicao e folha ja gerados; relatorio nao). A conclusao foi refeita pelo planejador: sonda regenerada antes/depois (stash), cruzamentos e logs de teste conferidos, folha lida. Custo Cline: nao exibido. Nada foi enviado ao Claude.

## 1. Refs e guias lidos
- AGENTS.md, GUIDELINE.md, VALIDATION.md, CHECKPOINT.md (regras do repo).
- docs/phase-2-2/malha-limpa/cline-glm-blow/CONTINUACAO_NOITE.md (fila, item saliva).
- AUDITORIA_01_CONTEXT_O.md sec. 4 item 4.
- RELATORIO_CAMADA2_BLOW_ESSENCIA.md (saliva GAP7: brilho/fio/gota).
- RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md (saliva sem regressao).
- RELATORIO_NOITE_R7_LINGUA.md (nao regredir lingua/selo).
- Refs de saliva: docs/phase-2-2/reference_frames/blow_novas/README.md, folha_5edcd3fc.jpg (t4.4s brilho molhado), folha_d9988248.jpg (t2.8s/t3.4s fio/gota na retirada) e frames individuais.
- Skills do Muse: nao existem no repo/Codespace (declarado; nao inventado). Usados apenas guias versionados.

## 2. Mudanca (1 arquivo: pose_stage.gd, +36/-6)
O fio de saliva (chin_len) ganha termos de retirada/snap (wet_exit/snap): na retirada o fio estica mais, rompe e afina em t95, a gota desce mais e o brilho da haste aumenta. Sem tocar selo, lingua, garganta, canal vaginal, H16, malha/fonte; peca nao encolhida; sem no novo (runtime igual).

## 3. Medidas (sonda medida_r8.gd regenerada pelo planejador; saida em ~/blow-scratch/r8/medida_antes_dir/ e medida_depois_dir/)
Formato: antes -> depois por fase (brilho_haste_mm / fio_labio_mm / fio_queixo_mm / gota_desce_mm / ponte_mm)
- t0.00: 130.0->130.0 / 36.9->36.8 / 46.8->46.7 / 61.2->61.1 / 50.0->50.0
- t0.25: 107.5->107.5 / 26.1->26.0 / 32.2->32.2 / 56.3->56.3 / 35.0->35.0
- t0.45: 85.1->85.1 / 13.8->13.7 / 15.6->15.6 / 50.2->50.2 / 20.1->20.1
- t0.50: 85.0->85.0 / 14.0->13.9 / 15.9->15.8 / 50.3->50.2 / 20.0->20.0
- t0.60: 86.2->90.5 / 15.3->24.1 / 17.6->21.1 / 50.8->59.4 / 20.8->20.8
- t0.75: 107.5->122.0 / 31.0->60.0 / 38.3->49.9 / 60.3->89.0 / 35.0->35.0
- t0.90: 128.8->143.8 / 47.8->73.3 (pico; raio 11.6->10.2) / 60.6->70.8 / 72.7->102.7 / 49.2->49.2
- t0.95: 129.9->144.9 / 49.9->66.2 (rompimento: recolhe do pico e afina, raio 11.6->7.4) / 63.4->69.9 / 74.3->104.9 / 49.9->49.9
- Ritmo: 1.1 -> 1.1 Hz (inalterado).
Leitura: fases t0.00-t0.50 identicas (diferencas <=0.3mm); ganho concentrado na retirada (t0.60 em diante), como nas refs.

## 4. Guardas (clipping triangulo x triangulo)
diff cross_antes.txt x cross_depois_par.txt: identico exceto t50 skin_face_003 verts 73->74 (mesma contagem 182 e pior 13.8mm; ruido de bin). Labios na funda 0/0 preservados (R6). Profundidade/lateral/canal inalterados.

## 5. Testes (logs no scratch, rodados pela tarefa abortada e conferidos pelo planejador)
- blow_grossa_xray_test: FAILURES 0
- internal_anatomy_test: PASS
- v4_contact_limit_test: PASS
- teste_controles_02: PASS
- male_body_toggle_test: PASS
- SCRIPT ERROR: 0 nos 5 logs (grep -c).

## 6. Leitura visual
Folha ~/blow-scratch/r8/folha_r8_antes_depois.png e crops_boca_r8.png lidos pelo planejador: fio/gota/brilho visiveis na retirada; diferenca discreta nos crops, direcao correta; sem regressao de silhueta, rosto, blush ou selo.

## 7. Scratch
/home/codespace/blow-scratch/r8/ (folha, crops, medida_r8.gd, run_medida.sh, medida_antes_dir/, medida_depois_dir/, cross_antes.txt, cross_depois_par.txt, teste_*.log). Folha NAO commitada (prints de entrega sao do Muse depois).

## 8. Residual e proxima fila
- Maos da opening: re-aim em loop proprio (R4 documentou as variantes rejeitadas).
- Calibre do tubo do canal vaginal (33-45mm vs peca 96-110mm): so na fonte/malha, se seguro.
- Desempenho/tick no aparelho: nunca medido.
- Versionar raio-X em imagem e frames b1/81 se existirem no repo.
