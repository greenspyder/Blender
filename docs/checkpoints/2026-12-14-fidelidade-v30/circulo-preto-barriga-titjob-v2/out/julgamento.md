# Julgamento visual v2 — círculo preto barriga titjob (olhado por mim)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Folha olhada: `sheets/folha_antes_depois_v30.png` + `renders/antes_barriga.png`.
Hide normativo somente `dress_001*`+`panties_001*` (11 ocultos + 3 `pelve_decal_*` de outra pose, probe); `body_010*` (10) só em `diag_sem_body010`, rotulado DIAG. 0 SCRIPT ERROR, import/render exit 0.

## O que confere

- **O círculo preto NÃO lê no candidato unificado v11** (`f18f018a…`, titjob OH, morphs/luzes/peça do render_v11): frontal e zoom de barriga do `antes` (dose 0) e do `antes_material` (sem override) mostram barriga lisa, sem mancha circular; o umbigo lê só como sombra suave pequena no zoom. Zoom barriga, box centrada no umbigo: **0 px escuros em todas as variantes** (antes lum_min 200,1), contra 6438 px no cage da v1.
- Offline explica: o unificado já preencheu a barriga — z central rest em y1,10: cage 89,3 mm → v11 100,1 mm; ângulo da normal da barriga vs +z (mediana/p90): cage 16,4°/27,6° → v11 7,0°/11,3°. O dent largo que sombreava na v1 não existe mais nessa forma.
- Receita re-medida (centro posado (0; 0,415; 0,093), sigma 42/50 mm, gate y<0,50–0,54): efeito pequeno e localizado — `max_local` barriga vs antes: fill10 0,007, fill10+flat0,5 0,019, fill7+flat0,7 0,025, flat0,7 0,023 (gate 0,30; v1 era 0,077–0,126). Metade superior frontal (peito H16) 0,0000–0,0002, perfil 0,000–0,001: peito/pelve/silhueta intactos. Visualmente as variantes são indistinguíveis na folha — não há círculo para matar, e flat só apagaria o umbigo já fraco.
- `diag_ambiente_so` e `diag_sem_body010` (DIAG rotulados) não revelam mancha escondida pelo casaco/luz: sem body_010 a barriga continua lisa.

## O que não confere / limites

- Trio incompleto nos dois na verificação (v11 e barriga v9 sem RELATORIO/folha/MANIFESTO): v11 é **candidato de re-medição declarado**, não fonte fechada; v9 não foi empilhada. Se o GLB que fechar mudar a barriga, re-medir.
- Condições diferem da v1: pose OH (não depoisB), luzes do unificado (não squeeze v26), sem campo squeeze. Se a titjob final usar shader/luz squeeze, conferir o círculo lá antes de descartar a receita — ela fica pronta e medida.
- V30 f_080/f_083 parcial forte, umbigo não visível no frame; zoom de barriga e perfil **sem equivalente direto** no V30, declarado na folha. Perfil normativo com casaco `body_010` visível (D2 aberto).
- Box frontal conta sombra de mãos/peça (794 px antes), não é métrica do círculo; a métrica decisiva é o zoom barriga (0 px).

**Dose NÃO decidida** — decisão exata para Lucas no RELATORIO.md. Nada integrado/commitado/pushado; scratch apenas.
