# Referências — perna titjob aplicação v3 / P5 (2026-12-14)

Pesquisa antes de aplicar (fontes citadas; aplicação declarada):

- Delta mush / corrective smooth: suaviza a malha posada e devolve o
  detalhe/volume do rest; corrige crumpling e perda de volume do LBS;
  máscara por peso torna a correção local e pode ser bakada em morph.
  Aqui: corretivo da cauda posterior da coxa + restauração radial de
  volume (+3% na máscara), porque smooth puro contrai o rest e reabre
  o gate p99 (medido: 1,658 sem restauração, 1,647 com).
  https://algorithm.tamnd.com/delta-mush/
  https://meshmorpher.com/docs/studio-and-graph/geometry/delta-mush-experimental
- Corretivo (shape key) chaveado pela junta é a solução padrão onde peso
  não resolve (quadril = suavizar dobra); dose não presumida.
  https://bitsoulhosting.com/marketplace/blog/corrective-shape-keys-blender-game-characters
  https://polycount.com/discussion/167515/3dsmax-skinning-how-do-i-fix-the-hip-area-when-thigh-bends-up-and-out
- Fan/helper bones seguram volume copiando meia rotação de cada lado da
  junta; aqui AUX-knee extra +0,05 em faixa larga y0,50–0,84 (joelho
  p99 1,302→1,290, max 1,422→1,324 com canela; faixa estreita ou
  +0,08 piora a canela — medido).
  https://blenderartists.org/t/how-do-you-create-a-leg-that-blends-smoothly-with-the-torso-when-it-moves/1381835/5
- Da base P4 verificada (RELATORIO 88085c44…, GLB 02add5e8…, manifesto
  17/17): joelho definido, mas pose sapo/canela fina/pés virados/centro
  fundido/braços atrás; cauda da coxa p99 1,931/max 3,035 aberta;
  margem do p99 da perna 0,002 — qualquer fusão re-mede. P3 eixo/costura
  viva em `perna-titjob-v2-2026-12-14` (sem RELATORIO ao fechar P5):
  coordenar por hash, não empilhar; pé virado é pose/P3, não morph.

Aplicação aqui: sonda mediu canela rest máx 110 mm vs coxa 190 mm e
tornozelo 52–56 mm, com stretch canela/pé já ok (p99 1,451/1,236) —
defeito de forma, não de stretch. P5 = morph `protoPerna_canela`
(expansão radial amp 0,16 y0,30–0,56, profundidade ×1,15, viés
posterior 4 mm, taper de tornozelo −8%) + morph `protoPerna_coxacauda`
(corrective-smooth posado na dobra posterior y0,84–1,04 z<−0,01 +
restauração de volume) + AUX-knee extra. Transferência de peso da
cauda para ass/pelvis foi testada e descartada (p99 1,67–2,03).
Doses rótula/legfix/stack/canela/cauda medidas comparáveis
(gate + refForma), nenhuma presumida.
