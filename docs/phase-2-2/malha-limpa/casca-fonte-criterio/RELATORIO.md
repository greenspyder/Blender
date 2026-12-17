# Casca pelo criterio da folha — 2026-12-16

Criterio novo do Lucas: nada empurra se a folha nao estiver
visivelmente melhor que a melhor base ja julgada; se piorar, volta.

## Diagnostico medido

A melhor base julgada da `opening` era `6e8ea8b`, restaurada em
`26b3604`. As deformacoes de geometria `5cddde0`, `cd044c9` e
`0651f9a` estreitaram e aprofundaram a casca. Perfil posterior da
pele (`z < -40 mm`), meia-largura maxima por altura:

| y | base boa 26b3604 | atual 7180a63 |
|---|---|---|
| 0.84 | 204 mm | 160 mm |
| 0.88 | 229 mm | 172 mm |
| 0.92 | 241 mm | 197 mm |
| 0.96 | 245 mm | 206 mm |
| 1.00 | 236 mm | 195 mm |
| 1.04 | 216 mm | 188 mm |
| 1.08 | 198 mm | 178 mm |

Profundidade em y0.96: base boa zmin -158 mm; atual -169 mm.
Ou seja: a atual ficou muito mais estreita e mais profunda, e a
folha leu exatamente isso — slab retangular, lados verticais,
cantos inferiores quadrados. Metrica de estreitamento nao era
ganho visual.

## O que foi feito

1. `restaurar_casca_base_boa.py`: copia POSITION/NORMAL de
   `body.010`, `body.011`, `dress.001` e `panties.001` do GLB da
   base boa (`26b3604`) para o GLB atual, preservando patch,
   canal vaginal/garganta, cabelo e rosto atuais. Sem campo
   analitico novo e sem reconstruir o pipeline inteiro, que
   regrediria H16/rosto/patch/canal ja assentados.
2. Campo `buttock_sulco` desligado na `opening` (dose 0 e extra
   0). Variantes renderizadas e lidas: extra 1.0 ondulava a
   fechada como saia; extra 0.35 trazia a ondulacao de volta sem
   ganho na aberta; dose 0 leu igual a dose 1 sem extra e mais
   limpa. O sulco continua legivel pela geometria/patch.
3. Maos da `opening`: alvo intermediario entre a base boa
   (dedos ao lado da banda, forca fraca) e `cd044c9` (garra
   palida sobre a coroa). Aberta: pulso x181/y1061/z-100 mm;
   pontas indice x212/y986/z-192, medio x220/y977/z-202,
   minimo x220/y973/z-173, polegar x178/y949/z-169; leque
   indice-minimo ~7 mm em x. Fechada: pulso x162/y1057/z-91.

## Leitura da folha (ref b1/81 em cima, mesma camera/luz)

- Aberta atras: pera redonda, cantos inferiores arredondados,
  sem lados verticais de slab. Melhor que a atual e que a base
  boa (patch atual mais estreito mantido).
- Fechada atras: pera redonda continua, sem a saia ondulada que
  o campo extra causava. E o ganho mais claro sobre a base boa.
- Perfil aberta: massa pendendo redonda, prateleira menor.
- Palco: silhueta redonda; mao distante ainda le garra leve.
- Base/ride/amazon sem roupa: sem regressao visivel; base com
  quadril mais redondo, ride com sulco legivel, amazon similar.
  Ass/boner conferidos: casca redonda, par quebrado preexistente.

## Residuais honestos

- Sulco superior ainda le fenda escura grossa com coluna de
  pontos ate o anus; referencias mostram sulco continuo suave.
- Patch ainda pequeno/coracao no zoom maximo; anus pequeno.
- Maos ainda palidas/finas e leem garra leve no palco, longe
  das maos cheias de b1/81; forca de puxar ainda fraca.
- Nao e fechamento da bunda/vagina/anus: e voltar a base boa e
  melhorar um passo medido a partir dela, pelo criterio novo.

Sem prova no S25; 0.1 segue aberto.
