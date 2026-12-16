# Clipping — amazon, parcial

Método novo, sem teto de 8 cm: triângulo dele que cruza triângulo dela (`cross.py`). Concavidade sem cruzamento não entra. Dados: `amazon_antes_his.bin`, `amazon_depois_his.bin`, `amazon_her.bin`.

Afastamento entra em `_apply_pair_transforms`, ao lado do follow, no masculino e na peça. A mira resolve sem ele, senão o delta cancela o vetor. Mediana da pele andou os milímetros pedidos.

Amazon, t=0, normal média do cruzamento (−0,23, −0,90, −0,38):

| | cruzamentos | pior |
|---|---|---|
| antes | 1334 | 56,4 mm |
| +55 mm para fora | 808 | 23,8 mm |
| +75 mm | 755 | 38,0 mm (piorou, outra região) |

t=0,5 não acompanha: 64,8 mm antes, 66,8 mm com o mesmo vetor. Um afastamento fixo não zera o ciclo. As outras poses não foram mexidas.

A folha é t=0, mesma câmera. Ele desce. Ainda atravessa. Barra amarela = 10 cm. Sem close equivalente no V30.

Não entrou neste teste: cabeça dela, a peça, o sentido dela nele. Canal e comportamento da peça não mudaram. A glande recua o componente do vetor no eixo do canal, cerca de 41 mm sobre os 90 mm autorados; não medi a malha da glande de novo.
