# malha40 — camera cabeca/peitos inteiros + franja/mecha forma (2026-12-18)

Base: `3335b519` (malha39). Cadeia local custo zero, 0.1 aberto.
Lucas autorizou tudo; se travar, outra frente. Prints p/ pacote final.
Worktree nova de fetch resolveu p/ commit velho e disparou aviso de
seguranca: conteudo nao processado; trabalho na worktree verificada
da malha38/39 em `3335b519`.

## Pesquisa/estudo (noite)
- Godot Camera3D: fov/keep_aspect definem o frustum; retrato pede
  leitura separada de paisagem (docs.godotengine.org/en/4.1/classes/
  class_camera3d.html). Sonda: render antigo saia 960x720 (paisagem)
  mesmo pedindo retrato; com `--resolution 720x1280` o retrato real
  aparece e a camera de retrato pode ser julgada.
- Cabelo anime 3D: clumps solidos com silhueta clara, banda angel
  ring como decisao de forma, 3 tons discretos
  (3dxdev.com/how-to-make-anime-hair-material-in-blender-the-right-order).
  Malha39 ja rejeitou banda/tons no material escuro; esta rodada mexe
  na FORMA (silhueta da franja/mecha), nao em tom.

## Leitura base (quadro inteiro, retrato real + paisagem)
Retrato: cabeca inteira mas peitos cortados embaixo, franja domo
ondulado alto, mecha massa vertical, cunha palida da orelha.
Paisagem: topo da cabeca cortado, peitos cortados embaixo, vazio
cinza a direita. Ref d9988248: cabeca inteira perto do topo, peitos
inteiros, cintura corta o rodape, ele cortado a esquerda.

## Variantes camera (Godot real, funda+rasa, mesma pose)
- A pull paisagem 1.18 / retrato 1.12: cabeca+peitos inteiros, mas
  patch vermelho aparece no rodape do retrato.
- B mira retrato mais baixa (0.13): patch cresce. Rejeitada.
- C pull paisagem 1.12 / retrato 1.06: cabeca+peitos inteiros,
  ponta do patch ainda no rodape.
- D C + mira alta (paisagem +0.03, retrato -0.06): patch fora nas
  duas orientacoes, margem de cabeca, peitos inteiros. Final camera.

## Variantes forma franja/mecha/orelha (bake GLB, camera D)
- E FRINGE_H 0.165->0.145, TIP 0.022->0.014, LOCK_LEN 0.135->0.16,
  LOCK_HALFW 0.046->0.038, LOCK_CZ 0.040->0.055, LOCK_CX 0.124->0.118:
  topo da franja mais baixo/liso, borda inferior mais reta, mecha
  longa afunilando, cunha da orelha menor. Final.
- F forte (FRINGE_H 0.135, TIP 0.010, LOCK_LEN 0.17, HALFW 0.034,
  CZ 0.065): testa maior, mecha lamina com banda cinza. Rejeitada
  (cuidado com o feio).
Olho mantido: grande/visivel semicerrado nas duas fases; mexer de
novo sem ganho claro seria remendo de parametro.

## Refatoracao/documentacao
Defaults do bake_rosto_glb.py atualizados p/ malha40 (E); GLB final
e o candE. Camera comentada com o criterio cabeca/peitos/patch.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6 graus
inalteradas em todas as variantes. 0 SCRIPT ERROR nos renders.
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract. Bake defaults reproduzem
o GLB final por md5 (42515447...).
Sem prova no S25; 0.1 aberto.

## Residual honesto
Franja ainda domo liso (mais baixo/liso), mecha ainda massa unica
(mais longa/afunilada), olho desenho planar na malha, cunha palida
da orelha menor mas presente, tronco diagonal, fio rosa fino do
contato na funda. Diferenca ref x jogo ainda reconhecivel — cadeia
segue sem parar na forma da fonte.
