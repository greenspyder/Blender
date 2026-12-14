# v27 squeeze tdose suave + canal topo feather (scratch, sem commit/integração, dose/Q18/tdose NÃO decididos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Checkpoint kit v3 desde o nascimento (validar --estrito ok, plan/run; biblioteca
única infra-checkpoint-frentes). Base v26 lida (RELATORIO sha256
`8386d6ca8e4936189497579163375fc0d6be019ff349c4b4de27b2b401c973df`, folha parte1
`680931408dc3396f0e54a475d15c97ee827e0bfa3b9cdac2c22cb88e2b7c503e`, grade
`1eaf210fd15e52adc28cad0746c95c2ab6a83b81fd64cc21d82eadd6d7cf4d61`).
H16 perfeito estacionado, não iterado; cap/bico tL rejeitado não reintroduzido.
Hide só `dress_001*`+`panties_001*` (11 ocultos, applied 931); `body_010*`
visible=true, perfil DIAG rotulado. 44 renders err=0, SCRIPT ERROR 0.
Um Godot neste projeto via /proc, nunca pkill. Incidentes: import morto 137 sob
load 47 (recuperado pelo checkpoint, só etapa render refeita) e sidecar
`maos_bind_v23.json` faltando na cópia (corrigido, re-render limpo).

## Rebase: NÃO aplicada (sem GLB coordenado)
Conferido no disco: corpo-unificado v11 `receita.json` declara squeeze em
`nao_incorporado` (dose/Q18 abertos, rebase H16 pendente); candidato é protoD
sem H16+titjobV; mãos v16 sem relatório (out vazio); braços v6 sem relatório
final (só ref v5). Empilhar seria às cegas. Entrega = protótipo seguro sobre
base explícita cage `5d7bb3dd…a41e62` + `receita_campo_v27.json` re-medível.

## Referências
- Volume/Poisson bulge sob compressão, contato regional feathered:
  https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity
- Squish mútuo com face de contato plana e preservação de volume (máscara
  mantém resto firme): http://superhivemarket.com/products/squishyfx?search_id=50752267
- Decal conformado/fade (v26): https://machin3.io/DECALmachine/docs279/main_tools/

## O que mudou
- Cap tdose suave t06-like: contorno 203/113/131→216/132/147 diluído, centro
  233/158/170, aréola 236/168/176; fades largos (contorno 0,22–0,55, aréola
  0,45–0,78, pele 0,55–1,0; v26 0,34–0,44/0,50–0,62/0,82–1,0 = alvo).
  Geometria/posição/bico intactos.
- Canal topo: feather tanh 80→95mm, udx 7,0→7,5, udz 16→17, udy 6→6,5,
  centro pillow y805→815 sigma 120→130. Sweep (out/sweep_v27.json): ugate
  estreito 24–48 estoura max_local 11,12 (gradiente do gate, não amplitude);
  vencedor D1 9,71 / f0 9,67 / f05 5,47, folga ≥1,0, clipping 0.
- Interface braços v6/mãos v16: nada empilhado; centros indent laterais e
  strip sigma14 mantidos; caroço das mãos dela residual declarado.

## Leitura visual (folha 20 painéis, partes 1/2/3/5 olhadas)
Avanço: cap sem alvo — gradiente rosa difuso com fade p/ pele, perto do V30
f080/f083 (equiv PARCIAL declarado; perfil sem equiv direto). NÃO fecha:
topo do canal ainda em V (fundação/rebase), caroço mãos dela, casaco no
perfil DIAG. Pixdiff v26→v27 close mean 0,27/1,10% >10; aréola 0,66/2,72%;
dose D0→D1 23,98% >10 (legível).

## Veredito
Melhor variante segura dentro do portão: cap alvo resolvido na direção tdose
suave (decisão do Lucas), canal topo mais cheio sem clip/max≤10. Fechamento
total aguarda GLB coordenado + julgamento Lucas/PC/S25. Sem commit/push.

## Aprendizado
1. Gate estreito custa mais max_local que amplitude: feather largo financia.
2. Alvo do cap era contraste+fade curto, não geometria: diluir contorno e
   alargar fade resolve sem tocar forma/posição.
3. Cópia de frente precisa do sidecar JSON junto do GLB (render quebra na mão).
