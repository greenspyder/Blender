# Referências pesquisadas (antes de construir) — mãos v22

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Pesquisa web 2026-12-15 (antes do build v22), somada às referências v19–v21.
Nenhum asset/código/parâmetro de outra personagem copiado; só princípios
gerais, doses medidas na Hibana.

- Pesos antes de corretivo: pintar pesos o melhor possível primeiro, não
  usar shape para "consertar" skinning; influências indesejadas travadas/
  podadas, transições suaves entre juntas, separação forte fora da junta.
  https://marianna3dcomputeranimation.myblog.arts.ac.uk/category/uncategorised/page/2/
  https://webiano.digital/knowledge-base/3d-graphics-animation/rigging-animation/skinning/
- Dedos/polegar exigem trabalho manual mesmo com binding automático bom;
  vértice da ponta deve pertencer à junta do próprio dedo, sem vazamento
  de outros dedos/lados (dominância por junta é o teste).
  https://blenderartists.org/t/mesh-not-skinning-problem/564393/4
- Orientação da mão no espaço vem de antebraço (pronação/supinação no
  eixo radioulnar, palma p/ baixo/cima) + punho cooperando; pronação
  põe a palma plana sobre superfície — dorso p/ câmera é orientação,
  não forma da fonte.
  https://www.kenhub.com/en/library/anatomy/pronation-and-supination
  https://musculoskeletalkey.com/manipulative-movements-the-forearm-wrist-and-hand/

Diagnóstico Hibana que motiva o eixo (v21 fechada por hash): formaA/B
metric 1,686/1,700 8/8, banda_t 7/8 (ass 1,713/1,714), mas frontal
indistinguível e close segue garra fina sem palma/dorso plano; opt hinge
colapsou dominância thumb.02.R=0, thumb.03.R=4/3 (retopoA 41/78),
thumb.01.R inflado 369 (retopoA 262); L saudável (98/105). Não mais
dose axial/radial. Eixo v22: (1) pesos/dominância do polegar R
corrigidos restaurando a distribuição retopoA (mesma topologia/ordem)
sobre a geometria formaA/B intacta — disp H16=0 por construção;
(2) posição empilhada/orientação como opções de dict separadas
(braços20 AY/AZ/BA controles × BB/BC/BD juntaY; roll de mão local
±15° sobre cascataA), sem empilhar candidata, sem presumir
Q31/comb/saddleW/cascata/dose/manga/prop. Alvo visual V30/Blender,
gate `max_local` 1,7 sem afrouxar.
