# Costura nádegas v17 — apron recolhido + saia sobre borda + extensão lateral (scratch, sem commit/push/integração)

Frente Fidelidade V30 / Corpo Redondo, Godot 4.7.2, versão **0.0.10**
(não 0.1/0.2; baixa prioridade de render, `nice -n 10`, 2 rodadas).
Scratch `~/workspace/scratch/nadegas-costura-v17-2026-12-14/` nascido
pelo gerador checkpoint v3 (`gerar_frente_v3.py --nome
nadegas-costura-v17-2026-12-14 --tipo corpo --destino ... --raiz
~/workspace/scratch`, `--validar --estrito` ok, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
nunca fork; plan/run/mark, nunca editar checkpoint/DONE/BRIEF/front à
mão após olhar). `game17/` cópia do `game16` (1229 arquivos), `.scn`
do `hibana.glb` 01:10 UTC mais novo que o GLB 00:56 UTC, sem
reimport; render 19:42 UTC mais novo que spec 19:38 UTC; um Godot
no projeto conferido via `/proc` cwd antes de cada render, nunca
`pkill` amplo. Base v16 verificada por hash integral
(`scripts/passo_fontes.py`): RELATORIO
`e2a9556a8c5f74414d8a4995b7765d0574f7217e099c37bbf25897bedd288ffe`,
folha `63aeb527a52ff8fe8947caa1d9274b0e48a8a6affd58212b117973477f5285aa`,
stats `7a817d5a7e1824e3d13215b323377051b081bfe16a2fde957447cc4b7200786a`,
MANIFEST `e9162e7c578f77799c1093fb7fec76e58d14d3d52bca1bffdcb55de1a6256804`,
checkpoint `d8880445d5417de16533b46b019a63af007f9af436ea4da77a6d9e94aec9b1dc`.
Coordenação pelve/panties/peça/unificado **por receita/hash, sem
empilhar**; H16 perfeito não iterado, cap/bico tL rejeitado/vestido
ok preservados; protegidos intocados, nada
integrado/commitado/pushado, dose não decidida (sweep d40/d55/d70).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

V30 f077 na folha **sem equivalente direto de enquadramento** (rótulo
na célula); nada homologado no aparelho. Hide normativo somente
`dress_001*`+`panties_001*`, nunca `body_010*` fora do DIAG rotulado:
logs ass/ride v17
`hidden=["dress_001"] hide_counts={"dress_001*":1,"panties_001*":0,"body_010*":0}`,
renders DONE, 0 SCRIPT ERROR. **`panties_001*` ausente na cena
(probe = 0)** — declarado. DIAG separado (`body_010` oculto, rotulado)
só diagnóstico.

## Método v17 (`canal_v17.py`; bn/delta/domos exatos v16)

1. **Tuck apron/core atrás da saia:** verts core+apron que furavam a
   saia (poke d55 apron máx 15,6mm, core 8,0mm; total com margem
   16,8mm) recolhidos anterior até z ≤ z_saia−2,5mm, feather
   lateral/topo, campo com gradiente limitado no grafo (slope
   2,0mm/aresta, piso no alvo). Deslocamento em `base_offsets`
   (base+aberto juntos: blend0 também coberto; tuck só no delta
   explodia `max_local` p/ 0,96–1,19, rejeitado na rodada offline).
2. **Saia sobre a borda:** lift central +1,1mm posterior (feather
   gaussiano/linhas, zero nas bordas), dentro da margem de
   clearance da saia (2,0mm → 0,91–1,00mm ao eixo).
3. **Extensão lateral sem buraco:** 3 colunas/lado (x=±118/127/136,
   84 verts, 156 tris) costuradas na borda da saia, z sobre
   shell/restaurados (+3,0/+2,6/+1,2mm v17b), shade 0,88→0,97,
   bn/bones copiados da borda; nenhum restaurado removido.
Ride = spec v16 intacta. Driver contínuo só depois, como desenho
medido — não nesta frente.

## Números (`out/stats_v17.json`)

| D | `max_local` patch/parede (v16) | poke residual | clearance eixo saia / tuck | interpen. eixo |
|---|---|---|---|---|
| 40 | 0,560/0,560 (0,352/0,278) | 1,65mm (2 verts) | +1,00 / −2,05 | 2,05 |
| 55 | 0,449/0,449 (0,259/0,259) | 1,93mm (3 verts) | +0,92 / +1,17 | 0,0 |
| 70 | 0,298/0,296 (0,290/0,236) | −0,27mm (0) | +0,91 / +1,70 | 0,0 |

Gap 1,185×D intocado; p95 `max_local` estável (0,220–0,224);
domos/sulco disp 0,0mm, bn e delta exatos v16; tuck 66–85 verts,
máx 13,0–16,3mm; lateral 8/8 restaurados cobertos (mín +0,03mm).
Clearance ao eixo = fórmula v15 `axis_z` (saia/verts recolhidos);
o `clearance_cilindro_mm` do canal (definição v13, parede/material)
segue o valor v16 nos stats e **não foi recomputado** — limite
declarado. Ass diff média vs v16: close 1,56, costas 0,62. Ride
spec idêntica à v11C/v16 (sha256
`41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c`),
close diff média **0,0**.

## Leitura visual (folha `sheets/folha_costura_v17.png`, olhada, 2 rodadas)

- **Ass: avanço real, NÃO fecha.** Slabs/placas centrais sumiram
  (close/DIAG/costas/sweep): piso central lê dobra contínua da
  saia, sem buraco/flap, domos/sulco/perfil/blend0 preservados.
  Mas: (a) diamantes/outline laterais persistem em
  costas/DIAG/blend0 — cobertura não apaga outline de profundidade
  da borda da extensão; (b) notch triangular pequeno no centro
  inferior; (c) facetas angulares na dobra e especular manchado
  dos domos vs V30 f077 (sem equivalente direto).
- **Ride: preservada exata** (diff 0,0). Rosto sem regressão visível.
- **Veredito v17: tuck geométrico fechou o slab que o AO da v16 não
  fechava, com ride diff0 e domos/bn exatos — mas `max_local`
  subiu, d40 segue com interpenetração ao eixo e o outline lateral
  persiste. Não integrar.** Próxima alavanca: suavizar gradiente do
  tuck (ARAP/fairing do campo) p/ recuperar `max_local`, feather de
  profundidade da extensão lateral (ou shell), notch; depois
  driver contínuo. Decisão pendente: dose/forma e julgamento
  Lucas/PC/S25 (portão final).

## Artefatos

Manifesto em `MANIFEST.sha256` (verificável com `sha256sum -c`,
exclui `game17/` cópia e caches). Reproduz: `python3 -u canal_v17.py`;
renders `./run_godot.sh`; folha `python3 folha_v17.py` sha256
`2812c205ea7ca9e9468dab7048e96379fd2c10901e791269a3bc95724cb9a57d`.
Stats sha256
`1d95afc7d21c2bcc794e717af732ad6c40174b3ec30316d83d4a9860b9e9465e`;
spec ass d55 sha256
`257aeeb3372089de400ffc8d90853f56619078f7777b785bc005fb57fa28db27`.
Checkpoint: BRIEF/front validados estrito, plan/run/mark registrados
(2 rodadas build/render/folha; retomada por hash provada).

## Aprendizado

1. Slab era geometria protrudindo: recolher apron/core atrás da
   saia apaga a placa que AO/normal (v16) só casava em tom.
2. Tuck só no delta (aberto) explode `max_local` (0,96–1,19);
   base+aberto juntos preserva blend0 coberto e reduz p/ 0,30–0,56,
   mas o gradiente do campo ainda cobra — fairing do campo é a
   próxima dose, não mais tuck.
3. Extensão lateral cobre o centroide (8/8) sem apagar outline:
   outline é descontinuidade de profundidade na borda nova;
   cobertura ≠ feather de profundidade.
4. Poke residual de topo (y83–85) é transição sulco/saia, não slab:
   métrica de poke precisa de domínio (y ≤ topo da saia, |x|≤48),
   senão dome underside lateral conta como defeito falso.
