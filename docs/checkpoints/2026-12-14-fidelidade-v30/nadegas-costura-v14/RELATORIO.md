# Costura nádegas v14 — dobra inferior restaurada + tom casado (scratch, sem commit/push/integração)

Frente Fidelidade V30 / Corpo Redondo, Godot 4.7.2, versão **0.0.10**
(não 0.1/0.2). Scratch `~/workspace/scratch/nadegas-costura-v14-2026-12-14/`
nascido pelo gerador checkpoint v3 (`gerar_frente_v3.py`, validação
estrita ok, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
plan/run). `game14/` cópia do `game13`, `.scn` do `hibana.glb` 01:10 UTC
mais novo que o GLB 00:56 UTC, sem reimport; um Godot no projeto
conferido via `/proc` cwd antes de cada render, nunca pkill amplo.
Base v13 fechada por hash (`scripts/passo_fontes.py`): RELATORIO
`985c7686…`, folha `87c298c1…`, stats `9c8147a8…`, spec ass d55
`056794f5…`, spec ride d55 `41b043a7…`, `hibana.glb` `4d43f071…`.
Coordenação pelve/panties/peça/unificado **por receita/hash, sem
empilhar**: nenhuma saída de frente viva entrou; H16/tL pré/vestido
preservados (não tocados). `proj-hibana`/protegidos intocados, nada
integrado/commitado/pushado, dose não decidida (sweep d40/d55/d70).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

V30 f077 na folha **sem equivalente direto de enquadramento** (rótulo
na célula); nada homologado no aparelho. Hide normativo somente
`dress_001*`+`panties_001*`, nunca `body_010*` fora do DIAG rotulado
separado: logs ass/ride v14
`hidden=["dress_001"] hide_counts={"dress_001*":1,"panties_001*":0,"body_010*":0}`,
renders exit 0 DONE, 0 SCRIPT ERROR. **`panties_001*` ausente na cena
(probe = 0)** — declarado, não é falha de hide. DIAG separado
(patch magenta + sem lineart + `body_010` oculto, rotulado em
`renders_diag/`) só para identificar patch × dobra restaurada.

## Diagnóstico que mudou a alavanca (medido)

O flap v13 não era o avental do patch: era o **buraco inferior
central** — tris originais removidos no corte v11 (1200 removidos no
total) + flap v13 expunham a superfície interna plana; a borda
inferior do patch (y≈66mm no centro, frame DEF-spine posado) não
alcançava o shell mantido (y≈10–50). DIAG magenta confirma: patch
termina acima, abaixo era buraco/interior. Tom: shade v13 tinha
degrau 0,78 (patch) × 1,0 (corpo) na costura inteira; material
`skin.001` sem textura (baseColor linear 0,704/0,467/0,306, roughness
0,72, specular 0,8) — a mancha é normal/especular, não textura/UV.

Referências (pesquisa antes de construir): dobra glútea como fold
crucial e loops na dobra (Reallusion CC Body Topology Guide,
https://wiki.reallusion.com/Content_Dev:CC_Body_Topology_Guide);
vertex color como albedo multiplica cor/textura no Godot e a flag
sRGB decide a leitura (https://docs.godotengine.org/en/3.6/tutorials/3d/spatial_material.html);
suavização laplaciana/cotangente de normais sem atravessar vinco
(implicit fairing, https://algorithm.tamnd.com/implicit-fairing/).

## Método v14 (`canal_v14.py`; geometria do patch = v13 intacta)

1. **Domínio/topologia inferior até a dobra:** restaurar os tris
   originais do corpo na dobra inferior (y<82, |x|<130, z>30),
   exceto interior do cilindro do canal (entrada da peça livre;
   0 vértices restaurados dentro do cilindro), região dos domos
   y≥82 (oclusores v13 mantidos) e tris em frente ao patch acima da
   sua borda inferior. Sem avental exposto: quem fecha a dobra é a
   topologia própria do corpo.
2. **Tom/material casado:** shade com feather por distância à borda
   — 1,0 exato na costura (desvio máx 0,0), interior 0,85, sulco
   −0,46 gaussiano, parede/AO da dobra; mesmo material e mesma vertex
   color do corpo no harness.
3. **Normais:** suavização laplaciana bilateral das normais posadas
   (não atravessa o vinco; ângulo med 2,2°/p95 7,0°) → rest via Aᵀ.
4. **Driver de pose** (`driver_v14.py`, protótipo não integrado):
   gating por pose (ass→spec v14, ride→v11C, outra pose→sem
   corretivo), blend por engajamento, D saturado no sweep provado
   40–70 sem extrapolar. Blend contínuo por osso exige dumps por
   pose e prova visual intermediária — futuro, não presumido.

Rodadas rejeitadas com números: shade interior 1,0 (patch pálido vs
coxas tan) e 0,90 (ainda pálido); normais 14×0,38 sem bilateral
(p95 38° — vinco lavado); restaurar sem excluir vértices do cilindro
(15 vértices dentro — risco de clipping da peça).

## Números (`out/stats_v14.json`; patch inalterado ⇒ gates = v13)

| D | `max_local` patch/parede | gap | clearance | interpen. | restaurados dobra | shade borda |
|---|---|---|---|---|---|---|
| 40 | 0,352 / 0,278 | 1,185×D | +0,21 | 0,0 | 357 tris | desvio 0,0 |
| 55 | 0,259 / 0,259 | 1,185×D | +0,20 | 0,0 | 337 tris | desvio 0,0 |
| 70 | 0,290 / 0,236 | 1,185×D | +0,24 | 0,0 | 334 tris | desvio 0,0 |

Domos/sulco posados = v13 (picos 201,6/203,8/205,7; sulco
140,5/148,4/162,4). Ride spec idêntica à v11C (sha256
`41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c`);
close diff média **0,0** vs v11C, costas 0,0 vs v13. Ass diff média
vs v13: close 5,06, costas 2,45 (mudou de verdade, só na dobra/tom).
Limite honesto: rest invertido continua específico da pose ass
(deslocamento mediano 104mm vs v12, v13); fora dela não provado.

## Leitura visual (folha `sheets/folha_costura_v14.png` 1920×2634, olhada)

- **Ass: avanço real, NÃO fecha.** O flap plano/escalonado sumiu, a
  dobra inferior está preenchida sem avental, domos separam com
  sulco mais legível, degrau de tom na costura eliminado, sweep
  d40/d70 consistente, blend0 fechado legível, perfil sem regressão
  nova. Mas: (a) dobra restaurada lê facetada/jagged com contorno e
  triângulos de lineart nas laterais — não é a dobra lisa do V30;
  (b) domos ainda mais claros/manchados (especular) que o tan liso
  do V30 f077 (sem equivalente direto); (c) sulco ainda mais fraco
  que o do vídeo.
- **Ride: preservada exata** (diff 0,0). Rosto sem regressão visível.
- **Veredito v14: costura inferior fechada em topologia e tom sem
  degrau, gates todos verdes nos 3 diâmetros, ride diff0 — mas o
  visual da dobra/domos ainda não fecha contra o V30. Não integrar.**
  Próxima alavanca: suavizar a dobra restaurada (fairing dos vértices
  originais inferiores ou saia de patch sobre a dobra seguindo a
  superfície original) + lineart da região; depois driver contínuo.

## Artefatos

Manifesto integral em `MANIFEST.sha256` (verificável com
`sha256sum -c`, exclui `game14/` cópia e caches). Reproduz:
`python3 -u canal_v14.py` (gera `out/spec_{ass,ride}_d{40,55,70}.json`
+ `stats_v14.json`); renders `./run_godot.sh`; folha
`python3 folha_v14.py` sha256
`b8219f02543cab7b545cfb7ca464e65210c8d866dcc98d1d20213b1885eefc8b`.
Spec ass d55 sha256
`79a72e6d92b0952c08ff22a682c9fe8517cd88177369f3c4643a6c4b1b5ada1b`.
Checkpoint: BRIEF/front validados estrito, plan/run registrados.

## Aprendizado

1. Flap escalonado era buraco, não avental: diagnosticar com patch
   magenta (DIAG) antes de dosar tuck/domínio — a borda do patch não
   alcançava o shell e o interior plano lia como flap.
2. Restaurar a topologia original da dobra fecha o domínio sem
   inventar superfície, mas herda a faceta low-poly + lineart da
   região — fechar buraco ≠ dobra lisa.
3. Degrau de shade na costura (0,78×1,0) era metade do "patch claro":
   feather até 1,0 exato na borda + interior calibrado contra a
   coxa mantida casa o tom sem step.
4. Mancha especular é normal, não material/textura: suavização
   bilateral (sem atravessar o vinco) reduz sem lavar o sulco;
   suavização cega p95 38° destrói o vinco.
