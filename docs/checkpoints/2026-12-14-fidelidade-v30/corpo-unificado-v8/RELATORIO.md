# Corpo unificado v8 — sulco cleft + decal material + vale titjob + farpas (scratch, Godot 4.7.2) — RECUPERAÇÃO pós-drain

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Scratch/checkpoint apenas: sem integração, sem commit, sem push, proj-hibana/protegidos intocados, um único GLB (sem paralelos às cegas), OH/OJ/D2 abertos e não presumidos (OH provisório no principal, OJ ao lado), peito GRANDE/forte direção H14/H15 mantida (H16 aguarda Lucas — nada aqui decide H16), bico/pelve externos lendo, canal interno futuro. Corpo, NÃO 0.2; 0.0.10, não fecha 0.1.

## Recuperação pós-drain (auditoria do parcial)

Frente anterior caiu no drain ~14:50Z sem entrega. Inventário: `build_v8.py`+`receita.json` completos, GLB `proj/v8_unificado.glb` 42.635.292 B sha256 `6c57093108ee7574deb0f0aa43e881d0ed3c1491c2656df718b6bb886b658df1` (confere receita, mtime 14:36Z), 49 renders presentes mas INCOERENTES: ass/boner/cum/titjob/diag/oj de 14:25–14:34Z são do GLB anterior ao build final; o re-render do GLB atual morreu no drain em amazon (18/49 no log, preservado em `logs_render_parcial_drain.txt`), `sheets/` vazia, sem RELATORIO/manifesto. Recuperação: NÃO reconstruir (hash confere) — reimport+render completo do zero via `run_godot.sh` (um Godot neste projeto conferido em /proc exe+cmdline+cwd antes; outros Godots de outras frentes intocados, nunca pkill), import exit 0, render exit 0, 0 SCRIPT ERROR nos dois logs, 49 prints todos posteriores ao GLB, folhas refeitas. Erros de quaternion eixo zero em `aux_driver.gd:77` pré-existentes, não SCRIPT ERROR.

## Receita explícita (o que entra, em que ordem — `build_v8.py` sobre v7)

Fonte única: v7 `proj/v7_unificado.glb` sha256 `cb4e9840715ced23364c85b007b6ebae6337f171aa8d07b4d099f0d525b87a8d` (que já compõe v6+sulco v7+cabelo depois13f+bordas+OH/OJ+taper — ver RELATORIO v7). Sobre ela, nesta ordem, sem empilhar GLB de outra frente:

1. **Sulco v8 cleft** — substitui delta `protoV6_sulco` (mesmo nome/peso): centro +26 mm sigma20, domo −16 mm, lateral 10+10 mm, wy 0,72–1,20, shade sigma45 −0,58 nas paredes; máx 25,59 mm. Diagnóstico v7: centro esvaziado (0 verts |x|<0,02) lia linha, não cleft.
2. **Vale central titjob no helper** — campo analítico sobre `helper_domo_titjob` (só peso titjob=1): vale −22 mm z sigma32 centro wy 1,22–1,48 (carve −50 mm virou buraco triangular no esterno, revertido), domo +14 mm z/+10 mm x/−5 mm y, vale material ×0,68, aréola +20 mm x fora/+15 mm y; máx 30,3 mm.
3. **Decal pelve só material** — dessaturado p/ rosa-pele + roughness 0,85 (antes/depois na receita); geometria/posição NÃO reaplicadas (distância à pele base med 29–37 mm medida, resíduo declarado).
4. **Farpas** — despike `hair.back` arestas >45 mm, 2 iter cap 6 mm/iter (383+76 verts, máx 12 mm); alphaCutoff mecha13 0,4→0,55 em 6 materiais.
5. **Cleft leitura por split de material** — `body.011` parede interna |x|<40 mm núcleo pele ×0,62, |x|<65 mm banda ×0,82, rest y 0,98–1,20 z<−30 mm (284/117/48 faces); COLOR_0 ignorado no Godot (pixel centro v7=v8 provou), por isso material, não vertex color.
6. **Hide normativo** — só `dress_001*`+`panties_001*` (probe: 13–14 ocultos), nunca `body_010*`; DIAG com `body_010*` oculto (23–24) separado/rotulado, D2 não decidida.

## Veredito (olho nas 5 folhas, 8 poses + close rosto)

**Checkpoint comparável entregue, não fecha 0.1.** Frontal das 8 poses próxima do v7, rosto legível/olhos ciano sem regressão (close base conferido), titjob OH/OJ braços/mãos presentes ao lado do corpo. Avanços v8 no olho: vale central separa os domos no torso titjob (v7 fundido) e aréola/bico rosa lê; decal menos saturado. Persistem, honestos: sulco da base ainda covinha/linha fina no rearwide — NÃO lê cleft fundo vs V30 f_077; decal ainda lê peça rosa colada no ass/ride rear (material sozinho não resolve distância 29–37 mm); peito titjob ainda pequeno vs V30 f_083 (domos grandes do vídeo não alcançados — direção grande/forte H14/H15 é o alvo, H16 pendente); aréola lê disco rosa grande; mãos cruzadas sob a peça; casaco `body_010*` domina o normativo (D2 pendente, DIAG mostra corpo mais limpo mas não é normativo); farpas laterais do cabelo persistem nas inclinadas (amazon profile) e fio branco atrás no DIAG profile; perfil base DIAG peito pequeno/pontudo. Lucas/PC/S25 portão final.

Equivalência V30: base/cum sem equivalente direto; boner sem equivalente direto (f_020 só ref.); ride f_020 aprox. enquadramento diferente; blow f_040 close rosto aprox., corpo sem equiv.; amazon/ass f_077 aprox. enquadramento diferente; titjob f_083/f_080 parcial forte (close torso).

## Métricas (`metricas.json`, portão `max_local`)

`max_local` imagem mede mudança entre renders, não fidelidade ao V30 (gate 0,30 só referência; mudança intencional concentrada não é PASS): v8×v7 base front 0,2047, base rearwide 0,1275, ass rear 0,3875, amazon front 0,2884, titjob front 0,3824, titjob torso OH 0,5333, ride face 0,4467; DIAG titjob torso 0,2506, DIAG base rearwide 0,1275; normativo×DIAG base front 0,6805/profile 0,7028 (domínio do casaco quantificado, não PASS).

## Resíduo / próximo passo

1. **OH/OJ e D2** — decisão do Lucas, lado a lado nas folhas; **H16** aguarda Lucas.
2. Sulco cleft ainda não lê fundo; decal precisa refit geométrico (frente própria), material esgotou; peito titjob volume vs V30; farpas inclinadas.
3. Aprendizado: parcial pós-drain tinha 49/49 prints e mesmo assim estava incoerente (mistura de dois GLBs) — conferir mtime render × GLB antes de montar folha; hash da receita conferindo economizou rebuild, mas print presente ≠ print do GLB atual.

## Manifesto

`manifesto_sha256.txt` — sha256 integrais de GLB, scripts, receita, métricas, folhas e renders. Reproduz: `python3 build_v8.py && ./run_godot.sh && python3 make_sheets.py` (recuperação usou import+render+folhas, build não refeito).
