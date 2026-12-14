# Julgamento visual v15 (folha olhada, sem roupa)

Folha `sheets/folha_costura_v15.png` olhada inteira (3 rodadas: v15a,
v15b shade/offset/ponta, v15c filtro por vértice). V30 f077 **sem
equivalente direto** de enquadramento (rótulo na célula).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Confere (avanço real vs v14, close diff média 8,86):
- Dobra inferior central muito menos jagged: a saia fairing cobre a
  região restaurada facetada; o aglomerado de spikes/lineart do v14
  virou superfície contínua com vinco legível (close/costas/d40/d70/
  blend0 consistentes).
- Domos mais tan e lisos (shade interior 0,79 + normais bilaterais
  mais fortes), sulco mais escuro/legível que v14, sem degrau na
  costura (borda 1,0 exato).
- Ride idêntica à v11C (diff média 0,0, spec sha igual); rosto sem
  regressão visível; perfil sem regressão nova.

Não confere (não fecha, não integrar):
- Polígonos pálidos planos no centro inferior (close/DIAG/costas)
  persistem nas 3 rodadas — não eram tris restaurados furando a saia
  (filtro por vértice removeu 293/337 e eles ficaram): é a própria
  saia central (teto de clearance do canal achata o piso) e/ou shell
  mantido, lendo claro contra os domos.
- Ponta/spike pequeno no centro inferior ainda presente; triângulos
  de lineart laterais na coxa (shell fora do domínio da saia)
  permanecem.
- Domos ainda com brilho especular manchado vs tan liso do V30 f077
  (sem equivalente direto); rest específico da pose ass (driver
  contínuo é futuro).
