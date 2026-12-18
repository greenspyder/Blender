# malha41 — tronco menos diagonal + franja/olho/labio forma (2026-12-18)

Base: `a0d167ec` (malha40). Cadeia local custo zero, 0.1 aberto.
Lucas autorizou tudo; nao parar a cadeia da noite; prints p/ pacote.
Worktree nova estourou quota de disco no sparse-checkout: conteudo
nao processado; trabalho na worktree verificada da malha38 em a0d167ec.

## Leitura base (quadro inteiro, retrato+paisagem, funda+rasa)
Tronco diagonal (ombro/clavicula inclinados), franja domo liso,
mecha massa brilhante, cunha palida da orelha, olho planar,
fio/espinho rosa no contato na funda. Ref d9988248: tronco de
frente, franja reta baixa, mechas com pontas, orelha espiando,
olho grande semicerrado, labios palidos selados.

## Variantes (Godot real, mesma camera, funda+rasa)
- A bake CLUMP_Z 0.007 + FRINGE_FLAT 0.012: topo da franja um
  pouco mais chato; relevo de clump quase nao le no escuro.
- B bake LOCK_GAP 0.92/0.75 + LOCK_CX 0.112 + LOCK_CZ 0.068:
  orelha MAIS exposta palida. Rejeitada (cuidado com o feio).
- C codigo TORSO_YAW 0.18->0.26 + comissura labial 0.068->0.085:
  tronco mais de frente, claviculas mais simetricas; orelha
  exposta um pouco mais pelo yaw.
- Sonda sem TongueTip: fio rosa persiste -> e o arco do LipRing,
  nao a lingua (contato fica runtime, criterio malha x remendo).
- D final: TORSO_YAW 0.24, anel labial tubo 0.105->0.095, centro
  x 0.96->0.88, comissura 0.085; bake FRINGE_FLAT 0.010,
  CLUMP_Z 0.005, EYE_CURVE 0.004 (bulge z no centro do olho).
  Na folha: tronco menos diagonal, cunha da orelha menor, topo
  da franja mais chato, espinho rosa menor encostado na haste.
  Ganho modesto e limpo, nenhuma variante feia entrou.

## Refatoracao/documentacao
Defaults do bake_rosto_glb.py atualizados p/ malha41 (D) com
envs FRINGE_FLAT/CLUMP_Z/EYE_CURVE/LOCK_GAP documentadas no
proprio script; GLB final reproduz por md5 (e1d18277...).

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6 graus
inalteradas em todas as variantes. 0 SCRIPT ERROR nos renders
finais. Diff final x base >10: 98.262 px funda / 94.110 px rasa.
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract.
Sem prova no S25; 0.1 aberto.

## Residual honesto
Franja ainda domo liso (mais chato), mecha ainda massa unica,
olho desenho planar na malha (curva leve), cunha palida da
orelha menor mas presente, espinho rosa fino ainda no contato
na funda, tronco ainda diagonal leve. Diferenca ref x jogo
ainda reconhecivel — cadeia segue sem parar na forma da fonte.
