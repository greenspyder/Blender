# Receita — portar o morph `seal_hug` para o `.blend` fonte (scratch, não integrado)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## O que existe hoje (scratch)

O morph é autorado em runtime no Godot (`build_lip_morph` em
`proj/render_v19.gd`, herdado da v18): ArrayMesh blend shape
`seal_hug` sobre as superfícies 6 (`mouth`) e 8 (`skin.lips`) da malha
da cabeça, peso = `seal_k` (v19 forte: `pow(seal_k, 0.75)`). Não está
no `.blend` nem no GLB — some se o render scratch sair de cena. Esta
receita é o port para a integração; **não foi executada** nesta frente
(sem tocar `proj-hibana`/protegidos).

## Parâmetros medidos a reproduzir

- Seleção: vértices das superfícies 6 e 8 com peso labial
  (`DEF-lip*`) ≥ 0,5; peso do morph por vértice
  `wgt = clamp((lipw-0,5)*2, 0, 1) * fade`, com
  `fade = clamp(1 - |axial|/55 mm, 0, 1)` (v19 forte; v18: 40 mm),
  onde `axial` é a distância ao longo do canal oral a partir da
  âncora da boca na pose `blow` assentada.
- Alvo radial: anel de raio **19 mm** em torno do eixo do canal na
  âncora; deslocamento radial `dr = clamp(19 - rad, -9, +17) mm`
  (v19 forte; v18: -6/+12), aplicado na direção radial do vértice.
- Correção axial: `canal * clamp(-axial*0,3, -6, +6) mm * wgt`
  (v18: ±4 mm) — puxa o lábio para o plano da âncora.
- Delta gravado em espaço local da malha (inversa da matriz de
  skinning média ponderada no setup), para o blend shape compor com
  o esqueleto em qualquer pose.
- Resultado medido v18: 1.141 vértices movidos, delta máx 12,0 mm;
  hug contato 0,461 → 0,655 só com o morph.

## Passos no Blender (integração, Blender-first)

1. Abrir o `.blend` fonte da Hibana; objeto da cabeça/corpo que gera
   as superfícies `mouth`/`skin.lips` no GLB. Confirmar que os grupos
   de vértices `DEF-lip*` existem com os mesmos nomes do rig exportado.
2. Na pose `blow` de referência (mesma pose do stage), criar shape
   key `seal_hug` a partir da Basis. **Não** autorar na pose de
   repouso: o alvo radial é medido em torno do canal na pose assentada.
3. Script Python no Blender (bpy) reproduzindo a fórmula acima:
   para cada vértice com soma de pesos `DEF-lip*` ≥ 0,5, calcular
   posição deformada pela armature na pose, âncora/canal declarados
   como constantes do script (medidos no Godot, ver `metricas.json`
   `anchor`/`canal` do contato), e gravar
   `shape_key.data[i].co = Basis + delta_local`, com `delta_local`
   convertido pela inversa da deformação da armature no vértice
   (aproximação linear ponderada, igual ao runtime).
4. Ajuste manual fino (Blender-first autorizado): conferir cantos da
   boca e lábio inferior no shape key a 1,0 — sem rasgar, sem
   inverter normais; o anel de 19 mm é o raio da peça atual (dose não
   decidida: se a dose mudar, re-medir o raio, não escalar o morph).
5. Exportar GLB com shape keys (morph targets) e **bakar/converter
   shader procedural em textura antes de exportar** (regra dura);
   conferir no Godot: morph presente na malha, peso dirigido por
   `seal_k`, hug maioria nas 4 fases, `max_local` não pior, rosto
   (boca/olhos/blush) e pele sem regressão, prints sem roupa lado a
   lado com V30.
6. Remover o `build_lip_morph` de runtime só depois de o GLB com o
   morph reproduzir os números (hug/max_local) do scratch; manter o
   scratch como referência até o julgamento no aparelho (Lucas/PC/S25).

## Armadilhas

- Shape key autorado na Basis de repouso com alvo da pose `blow`
  deforma errado nas outras poses — o delta é local, mas o alvo radial
  só faz sentido com peso 0 fora do contato (`seal_k` dirige).
- Superfícies 6/8 são do GLB atual; se a malha limpa reconstruída
  renumerar superfícies, selecionar por material/grupo
  (`mouth`/`skin.lips` + `DEF-lip*`), nunca por índice.
- A métrica de hug precisa incluir o blend shape no skinning manual,
  senão mede o morph como zero (aprendizado v18).
