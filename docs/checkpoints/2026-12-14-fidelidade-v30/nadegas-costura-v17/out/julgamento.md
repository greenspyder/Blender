# Julgamento visual v17 (folha olhada, sem roupa; 2 rodadas)

Folha `sheets/folha_costura_v17.png` olhada inteira nas 2 rodadas
(v17a tuck+lift+extensão; v17b extensão mais alta/feather e tuck de
topo maior) + crop close v16×v17×DIAG. V30 f077 **sem equivalente
direto** de enquadramento (rótulo na célula).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
Hide normativo somente `dress_001*`+`panties_001*`, nunca `body_010*`
fora do DIAG rotulado: logs ass/ride
`hidden=["dress_001"] hide_counts={"dress_001*":1,"panties_001*":0,"body_010*":0}`,
**`panties_001*` ausente na cena (probe = 0)** — declarado. DIAG
separado (`body_010` oculto, rotulado) só diagnóstico.

Confere (avanço real vs v16, ass close diff média 1,56, costas 0,62):
- Slabs/placas centrais: sumiram no close/DIAG/costas/sweep. O piso
  central agora lê dobra contínua da saia (apron recolhido atrás,
  poke 16,8→residual de topo 1,9mm d55), sem buraco para o fundo,
  sem flap novo. Domos/sulco/bn/delta exatos v16 (disp domos 0,0),
  blend0 legível, perfil sem regressão nova, rosto sem regressão.
- Ride idêntica à v16/v11C (diff média 0,0, spec sha igual).
- Extensão lateral sem buraco na coxa (nenhum restaurado removido,
  8/8 cobertos no centroide, cobertura mín +0,03mm).

Não confere (não fecha, não integrar):
- Diamantes/outline laterais ainda leem em costas/DIAG/blend0:
  cobertura geométrica não apagou o outline de profundidade
  (borda da extensão × shell); extensão mais alta (v17b) não mudou
  a leitura de forma decisiva.
- Notch triangular pequeno no centro inferior persiste (close/DIAG).
- Especular manchado dos domos vs tan liso do V30 f077 (sem
  equivalente direto) inalterado; facetas angulares na dobra.
- `max_local` subiu no gradiente do tuck (d55 0,259→0,449,
  d40 0,352→0,560, p95 estável ~0,22) e clearance ao eixo d40
  segue negativa (-2,05mm, melhor que -7,65 da v16): portão não
  verde em todos os diâmetros.
