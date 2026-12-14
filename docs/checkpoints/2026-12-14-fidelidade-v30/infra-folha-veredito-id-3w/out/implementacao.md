# Implementação 3w — preparo offline (sem janela, sem julgamento visual)

Etapa manual, sem julgamento visual: nada foi renderizado nem olhado nesta
frente; nenhum julgamento visual é marcado.

Snapshot único da 01 (`out/snapshot_guarda.json`, 2026-12-14 17:30:29 BRT,
unix 1797280229): 4 Godot vivos (4 cwds únicos na amostra: boca-blow-v20,
nadegas-domo-entradas-v3, peca-pelve-v17, pelve-v16), loadavg
19,46/14,66/12,02 em 4 CPUs, dois eixos lidos no mesmo instante. Critério
congelado exige **0 Godot e** load1 ≤ ncpu → janela exclusiva **não livre**:
fecham os dois eixos, com folga. Vs 3v (17:25:40 BRT, 3 Godot, loadavg
4,69/9,78/10,30): 4 min 49 s depois o Godot subiu 3→4 — entrou justamente
a frente urgente de nádegas — e o load1 rebotou 4,69→19,46; o alívio da 3v
era transitório e não virou janela. Décima terceira configuração seguida
sem janela (3k–3v conforme relatório 3v; 3w: dois eixos, Godot 3→4 com
nádegas urgente viva e load1 rebotando forte). Decisão executada: não rodar
os 180 jobs C2 nem o passe de ID, sem polling esperando janela, sem competir
com as prioritárias (nádegas urgente, perna, braços, mãos, rosto, círculo).
Peito H16 perfeito/fechado (Lucas 2026-12-14 13:08) não iterado; cap/bico
tL rejeitado (13:29) fora — voltar ao anterior; vestido ok. Não é 0.2; sem
integração/commit/push/fetch/clone; protegidos, frentes vivas e
`proj-hibana` intocados.

## Correção Lucas 2026-12-14 17:25 — vistas de julgamento legíveis

Registrada nesta frente (params do `front.json`, README, receita e check
determinístico na 04) e vale para toda folha de julgamento daqui em diante:
vistas de julgamento **legíveis**, sem roupa, **casaco oculto**, **câmera
afastada mostrando a parte julgada**, **ângulos da referência** ou declarar
**sem equivalente direto**; **render que não mostra a parte não conta** como
evidência nem como julgamento daquela parte — não é defeito do corpo nem
aprovação, é vista inválida para aquele julgamento e precisa ser refeita
afastada/no ângulo certo antes de qualquer veredito sobre a parte.
Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*`;
casaco/`body_010` oculto é só a **exceção Lucas rotulada** das vistas de
julgamento — rotular na folha/receita sempre que usada, sem virar regra
normativa do passe de ID nem do hide padrão.

Nenhum executor novo e nenhum fork/cópia de biblioteca: o executor guardado
da 3d (`../infra-folha-veredito-id-3d-2026-12-14/executor/executar_c2_guardado.py`,
sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`
conferido na 01) é reusado como está; biblioteca checkpoint única via
PYTHONPATH, kit v3 plan/run. Scripts herdados da 3v foram conferidos por
hash integral na 01 e **não executados** — o método foi adaptado em scripts
próprios da 3w (reutilização registrada em `out/fontes.json`). Desenho C2
pré-registrado 3c e critérios (larguras 2/2,828/4 × categoria × d_vis,
n=30/estrato, herdado ≥29/30, forte90 30/30, top-5 peak `max_local`>0,04,
bbox ±2px) intocados; nenhum critério de janela/C2 mudou nesta frente — a
mudança é a correção de vistas de julgamento acima. A matriz de recusa já
estava completa na 3n; a 3w re-prova com os valores reais do snapshot e
acrescenta o check da correção 17:25.

Trabalho offline desta frente: base 3v conferida por hash integral +
manifesto íntegro arquivo a arquivo 21/21 (01), auditoria de adoção delta
vs 3v somente leitura (03), testes determinísticos de recusa/liberação por
injeção + stub isolado sem evidência + check da correção 17:25 (04). A
recusa é provada por injeção, nunca por invocação desguardada — se a janela
abrisse entre snapshot e teste, a invocação real rodaria o confirmatório
competindo com as prioritárias. Liberação simulada só libera o checklist do
passe de ID (não renderiza, não é passe feito). Nenhuma evidência
confirmatória foi criada; trabalho offline não é evolução visual.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
