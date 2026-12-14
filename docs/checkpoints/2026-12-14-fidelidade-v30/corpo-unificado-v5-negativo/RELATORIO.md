# RECUPERAÇÃO corpo unificado v5 — Fidelidade V30 Hibana (scratch, Godot 4.7.2)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Sem commit/push/integração; sem decidir dial nem D2; sem empilhar GLBs paralelos novos; pelve NÃO reaplicada (decal existente só renderizado). Um Godot neste projeto (conferido em /proc antes do render).

## Veredito

**NÃO é entrega e NÃO convergiu.** O parcial v5 anterior (errored) tinha GLBs construídos mas `renders/` e `sheets/` vazios e nenhum relatório — a prova visual nunca existiu. Esta recuperação auditou o parcial, renderizou a prova (56 prints, exit 0, 0 SCRIPT ERROR) e olhou as folhas. No olho, os quatro defeitos nomeados persistem neste corpo: **nádega massa única** (sulco não lê nem com dial 1,3), **cap chapado** (disco rosa na base; enterrado/fragmentado na titjob), **farpas de cabelo** (amazon/ride/boner e perfil base) e **casaco `body_010*` dominando** (perfil e poses inclinadas leem roupa, não corpo). **O peito aprovado H10/H11/H12 não é este corpo** — aqui o peito é pequeno/pontudo na base e prateleira fundida na titjob; nada do helper-domo H10–H12 está neste GLB (a receita declara helper H5/H6 fora, sem correspondência 0 mm). Não fecha 0.1; Lucas/PC/S25 é o portão final e nem deve ser chamado para este estado como avanço visual.

## Auditoria do parcial (nome completo/birth/hash integral)

Diretório: `~/workspace/scratch/corpo-unificado-v5-2026-12-14/` (birth 2026-12-14 06:14:42 UTC).
Conteúdo ao chegar: `build_v5.py`, `glblib.py`, `make_sheets.py`, `receita.json`, `logs_import.txt`, `proj/` com GLBs importados; `renders/` e `sheets/` vazios; sem RELATORIO/probe/métricas.

| arquivo | birth (UTC) | bytes | sha256 integral |
|---|---|---:|---|
| proj/v5_v20_acheio.glb | 06:15:43 | 22552376 | 570331502c966d7c33a777ca4ad8ae46e301db56520630e057528515784ee5cc |
| proj/v5_v15_amod.glb | 06:15:34 | 22552420 | 90c7d881ba11ade1c8d986e6a6a963681caaa906fc5748f1525292fb28dc0e31 |
| proj/v5_v20_amod.glb | 06:15:39 | 22552412 | c789ce9ca92ec753d539dbf7dbd5156be583ff0c3221c5c137407f7e4b377ee3 |
| proj/v5_v20_acheio_f.glb | 06:15:46 | 23998676 | 77a932c716182772bdb6735ed9b7524e3cded5ec63f01960a90fa16f07132351 |
| proj/v4_v20_acheio.glb | 06:14:42 | 20521960 | fafaa6508e3117b0fa7ded755d736d5db8a5445fe8cc84e6bdad273ae035083d |
| proj/antes.glb (cage) | 06:14:42 | 13653144 | 5d7bb3dd6a8bc3b2be8039f0752f485b3040c244ad47f5b708a1528229a41e62 |

O sha conhecido `57033150…ee5cc` confere integral e é `proj/v5_v20_acheio.glb` (dose barriga ×2,0 + bico A cheio), a mesma fonte do casaco DIAG — não foi presumido de relatório; foi recomputado. Receita (`receita.json`, sha 69cce7c4…01fda6) registra o mesmo sha/bytes para essa variante, flips_total 0, campo 35 prims, body max_disp 26,95 mm. As variantes v15/v20_amod/_f já existiam no parcial; nenhuma variante nova foi criada nesta recuperação.

## O que foi feito nesta recuperação

1. Render da prova com pipeline existente, recortado para a prova exigida (`proj/render_rec.gd`, cópia de `render_v5.gd` sem os jobs de variantes paralelas v15/v20_amod/_f/v4/ga/gc/dial07): v5rec 8 poses (frontal/perfil/rosto + rear/below/rearwide onde há âncora + torso titjob), DIAG separado, dial 1,3 e titI. 56/56 prints, exit 0, 0 SCRIPT ERROR (`logs_render_rec.txt`; erros só ALSA/Vulkan de ambiente e axis-zero do aux_driver).
2. Hide normativo conferido no probe (`probe_godot.json`): só `dress_001*` + `panties_001*` (+ decal de outra pose); `body_010*` visível em todo print normativo. DIAG esconde também `body_010*`, rotulado e separado — D2 não decidida. applied_dict 931 em todas as poses.
3. Folhas lado a lado V30 (`make_sheets_rec.py`, cláusula literal em linha única no topo de cada folha) + `metricas_rec.json` (`max_local` imagem) + `manifesto_sha256.txt` (76 linhas, hashes integrais de GLBs/scripts/receita/probe/métricas/folhas/renders).

Folhas olhadas: `sheets/folha_frontal_8poses_rec.png`, `folha_perfil_rosto_8poses_rec.png`, `folha_pelve_rear_rec.png`, `folha_titjob_rec.png`, `folha_DIAG_separado_rec.png`, `folha_dial_nadega_cap_rec.png` — além dos prints individuais base/amazon/ride/ass/titjob/DIAG/dial13/titI.

Equivalência V30 declarada por pose: base/cum **sem equivalente direto**; boner sem equivalente direto (f_020 só referência); ride f_020 aprox., enquadramento diferente; blow f_040 close de rosto aprox., corpo sem equivalente; amazon/ass f_077 aprox., enquadramento diferente; titjob f_083/f_080 parcial forte (close torso/perfil).

## Leitura visual (olho, não gate)

- **Nádega massa única:** base rearwide e DIAG rearwide mostram uma massa só, sem dois domos nem sulco central legível; ass rear idem (linha fraca no topo). Dial `protoV3_volume` 1,3 quase não muda a leitura (folha_dial) — o campo de sulco existe no morph (receita: butt_groove_z −74,2→−66,9 mm, butt_back_z −123,0→−155,5 mm, max_disp 35,55 mm, flips 0), mas não lê como separação no render. Número de morph ≠ nádega separada.
- **Cap chapado:** base frontal/DIAG: disco rosa saturado (cor cheia [0,90;0,32;0,42], bbox do cap 33,2×30,9×40,0 mm) sobre peito pequeno; titjob torso: cap enterrado, só fragmentos rosa; titI: cap some. Bico definido autorado (bump 7 mm) não lê como bico.
- **Farpas:** amazon (explosão branca nas costas), ride/boner (fios longos soltos), perfil base (farpas verticais junto ao rosto). Cabelo depois8 está no GLB, mas as poses inclinadas continuam espetadas.
- **Casaco domina:** perfil base e ride/amazon/boner/cum leem casaco/capuz, não corpo sem roupa; o corpo só aparece de frente na base/titjob. DIAG (body_010 oculto) mostra o corpo que o normativo esconde — é diagnóstico, não validação. `max_local` normativo×DIAG base front 0,6806 / profile 0,7028 quantifica o domínio, não é PASS/FAIL de fidelidade.
- **Peito/titjob:** base peito pequeno e separado; titjob prateleira fundida, mãos como caroço, pernas abertas lisas. Declarado de novo: não é o peito H10/H11/H12 aprovado.
- **Rosto:** parte boa — legível, olhos ciano, close base limpo.
- **Pelve (não reaplicada):** decal lê em ass rear e base below; em ride rearwide o enquadramento mostra torso/cap, não pelve. Métricas da receita: max_local_v31 4,48/4,50/4,44 mm (base/ass/ride), gap palco med 3,74/1,38/2,71 mm — herdadas, não remedidas nesta recuperação.

## Métricas (`metricas_rec.json`, gate 0,30 só como referência de mudança)

`max_local` imagem mede mudança entre renders, não fidelidade ao V30: dial1,0×1,3 base rearwide 0,2056; ass rear 0,3956; ass rearwide 0,4872; base front 0,0957; normativo×DIAG front 0,6806, profile 0,7028; v5recG×titI torso 0,6920. Mudança concentrada intencional não é PASS; o julgamento é o olho nas folhas + Lucas.

## Resíduo / próximo passo (para o pacote da manhã)

1. Este corpo v5 **não deve** ser apresentado como avanço nem integrado; serve como prova auditada do estado pós-corte e dos quatro defeitos.
2. Convergência real exige **um** GLB único (não variantes paralelas) que junte: peito helper-domo H10–H12 (aprovado, fora deste GLB), sulco de nádega que leia no render (campo atual insuficiente mesmo a 1,3 — não decidir dial, corrigir o campo/máscara), cap menor/menos saturado com bico legível também na titjob, cabelo sem farpas nas inclinadas e decisão D2 do Lucas sobre `body_010*` (sem ela, o normativo continua lendo casaco). Pelve não reaplicar.
3. Aprendizado: o errored deixou GLB sem render — GLB construído sem print olhado não é progresso; e morph com números bons (groove/back z, flips 0) pode continuar lendo massa única. Render+olhar antes de anunciar, sempre.

## Manifesto

`manifesto_sha256.txt` — 76 hashes sha256 integrais (GLBs, scripts, receita, probe, métricas, 6 folhas, 56 renders). Arquivos desta recuperação: `RELATORIO.md`, `make_sheets_rec.py`, `proj/render_rec.gd`, `logs_render_rec.txt`, `probe_godot.json`, `metricas_rec.json`, `manifesto_sha256.txt`, `renders/` (56), `sheets/` (6).
