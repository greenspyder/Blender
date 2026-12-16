# Blow: verificacao 952361d + ajuste Muse (2026-12-16)

Verificacao: cruzamentos do Grok reproduzidos exatos nos bins de
`selo/` (labios 0/0 fechado, 103/8,7 e 65/10,4 aberto, pico c50
135/13,2; face 232-278/11,7-14,4; canal 103-155/12,5-14,7).
Prints nossos antes/depois (referencia d9988248 em cima, jogo sem
roupa/UI embaixo) lidos: antes boca invisivel sob lamina de cabelo
e mao dele; depois rosto/boca legiveis em perfil.

## Ajustes
- Anel recentrado no centro LOCAL da haste na boca (a linha do eixo
  global passava 50-84 mm do centro dos labios e pinava errado).
- Banda do selo +-75 mm (labio interno furava fora dos +-40 mm);
  canal garganta pinado ao longo da profundidade (tubo estica ao
  diametro local, raio por fatia da haste); bochecha so perto do
  anel, empurrada para fora, sem pull para dentro.
- Mira antes de labios/lingua; lingua sob a haste o ciclo inteiro.
- Cabelo frontal/traseiro recolhido na blow (couro fica): rosto e
  boca expostos como na referencia. Camera do palco de lado.
- Mao dele: alvo nuca mais perto e aceite maior; IK ainda nao
  alcanca atras da cabeca e volta ao alvo antigo.

## Depois (mesmo script/bins)
Labios: t00 0/0, t25 75/6,6, t50 0/0, t75 0/0; ciclo c00 4/5,6,
c25 103/7,4, c50 136/13,3, c75 0/0. Canal zera em t00/t50/t75/
c25/c75 e segue 126-284/7,1-14,5 nas outras fases. Face segue
232-291/11,7-17,3. Glande lateral 5,2 mm, profundidade
54,5-88,1 mm, dobra 5,2 graus. Lingua ponta-labio 11,9-15,2 mm
nas fases abertas (era 36 mm na rasa).

## Fundacao / residuais honestos
Haste na boca tem raio p50 ~40-61 mm (diametro ~80-122 mm) contra
boca autorada de 70 mm e tubo de 22-44 mm: sem encolher a peca
(decisao do Lucas), face/canal nao zeram so com pinagem; bochecha
rosa enche ao redor como na referencia, mas o bulge e grande.
Pico aberto c50 segue furando o labio. Mao nao encosta na nuca.
Lateral 5,2 mm nao voltou aos 1,1 mm de d6b9831. Pose especifica
nova nao foi criada nesta rodada; se o Lucas julgar distante, o
proximo passo e pose blow especifica com cabeca/rosto autorados
para a grossura, nao mais pinagem.

Testes: internal_anatomy PASS, teste_controles_02 PASS (20),
erection_model FAIL pre-existente de d6b9831 (blow dura desde o
quadro, teste espera murcho->duro). Sem prova no S25.
