# Braços titjob v22 — orientação/rotação da mão (dorso p/ câmera) sobre BE/BF/BG (scratch, sem integração/commit/push)

Produto 0.0.10; 0.1 só prints V30 julgados por Lucas + S25; não 0.2 (grip dele é 0.2); H16 perfeito estacionado, não iterado.
Cláusula literal: "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
Sem roupa verdade: hide normativo `dress_001*`+`panties_001*`; `body_010*` oculto apenas como exceção rotulada (probes: hidden 21, semroupa=1 nos 12). Frontal afastada + close f080 + perfil + gripclose, V30 f080/f083 lado a lado com equivalência PARCIAL declarada (mangas/peitos maiores no vídeo; sem equivalente direto de enquadramento sem roupa).

## Recuperação/checkpoint
Frente errored sem DONE, checkpoint de entrada `131ddada456db5feeb9251349d2a04d79bea7fcf735aae59507af71b01d14caa` (01_fontes+02_finalize fechadas, 03_render aberta sem renders). Retomada na MESMA pasta pela biblioteca única (`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`, `plan .`+`run .`), checkpoint/DONE nunca editados à mão, sem duplicar frente. Único ajuste: espera de Godot em `run_godot_v22.sh` atualizada de nádegas-pose-v22 para nádegas-pose-v23 (+mãos22), um Godot por projeto via /proc exe+cwd, Xvfb, nunca headless, sem pkill. Run de recuperação executou 03_render+04_folha (01/02 puladas por hash) após nádegas23/mãos22 liberarem, sob contenção. 84 renders (12×7), 0 SCRIPT ERROR nos 12 logs. Quota/caches: sem `.godot` copiado de outra frente (import próprio), destino 292M.

## Base v21 verificada (hashes integrais)
- RELATORIO `13dbf1a77220e4eafda23878d6024587765527e168a6d67e0f8e2c5f9d2c1f2d`
- manifesto `36827ff14f596ecc22151497378448eccf835956a5ad8d6876d2babfe86d73c7`
- checkpoint `10eb2025c5d95bb2d18d0c7e727079793ba44c7dfaa5718ffc3fcd60eeec956b`
- folha principal `1c2b6f5816de88cf435193de091b3f816d095a272c0fc92be59c58183a53f9de`
BE/BF/BG (palma1+juntaY0,02+zR-0,005) contato 200/182/188, dentro 1/0/0, max_local 2,937/2,940/2,935, união y 213/207/202mm; frontal indistinguível, close mãos juntas palma larga mas feixe de dedos longos/finos, dorso plano V30 não lê. Controles AY/AZ/BA, BB/BC/BD e BE/BF/BG reproduzidos hash (dicts integrais em metrics_v22.json).

## Interface mãos22
Mãos22 SEM DONE e sem folha na coleta (conferido antes e depois do render) = interface mãos21 fechada rotulada, sem empilhar formaA/B. Sem presumir Q31/comb/saddleW. Grip dele = 0.2.

## Eixo v22 (único) e resultado medido
Orientação/rotação da mão dorso p/ câmera, um sub-eixo por vez na sonda sobre BE (`logs/sonda_v22.txt`/`sonda_v22b.txt`/`sonda_v22c.txt`): roll+ piora, roll-0,15 alarga união, medial derruba contato, tilt fraco, twist não muda direção dos dedos. Dose da sonda aplicada igual às três bases como opções rotuladas separadas BH/BI/BJ sobre BE/BF/BG — **back_delta+0,20 / back_r0,65**, palma=1 fixo (NÃO mais largura de palma).
- Contato: BH204 (BE200), BI185 (BF182), BJ209 (BG188). Dentro: BH1, BI1 (BF0), BJ2 (BG0) — dentro novo pequeno em BI/BJ, declarado.
- `max_local` braço/mão sem morph e com morph iguais: BH2,941 (+0,004 vs BE), BI2,932, BJ2,923 — portão sem cobrança relevante.
- Direção dedos vs vertical L/R: BH62,1/47,7, BI49,5/47,7, BJ44,9/47,7 (controles 68,3/54,4 · 56,2/54,4 · 51,1/54,4) — dedos mais verticais tipo V30. União bbox: BH151,5×215,4, BI152,9×206,9, BJ153,4×201,1mm. Dorso absz L/R: BH0,988/0,984, BI0,963/0,981, BJ0,925/0,981. Palma×peça min 0,49/0,82/0,98mm.
- H16: forma não iterada; disp peito vs taper máx 9,58mm nas três (máscara larga, pele adjacente ao braço seguindo a âncora, mesmo padrão declarado v20/v21) — declarado, não disp 0.
- Dicts BH `84917a28bec94c1cccded37848da6e283c252c8d1f122a03044c5f63b8254f02`, BI `fe12cac6bd5d5caf1d2b2f1b08bbc2a6eca001fc62b43ac8ea38e3bb01614410`, BJ `462924011d5f22943bacec42e582d76693cca4b4e7571f0a50df6e72dfa3232d`; metrics `50d56fa439d9bfaccca873aa2ac7df1db819fd76a8fa20d1f4f71023f4557f66`.

## Julgamento visual (folhas olhadas; detalhe em out/julgamento.md)
Frontal afastada indistinguível entre controles e BH/BI/BJ. No close, dedos mais verticais/agrupados e mão de cima marginalmente mais massa contínua (BI/BJ), mas segue feixe de dedos longos/finos entrelaçados — dorso plano amplo empilhado do V30 NÃO lê. Sem pá, sem regressão em perfil. Aprendizado: orientação melhora número/direção sem produzir o plano de dorso; o limite segue forma dos dedos/pesos e interface mãos, não orientação isolada nem largura de palma. Não é fechamento visual; escolha BE/BF/BG×BH/BI/BJ é de Lucas nos prints + S25.

## Folhas (hashes integrais)
- principal `3ed4ade4f6077bdd78a48b83c34bbc9a61263884dbc5e9f7385d88d50eb001a2` sheets/folha_principal_v22_orientacao_dorso_v30.png
- variantes `babf60be742abc49471818f9eb63df14ccb85b93185b9eac3953d23fb582ccbc` sheets/folha_variantes_v22_bracos.png
- diag grip `03089b38f97c8a688a6185a0315fb8f77caa5d96556399be30fbce52848a53f0` sheets/folha_diag_v22_grip.png

Limites: scratch sem integração/commit/push/0.2; equivalência V30 parcial; mãos22 aberta (interface mãos21); dentro BI1/BJ2; Lucas/PC/S25 portão final.
