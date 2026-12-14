# Costura nádegas v18 — fairing 3D do tuck + feather lateral + notch (scratch, sem commit/push/integração)

Frente Fidelidade V30 / Corpo Redondo, Godot 4.7.2, versão **0.0.10**
(não 0.1/0.2; baixa prioridade de render, `nice -n 10`, 1 rodada
build/render + folha refeita). Scratch
`~/workspace/scratch/nadegas-costura-v18-2026-12-14/` nascido pelo
gerador checkpoint v3 (`--nome nadegas-costura-v18-2026-12-14 --tipo
corpo`, `--validar --estrito` ok, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
plan/run/mark, nunca editar checkpoint/DONE à mão). `game18/` cópia
do `game17` (1229 arquivos), `.scn` do `hibana.glb` mais novo que o
GLB, sem reimport; um Godot no projeto via `/proc` cwd. Base v17
verificada por hash (`scripts/passo_fontes.py`): RELATORIO
`0293a5c6117e5211f129c8d2a41087489c91351ec30041e5ff2e955abd515321`,
folha `2812c205ea7ca9e9468dab7048e96379fd2c10901e791269a3bc95724cb9a57d`,
stats `1d95afc7d21c2bcc794e717af732ad6c40174b3ec30316d83d4a9860b9e9465e`,
MANIFEST `e8c5f7e48cfc89f4369657ee8fe353fe8cf5974e7950784eab133ba34c1ef25e`,
checkpoint `37db3a54663354c8bee7764a3e4c472c5b7e22183414b66118bb0115453379e3`.
Coordenação nádegas-domo/entradas v1, pelve v16 e
pelve/panties/peça/unificado **por receita/hash, sem duplicar/
empilhar**; H16/tL/vestido/protegidos intocados; nada
integrado/commitado/pushado, dose não decidida (sweep d40/d55/d70).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

V30 f077 na folha **sem equivalente direto de enquadramento** (rótulo
na célula); nada homologado no aparelho. Hide normativo somente
`dress_001*`+`panties_001*`: logs ass/ride v18
`hidden=["dress_001"] hide_counts={"dress_001*":1,"panties_001*":0,"body_010*":0}`,
renders DONE, 0 SCRIPT ERROR. **`panties_001*` ausente na cena
(probe = 0)** — declarado. DIAG separado (`body_010` oculto, close+
perfil rotulados) só diagnóstico/leitura sem casaco.

## Método v18 (`canal_v18.py`; bn/delta/domos exatos v16)

Base geométrica v16 + método v17 (tuck apron/core atrás da saia
margem 2,5mm em `base_offsets`, lift saia +1,1mm), com:

1. **Fairing 3D ARAP-lite do campo tuck** (Gauss-Newton, 101–120
   verts variáveis, 317–370 arestas): resíduo
   `(l_aberto−l_base)/l_base_ref` por aresta do patch (peso extra nas
   arestas de razão alta), piso de tuck por vértice (poke não
   reabre), penalidades poke/clearance por vértice (não piorar o
   v17), regularização/suavidade, disp=0 em domos/sulco
   (y≥96 ou |x|≥62). Disp xy máx 8,0mm.
   Diagnóstico que levou aqui: fairing escalar (slope/feather/
   allowed maior) e repartir tuck base/delta **pioram** `max_local`
   (0,47–1,14) — o gradiente em z estica a base e encolhe o aberto
   em sentidos opostos nas arestas da parede (pior aresta v17:
   tuck 5,6→0 numa aresta y86→93).
2. **Feather lateral**: extensão 5 colunas/lado (x=±118..154,
   150 verts, 278 tris), feather de profundidade entre colunas,
   linha superior +5,2mm (vértice restaurado y77,7 acima da grade),
   margem de cobertura 3,2mm, shade 0,88→1,0 na borda; nenhum
   restaurado removido.
3. **Notch**: fileira nova abaixo da borda inferior da saia no
   centro (15 verts x−42..42, y7, sobre o shell + feather), 28 tris.
Ride = spec v16 intacta. Driver contínuo só depois, como desenho
medido — não nesta frente.

## Números (`out/stats_v18.json`)

| D | `max_local` patch/parede (v17 → v16) | poke residual (v17) | clearance eixo saia / tuck | interpen. eixo |
|---|---|---|---|---|
| 40 | **0,352**/0,291 (0,560/0,560 → 0,352/0,278) | 0,55mm (1,65) | +1,00 / −1,53 | 1,53 |
| 55 | **0,259/0,259** (0,449/0,449 → 0,259/0,259) | 1,93mm (1,93) | +0,92 / +2,99 | 0,0 |
| 70 | **0,290/0,236** (0,298/0,296 → 0,290/0,236) | −0,26mm (−0,27) | +0,91 / +3,54 | 0,0 |

**Portão `max_local` patch recuperado = v16 nos 3 D** (parede d40
0,291 ainda acima do v16 0,278; d55/d70 = v16). Gap 1,185×D
intocado; p95 estável (0,220–0,222); domos/sulco disp 0,0mm, bn e
delta exatos v16. Lateral: centroide 8/8 (mín +0,03mm), por vértice
mín −0,07..−0,27mm (quase coberto, não fechado). Clearance cilindro
**recomputado como proxy posado da definição v13** (eixo zfloor+D/2,
core |x|≤rim+2, |y−105|<45): −1,53/−3,24/−5,37 vs mesma fórmula no
v16 −7,65/−4,55/−0,26 — **limite declarado**: sem o `w_feather`
material do v13 a seleção não é a mesma e o proxy não é comparável
ao `clearance_cilindro_mm` herdado; d70 piora no proxy, sinal a
investigar, não prova de interpenetração (clearance ao eixo do
tuck d70 = +3,54). Ass diff média vs v17: close 2,11, costas 0,86.
Ride spec idêntica v16 (sha256
`41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c`),
close/costas diff média **0,0**.

## Leitura visual (folha `sheets/folha_costura_v18.png`, olhada)

- **Ass: avanço numérico real, NÃO fecha.** Slabs continuam ausentes,
  piso dobra contínua sem buraco, domos/sulco/perfil/blend0
  preservados; notch reduziu (ponta → 2 pontinhas). Mas: (a)
  diamantes/outline laterais persistem (direito claro, esquerdo
  menor); (b) segmentos de outline novos no topo do piso (fairing
  xy); (c) facetas/especular dos domos vs V30 f077 (sem equivalente).
- **Ride: preservada exata** (diff 0,0). Rosto sem regressão visível.
- **Veredito v18: fairing 3D recuperou o portão `max_local` sem
  reabrir slab/poke e com ride diff0/domos/bn/delta exatos — mas o
  visual não fecha (diamantes, notch residual, outline novo). Não
  integrar.** Próxima alavanca: outline (apron/restaurados — shade/
  normal ou remoção seletiva), teto xy do fairing × outline, facetas
  dos domos; depois driver contínuo. Decisão pendente: dose/forma e
  julgamento Lucas/PC/S25 (portão final).

## Artefatos

Manifesto em `MANIFEST.sha256` (verificável com `sha256sum -c`,
exclui `game18/` cópia e caches). Reproduz: `python3 -u canal_v18.py`;
renders `./run_godot.sh`; folha `python3 folha_v18.py` sha256
`b3752a6c951d16c8ebb0a5ed21c2a2d9057ac5d382bf190c8e3269063f0725ee`.
Stats sha256
`bc98864d0cee20e228ad84d9690eff464c1542caca4a8d2242f42cc35271de88`;
spec ass d55 sha256
`f9a9751b3cceb6da35e1753aaf0ba4ed229f510a2006302f216f7edd49e2b801`.
Checkpoint: BRIEF/front validados estrito, plan/run/mark registrados
(retomada por hash provada na folha refeita).

## Aprendizado

1. `max_local` do tuck não é problema de suavidade escalar: o mesmo
   gradiente z estica a base e encolhe o aberto; só deslocamento 3D
   otimizado nas arestas (ARAP-lite) recupera o portão sem reabrir
   poke — e o piso/penalidades por vértice são o que impede o
   otimizador de trocar poke por razão de aresta.
2. Cobertura lateral por centroide (8/8) escondia vértice a −1,4mm;
   cobertura tem de ser por vértice e incluir a linha acima da grade
   (vértice y77,7 fora do domínio da extensão v17).
3. Notch era shell original abaixo da borda da saia (não restaurado):
   fileira de cobertura reduz, mas outline da borda nova limita —
   cobertura ≠ apagar outline, de novo.
4. Clearance cilindro v13 não é recomputável fiel sem o campo
   material `w_feather`; proxy posado serve como sinal relativo
   mesma-fórmula, não como número absoluto.
