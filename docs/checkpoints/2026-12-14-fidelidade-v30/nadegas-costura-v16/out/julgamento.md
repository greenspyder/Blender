# Julgamento visual v16 (folha olhada, sem roupa; 2 rodadas)

Folha `sheets/folha_costura_v16.png` olhada inteira nas 2 rodadas
(v16a AO apron 0,42; v16b AO 0,55 + teto borda 0,58 + bn domos exato
v15) + crops close/lateral. V30 f077 **sem equivalente direto** de
enquadramento (rótulo na célula).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
Hide normativo somente `dress_001*`+`panties_001*`, nunca `body_010*`
fora do DIAG rotulado: logs ass/ride
`hidden=["dress_001"] hide_counts={"dress_001*":1,"panties_001*":0,"body_010*":0}`,
**`panties_001*` ausente na cena (probe = 0)** — declarado. DIAG
separado (`body_010` oculto, rotulado) só diagnóstico.

Confere (avanço real vs v15, ass close diff média 2,70, costas 0,97):
- Polígonos pálidos: diagnóstico provado — não era shell furando a
  saia (0 tris no d55) nem a saia (shade central 0,49); era apron
  central shade 1,0 + borda inferior do patch feather ~0,94. AO v16b
  derrubou a luminância da região slab 149,7→125,2 contra saia
  106,0→118,1 (gap 43,7→7,1): slabs leem tan/cinza, não mais
  pêssego-pálido contra a saia.
- Spike da ponta: spike grande removido (11 restaurados y<22
  removidos nos 3 diâmetros, sem buraco para o fundo no render);
  resta notch pequeno com outline no centro inferior.
- Domos/sulco preservados (geometria e bn do core exatos v15 na
  v16b), sweep d40/d55/d70 consistente, blend0 legível, perfil sem
  regressão nova, rosto sem regressão visível.
- Ride idêntica à v11C (diff média 0,0, spec sha igual).

Não confere (não fecha, não integrar):
- Slabs retangulares ainda leem como placas planas com aresta no
  piso central (close/DIAG/costas/d40/d70): AO/normal casou o tom,
  a forma é geometria do apron/borda do patch protrudindo posterior
  à saia — próxima alavanca é geométrica (apron central recolhido/
  saia subindo sobre a borda/driver), não mais dose de AO.
- Notch/outline pequeno no centro inferior onde era o spike.
- Triângulos/diamantes de lineart laterais na coxa inalterados:
  outline de profundidade dos restaurados fora da saia + shell da
  dobra; AO shell 0,90 não apaga outline (declarado, sem remover
  restaurado lateral para não abrir buraco na coxa).
- Domos ainda com brilho especular manchado vs tan liso do V30 f077
  (sem equivalente direto); rest específico da pose ass.
