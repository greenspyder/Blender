# Olhos25 — arco da camera, gradiente da bochecha, franja (2026-12-17)

Base `a924ed75` (olhos24). Residuais: franja domo liso, mecha
massa unica, bochecha com gradiente, arco labial so do lado da
camera lendo crescente rosa solto na bochecha (Lucas: boca solta,
bochecha nao acompanha). Cuidado com feio/engracado.

## Sondas
Sem `LipRing` o crescente rosa some e a bochecha propria ja
acompanha a haste limpa — o arco era o elemento solto.
Sem `Blush` o gradiente rosa some; o oval palido sob o olho fica
(base orbital desenhada).

## Variantes (Godot real, zoom rosto funda+rasa)
- A tubo do anel fino (0,135->0,078): crescente afina, ainda
  pendurado ao lado da haste.
- B centro do anel na boca (lerp 0,72->0,86), raio abracando a
  haste (1,12->1,03), offset p/ dentro da bochecha: arco vira
  borda labial encostada na haste nas duas fases. Ficou.
- C blush mais macio (alpha 0,42->0,31, expoente 1,9->2,5) e
  base orbital/sobrancelha mais baixas: gradiente sem mancha
  dura, oval sob o olho menor. Ficou.
- D banda de brilho forte na franja + 2a fenda na mecha: brilho
  nao leu no material escuro e a fenda expoe espinho cinza atras
  da orelha — revertida. So pontas de mecha da borda mais fundas
  (tip_dip 0,0075->0,011) ficaram.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas; rosa na caixa da boca funda 14.299->13.258 px,
rasa 14.959->12.868 px; 0 SCRIPT ERROR.
PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. Sem S25, 0.1 aberto.

## Residual
Franja ainda domo liso, mecha massa unica, olho planar, arco
labial fino so do lado da camera (encostado), oval palido menor
sob o olho, ponta curta atras da orelha.
