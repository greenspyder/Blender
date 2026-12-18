# malha39 — bandeira preta da fonte hair_front + cabelo neutro (2026-12-18)

Base: `56b3a34b` (malha38). Cadeia local custo zero, 0.1 aberto.
Lucas autorizou a ponta apos o aviso; prints guardados p/ pacote final.

## Pesquisa/estudo (noite)
Cabelo anime 3D: massas/clumps solidos com silhueta clara (nao fios),
banda de brilho continua seguindo o cranio (angel ring, decisao de
forma, nao especular), 3 tons discretos com sombra deslocada de matiz,
alpha nas pontas. Fontes: 3dxdev.com/how-to-make-anime-hair-material-in-blender-the-right-order;
biorust.com/tutorials/hair-flow-blocks. Aplicado como variantes C/D/E
abaixo; rejeitadas na folha (sem ganho claro / domo cinza-azulado).

## Sondas (defeito novo lido no quadro inteiro)
Bandeira/placa preta flutuando a direita da cabeca nas duas fases.
Sem hair_back/affordance/outline/dedo/corpo/cabeca: persiste.
Sem hair_front_004: some (dark flagcore 590->0 px rasa, 843->0 funda).
Causa: primitivas fonte hair_front colapsadas em repouso no bake
(sign*0.07, 1.74, -0.18) com pesos de skinning variados — o colapso
espalha na pose e vira folha. Malha, nao remendo: remover a fonte.

## Variantes (Godot real, zoom rosto funda+rasa, mesma camera)
- A DROP_HAIRF_SOURCE: primitivas fonte removidas do GLB, ficam so
  franja/mechas assadas. Bandeira sumiu, diff localizado
  (1565 px funda / 861 px rasa). Ganho claro.
- B A + HAIR_ALBEDO_SCALE neutra (1,1,1): a escala lilas antiga
  (0.82,0.52,0.85) re-roxeava o cabelo preto/neutro ja assado no GLB
  (faixa roxa do cabelo de tras). Final.
- C B + clump relief/3 tons/banda: diff ~650 px, leitura igual.
  Rejeitada (sem ganho claro).
- D C + material claro: domo cinza-azulado, pior que a ref. Rejeitada.
- E banda escura: domo cinza, sem banda legivel. Rejeitada.

## Refatoracao/documentacao
bake_rosto_glb.py do repo atualizado p/ o bake vigente (malha37+39):
defaults reproduzem o GLB final por md5 (4e755833...), A=0.13.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6 graus
inalteradas. 0 SCRIPT ERROR. PASS: blow_grossa_xray (FAILURES 0),
internal_anatomy, male_body_toggle, pose_registry_contract.
Sem prova no S25; 0.1 aberto.

## Residual honesto
Franja ainda domo liso preto (clump/tons/banda nao leram no material
escuro unlit — proxima rota e forma/silhueta da franja ou material
com banda autorada), mecha massa unica, olho desenho planar na malha,
cunha palida da orelha, fio rosa fino do contato na funda, bochecha
massa palida, camera fecha demais vs ref (cabeca inteira/peitos).
Diferenca ref x jogo ainda reconhecivel — cadeia segue sem parar.
