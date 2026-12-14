# Titjob squeeze v19 — receita bind/juntas reproduzível + polegar alongado/afino + iluminação x− simétrica, doses 0/0,75/1,0 p/ Lucas (2026-12-14, scratch, ROSE 0.0.10)
Sem commit/push/integração/decidir dose; protegidos intocados (cópia scratch do v18, parcial anterior auditado e completado: render interrompido em D0, folha com nomes v18ref errados e energia de luz divergente nas medições — corrigidos); 1 Godot neste projeto por vez (checagem /proc por executável; render completo 39 shots + 4 equiv, Godot 4.7.2, exit 0, 0 SCRIPT ERROR).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
V30 f_083: equivalência PARCIAL — close frontal de peito, mãos DELA empilhadas na peça abaixo dos seios, sem squeeze; squeeze com mãos dele é affordance deliberada, sem frame V30 direto. Folha GRADE 3×10 painéis legíveis (1680×7300, topo olhado): V30 f_083 | v18 D1 (polegar curto/grosso, x− plana) | v19 D1,0/D0,75/D0 + v18/v19 maos + OFF/CONTACT/CICLO f0 cap × v18 f0 + DIAG perfil_close v19 D1 × v18 D1/D0,75/D0 + perfil_baixo_close D1/D0,75 + perfil inteiro/frontal/areola/rosto + EQUIV, sem roupa (hide só `dress_001*`+`panties_001*`, probe hidden=11 nós dress/panties; nunca `body_010*`). Diagnóstico de perfil separado = enquadramento apertado 3/4, casaco residual NÃO escondido — domina a borda direita do quadro. Squeeze deliberado ≠ V-VAL-26; mão dela própria no braço/esqueleto, nunca flutuante; peito aprovado não regrediu (shader/campo byte-idênticos).

## Base declarada (RELATORIO v18 lido integralmente antes)
V18: simetria/oposição resolvidas (erro fingertip 0,26/0,26/0,12mm, espigão/pá sumiram), max_local D0 7,05/D0,75 7,58/D1 9,47 folga1,7 clip0; defeitos atacados: warp CPU scratch sem receita autorável, polegar curto/grosso ponta rombuda, mão x− plana na iluminação, dose p/ Lucas. Contato/indent/AO/cap preservados — shader v19 byte-idêntico ao v18/v17 (`5d807834…c48` nos três). Subdivisão DIAG bakeada midpoint 1 nível 42.029 verts no render, spec bind aresta≤20mm.

## Causa-raiz do polegar rombudo (medida no código v18)
`perp_t = c_t − dir_t·len_t` com `dir_t = c_t/len_t` é **identicamente zero**: a seção do polegar colapsava na linha central antes do inflate, somado a encurta 0,88 + curl 24/36/16 + seção sw1,06/sn0,96 = curto/grosso/rombudo. Não era só parâmetro — era decomposição degenerada.

## O que mudou
1. **Receita bind/juntas reproduzível (não warp solto):** `gerar_receita_v19.py` → `receita_bind_juntas_v19.json` (determinístico, hash idêntico ao regenerar: `60b0e547…a4`). Contém frame da mão (f distal, w pinky−index, n=f×w, mm, origem pulso), juntas de entrada medidas, eixo bind thumb.01→thumb.03 em frame, direção-alvo de oposição, rotação CMC eixo+ângulo (L 10,787°/R 10,890°), juntas-alvo thumb.02/.03 em frame, taper, curl por junta, fan, seção/pad/knuckle, âncora de palma, flip de placement x−, placement/alvos e iluminação. No bind limpo: substituir juntas de entrada pelas autoradas e re-rodar — fórmulas/parâmetros não mudam. Simetria da receita: erro alvo thumb.02 (0,004;0,106;0,015)mm, thumb.03 (0,101;0,263;0,214)mm — resíduo = assimetria das juntas de entrada do `male.glb`, parâmetros idênticos L/R.
2. **Polegar alongado/afino:** decomposição axial/perp sobre o eixo bind, arco CMC p/ dir frame (0,94;−0,18;−0,30·anat), alonga axial 0,98 (v18 0,88), taper perp 0,92→0,62 axial 35–60mm (ponta fina), blend tenar 6–38mm×0,92, curl thumb 20/30/12, seção sw0,94/sn0,90, pad2,1/knuckle2,0mm. Cadeia alvo thumb.03 57,50/57,48mm vs bind 58,65/58,63 (v18 encurtava p/ ~0,88×).
3. **Iluminação simétrica:** key (−35,14) 0,64 com sombra + fills espelhados (−18,±52) 0,32 sem sombra (v18 key yaw+30 0,80 + fill traseiro −140 0,35 deixava x− plana). Ambiente inalterado.
4. Simetria x−, âncora de palma em frame, parâmetros L/R iguais, alvos de palma SQUEEZE (±0,104;0,628;0,210)/CONTACT (±0,110;0,604;0,198), curl cascata/fan/roll/cup v17–v18 intactos.

## Números (medir_v19.py, LBS sem morphs/AUX — declarado; max_local 2 casas)
- **Portões preservados exatos (desvio zero):** doses D0 max**7,05** · **D0,75 7,58 · D1,0 9,47** (≤10 ✓) · folga **1,7mm em todas** · clip 0. **Ciclo cap1,22: f0 9,93/folga2,6/clip0 · meio 8,71/1,7/0 · f05 4,75/3,6/0.** Campo/shader byte-idênticos ⇒ peito aprovado sem regressão por construção.
- **Simetria placement SQUEEZE:** fingertip x+ (0,083401;0,681041;0,181666) vs x− (−0,083708;0,681330;0,181584) — erro Δ|x| 0,31mm, Δy 0,29mm, Δz 0,08mm (v18 0,26/0,26/0,12 — preservada). Pixel mão escura close D1 razão esq/dir 0,961 (v18 0,976; D0,75 0,954); total 65.494 vs 63.132px (polegar mais longo ocupa mais).
- **Iluminação medida (luminância mão marrom):** close razão lum esq/dir 1,036→**0,978**, razão IQR (modelagem) 2,186→**0,833**; maos lum 1,077→**0,997**, IQR 6,3/6,0→14,7/18,0 (as duas mãos ganham modelagem). D0,75 close lum 0,974/IQR 0,822.
- **Equiv shader×CPU:** OFF mean0,384/max1, SQUEEZE mean0,469/max1, 0% >10 (idêntico v18). **Pixel:** D0→D1 diff2,14/4,08% (v18 2,05 — indent/AO legível igual); D0→D0,75 1,66/3,78%; v18D1×v19D1 diff12,43/62,7%>10 = troca global de iluminação declarada, não regressão de geometria/campo. ROI AO razão lateral/borda 0,384 (v18 0,371, ROI contaminada pela silhueta). Perfil diag D0×D1: perfil_close1,76, perfil_baixo1,36. Rosto OFF×SQUEEZE diff0,342/0,429% (v18 0,511 — sem regressão).

## Veredito visual (olhado: folha topo V30/v18/v19 D1/D0,75/D0/maos/OFF, close/maos v19×v18, perfil_close DIAG)
MELHOROU vs v18: **polegar lê mais longo e fino, ponta menos rombuda**, deitado medial sobre o domo inferior nos dois lados, sem espigão; **x− ganhou modelagem** (highlight/sombra nos dedos como a x+, deixou de ser massa plana); simetria/contato/indent/AO/cap intactos, sem clip legível novo, bico acima das pontas, peito idêntico em forma. NÃO está pronto/igual ao V30: o warp CPU continua existindo no scratch — a receita é o caminho autorável, mas o bind limpo ainda precisa autorar CMC/juntas/loops e validar; polegar ainda é dedo de malha masculina escalada (polpa macia do vídeo não provada); perfil DIAG dominado pelo casaco por construção (`body_010*` nunca escondido) e mão lê massa escura no perfil; iluminação nova clareia o conjunto (Lucas pode preferir key mais forte); dose 0,75 vs 1,0 segue p/ Lucas; subdivisão DIAG. Próximo passo único: Lucas julgar polegar+iluminação+dose nos prints/aparelho e autorar no bind conforme receita. Lucas/PC/S25 = portão final.

## Aprendizado
- Perp degenerado (`c − dir·|c|` ≡ 0) colapsava a seção: decompor axial/perp exige eixo de referência independente (eixo bind da cadeia), não a direção do próprio vértice.
- Receita reproduzível = juntas em frame + eixo/ângulo CMC + juntas-alvo + parâmetros, regenerável deterministicamente; warp sem isso não é portável ao bind.
- Iluminação assimétrica lia como assimetria de geometria: fills espelhados equilibraram lum/IQR sem tocar placement.

## Fontes (pesquisa, herdadas v18)
- Oposição = abdução+flexão+rotação medial do 1º metacarpo na CMC em sela — https://fremma.tech/notes/thumb-opposition-mechanics
- Grasp esférico/power grip: polegar oposto como contrapressão — https://fremma.tech/notes/hand-grip
- Oposição como movimento composto helicoidal CMC+MCP+IP — https://encyclopedia.arabpsychology.com/thumb-opposition/

## Hashes
- folha_v19_V30_v18_OFF_CONTACT_SQUEEZE_D0_D075_D1_MAOS_PERFILDIAG_CICLOCAP_grade.png 46ed8e46d4a12906145bcf26927b940dcfdef891ad64ce64e4cb8772ad98af7e
- medicoes.json 5951fe2c095b09a3329eb3ba0b1176c5421fc3ab01e2d302a74017d914e1060f
- rosto_oclusao.json 1295aa504e39e24ea580bdd6529e05e229a3b37974a3b48afb548b94afe367f2
- probe.json 82ac50b0bd62008649aef96d390edc4daea808e04236a750fc3e31f426889a45
- receita_bind_juntas_v19.json 60b0e547131a30250c9771015e5314cf2ba09732b153064c2b0bb8a371633ea4
- gerar_receita_v19.py 7ae8f314937999cfee104140b9120bc347177098a21d7d7bc5ecf36bdb7bf77e
- folha_v19.py 2a04425a3400dd6b8e9e58caa00dc6599ce9a0ce11443a333c6463a9460a5929
- medir_v19.py 205457abc39dd3ac7220a3d55a1766ea556225b1dce413c533bdd310f3abe681
- proj/render_v19.gd 6956c49884f028f28b5bfc90cfd967936441711a4088f60e4eb0f4d0995b0181
- proj/squeeze_v19.gdshader 5d80783490c3b0e904cf7a31371f50da8e538ab3a760888c0d47baf3fac20c48
- proj/equiv_render_v19.gd 9f14802d124bbf7c9b22dc6fad31b00e17c5a596fc16d8f82f8384508105f49f
- renders/v19_SQUEEZE_close.png 9ec49e69852f818f1f0f6807724bac8f92a8ad372f82e1529b661f349fd5dfdf
- renders/v19_SQUEEZE_D075_close.png 88cdb285570ce27073018677899d200feeedadb51cd21df81b1303aaddca2158
- renders/v19_SQUEEZE_D0_close.png 766221582377ff1ca8314b15f469516adb820f0d46a21c7c30da35a403f712cb
- renders/v19_SQUEEZE_maos.png bc94ddf2b3b59606622fec3efcb130214eef03238815247393e13eca56a2b618
- renders/v19_SQUEEZE_perfil_close.png afab4b262c18db27c0fcadce54daffc7948b55d9d20dc5ab95cb90e23ba90454
- renders/v19_CICLO_f0_baixo_close.png 6020fe7bc221d579eccf57d31f48f0eb8ffdc81ecb9d4c1d4f1a10856e75065f
- renders/v19_SQUEEZE_rosto.png e3dc7eee6b26bfd23f373dec655f877e826083f69d312455a86a06da077e3446
- MANIFESTO.sha256 integral de todos os arquivos do scratch (exceto ele mesmo, __pycache__ e proj/.godot)
