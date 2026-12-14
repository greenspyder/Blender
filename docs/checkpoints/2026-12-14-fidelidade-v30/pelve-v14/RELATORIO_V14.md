# Pelve v14 — dose intermediária: leitura/below/ass recuperados, halo pálido voltou (scratch, sem integração/commit/push, cap/D2 não decididos)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2); H16 perfeito estacionado, cap/bico tL rejeitado/pré-tL, vestido ok — nada disso tocado; render depois das prioridades perna/braços/mãos/rosto/círculo. Base v13 conferida: RELATORIO_V13 sha256 `11ba9e1465c8b4e9aacae00e9408232c9801934740dbe0dcea40d4a6b8aeb0d7`, folha poses `4cb2bb4620025a94dce80c79d7f2885bb70e8268e642622334ddcf116d22fdc8`, manifesto 101 linhas. Hibana tem desenho externo modelado na pelve (vagina/ânus na superfície); falta leitura plena e canal interno (futuro) — nunca "sem aberturas" sem qualificar. Normativo: hide só `dress_001*`/`panties_001*` (48 logs `hidden=["dress_001"]`, `body_010 normativo visible=true` nos 48), nunca `body_010*` normativo; DIAG `diagv14b` separado/rotulado (1 `DIAG hide body_010`). V30: base sem equivalente direto; ass f_077/ride f_020 aprox. sem mesmo enquadramento; amazon f_070 mesma pose não provada; cum f_092 pelve fora do quadro — declarado nas folhas. Não empilhado: panties/costura/unificado/peça sem receita/re-medição, nada incorporado. Checkpoint kit v3: gerador `gerar_frente_v3.py`, `--validar . --estrito` ok, plan/run (01 gen, 02 render, 03 audit/folha executadas; 05 julgamento manual só após olhar; biblioteca única sem fork; checkpoint/DONE nunca editados à mão).

## O que o v14 mudou (`tools_proto/v14.py` `d108be4f…`, geometrias/solver v11–v13 intactos)
Feather na borda 0,60 (v12 0,38, v13 0,82; ass 0,50 dose menor), saia 4,0 mm (3,5↔4,5), `SKIN_T=SKIN*(0,85,0,845,0,835)` meio caminho v12 (pele crua)↔v13 (0,70/0,69/0,67), saturação meio caminho CORE (0,86,0,37,0,41), VAG (0,70,0,295,0,335), SLIT_DEEP (0,40,0,185,0,225), PALE (0,84,0,47,0,48), dessaturação below 0,19 (ass 0,10; v13 0,38), fade de pontas do below e AO largo do v13 mantidos. Variantes amazon v14b/c/d = geometrias v11b/v11c/v10d, sem combinada presumida.

## Medições v12→v13→v14 (rosa px / contraste de borda, menor=mais fundido)
| pose/vista | rosa | contraste |
|---|---|---|
| amazon b rear/rearlow/below | 4374→4099→4311 / 4268→3771→4196 / 3895→3821→3980 | 43,2→35,4→38,9 / 40,2→30,6→36,1 / 59,5→40,8→45,8 |
| base rearlow/readlow/below | 1187→1095→1199 / 2101→1868→2115 / 2335→2078→2516 | 45,8→37,0→41,0 / 39,4→34,3→36,9 / 70,5→31,1→30,3 |
| ride rearlow/readlow/below | 920→980→940 / 1690→1774→1745 / 2528→2551→2850 | 44,7→30,7→37,3 / 37,3→27,0→33,2 / 67,3→34,2→34,3 |
| ass rear/readlow | 3849→2491→3397 / 5579→2907→4767 | 26,6→18,1→23,2 / 15,9→13,6→17,1 |
| cum rear/below | 4522→4161→4392 / 4056→3909→4153 | 40,9→38,6→40,3 / 57,3→40,6→44,6 |
Saturação do rosa (R−G) intermediária em todas (ex. amazon rear 112,9→90,3→100,6; ass rear 93,0→74,5→83,4). **Halo pálido (halo_pale_px) voltou e passou do v12**: amazon rear 164→3→349, base rearlow 104→0→119, ass rear 665→136→759, cum rear 388→57→462. `max_local`: amazon b/c/d 2,22/2,24/2,21, base 4,30, ride 4,31, ass 4,26 (preservados); **cum 2,72→3,76→3,05** (saia 4,0 recuperou parte, ainda acima do v12). Gap área ~igual (amazon b 4,37→4,47→4,44). Casaco: midwide base/ride 0 px rosa (evidência D2). Loader: 47 `loader v6 OK`, 0 SCRIPT ERROR, teste negativo rejeita trunc4/bind/soma/vc/normal-zero. Motion sintético rotulado SINT na folha diag (não é ciclo). Mtimes: dados v14 17:07–17:11 < renders 17:13–17:40 do mesmo dia (render posterior ao dado/harness, sem reimport presumido).

## Veredito olhado (folhas v14, sem decidir cap/D2/dose)
**Leitura/below/ass recuperados a meio caminho, halo voltou — dose intermediária não é vitória limpa.** (1) Zoom rear amazon/ass: roseta definida com pregas/vinco, sem a mancha difusa do v13, menos chapada que v12; ass dose menor leu perto do v12. (2) Below mantém gradiente nas pontas e coluna orgânica, mais saturada que v13. (3) Moldura bege clara ao redor do rosa no zoom rear — o halo que o v13 tinha matado; `SKIN_T` clareado + feather 0,60 incompleto na borda. (4) Base/ride rearlow seguem dominados pelo casaco; midwide 0 px (D2). Diferença visível jogo×V30 continua ≠0.
**Aprendizado/recomendação (não feita, Lucas julga antes):** a "dose" não é um eixo só — saturação do núcleo (CORE/SLIT_DEEP v14) e fusão de borda (feather alto + `SKIN_T` escuro do v13) são eixos separados; v15 candidata = núcleo v14 + feather 0,70–0,75 + `SKIN_T` perto do v13, ass mantendo dose menor. Não empilhar em panties/costura/unificado/peça sem decisão/re-medição.

## Referências
- Godot BaseMaterial3D `vertex_color_is_srgb`/`vertex_color_use_as_albedo` (cor crua linear sem a flag; flag converte sRGB→linear): https://docs.godotengine.org/en/4.2/classes/class_basematerial3d.html
- Godot Standard Material 3D, Vertex Color (Use as Albedo / Is sRGB): https://docs.godotengine.org/en/4.2/tutorials/3d/standard_material_3d.html
- Feather/fade de borda de decal projetado (aqui opaco cor→pele, sem transparência/sorting): https://vidar.games/posts/projected-mesh-decals/

## Artefatos
Folhas `out/folha_v14_poses_v12_v13_v14_v30.png` (`56281abf…`), `out/folha_v14_amazon_variantes_v30.png` (`11d35d1b…`), `out/folha_v14_poses_leitura_v30.png` (`65826b8e…`), `out/folha_v14_ass_dose_v30.png` (`c327425b…`), `out/folha_v14_diag_e_motion.png` (`6994a6f0…`, DIAG+SINT separados), zooms `out/zoom_*v14*.png`, julgamento `out/julgamento.md`, dados `data/v14*.json`+`data/{metrics_summary,pink_px,slit_px,contour,coat_frac,edge_integration,occlusion,objetivo,motion_audit}_v14.json`, código `tools_proto/{v14,audit_v14,make_folha_v14}.py`, `render_v14.sh` (`7e0afc8d…`), logs `run_v14.log`/`run_v14b.log`/`audit_v14.log`/`folha_v14.log`/`logs_*v14*.log`. Manifesto `MANIFESTO_V14.sha256`; checkpoint kit v3 `BRIEF.json`/`front.json`/`checkpoint.json`/`eventos.jsonl`.
