# 0.0.5er — sinal preto sob o olho morto, boca menos disco/pá

Base `b87f4c46` (autorizada por Lucas 2026-12-19 12:50 BRT).
Prioridade dele: ajuste geral do rosto, boca totalmente estranha,
sinal preto embaixo dos olhos; vagina na malha da bunda;
titjob/ride/amazon.

## Sinal preto: causa e morte

Sondas na folha (Godot real, retirada t=2,73): A cílio menor,
B sem cílio/socket, C piso do olho, D olho mais baixo — lágrima
preta intacta nas quatro. Sondas de ocultação (Outline, head_,
LipRing, LipPad, Tongue): só some sem `head_`. Inventário do GLB:
olho y1,656–1,675, fill atrás; o preto era o vão entre a primitiva
do olho e a borda do buraco da pele no canto interno/perfil,
mostrando fundo escuro.

Variante E: fill maior e mais à frente no bake
(`CEYE_FILL_RX` 0,040→0,054, `CEYE_FILL_RY` 0,046→0,060,
`CEYE_WRAP` 0,008→0,003) — **lágrima preta some no perfil**,
frontal idêntica, sem oval bege. Defaults do bake atualizados;
GLB rebakeado (md5 `23ab1924f3e7bb6269de40d73c8f3087`).

## Boca: menos disco, menos pá (runtime, contato)

Pads labiais: profundidade axial 0,018/0,019→0,014/0,015,
altura 0,0048+0,0022→0,0058+0,0026, largura 0,95/0,97→0,82/0,84
do raio — massa cima/baixo sem ler disco. Cavidade
0,46/gap0,58→0,43/gap0,54 recuada. Língua: lado
0,0080+0,0015→0,0065+0,0010, altura 0,0050+0,0030→0,0065+0,0035,
eixo 0,009+0,011→0,007+0,007 — redonda, não pá plana.
Variante G (pads 0,011) fechou a boca demais, rejeitada; H entrou.

## Opening/vagina e staging: sem ganho, residual honesto

Patch anatômico afundado/estreito no sulco (SX0,82/SY0,88/DZ+12mm
e SX0,68/SY0,80/DZ+20mm, morph acompanhando): folha quase
idêntica — a entrada visível é dominada pelo morph `opening`,
dose no patch não junta a vagina à malha. Rota segue topologia
contínua no sulco (loops rolando pro interior/canal, morphs por
banda/contato, patch sai quando a fonte ler sozinha), registrada
em `workspace/proactivity/rota-vagina-fonte-2026-12-19.md`.
Bloco experimental removido do bake, não entrou.
Titjob/ride/amazon lidos na folha base: resíduos seguem
(glans-bolha/mãos fragmentadas; mobiliário azul/massa dele;
garra baixa/ele fundido) — câmera já saturada em rodadas
anteriores, sem variante com ganho claro nesta rodada.

## Medidas e testes

Blow funda t=1,40: 150,9 mm `no_limite`, lateral 0,0 mm,
dobra 10,4°. Retirada t=2,73: 45,0 mm. Ride 92,6/9,1 mm,
t25 114,9/7,0 no limite. Amazon 68,2/99,4 mm, t25 67,5/62,3.
Testes mínimos: contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact — FAILURES 0, 0 SCRIPT ERROR.
Sem prova no S25. 0.1 segue aberto.

Residuais: boca ainda procedural (fenda/bolsa na pele limpa é a
rota definitiva), massa marrom sob a mandíbula, franja domo,
opening badge/fenda no zoom, mãos pálidas/fragmentadas, mancha
da coxa, staging titjob/ride/amazon como acima. Penetração
completa medida no limite; leitura visual de peça totalmente
sumida na boca ainda a confirmar por Lucas na folha.
