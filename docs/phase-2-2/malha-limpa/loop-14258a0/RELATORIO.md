# Loop 14258a0 — anel perfil, blush/saliva, veia so relevo, bochecha, pernas/mesa (2026-12-16)

Referencia: d9988248 (anel selado, bochecha cheia com blush, saliva
brilhando, ele cortado a esquerda, peca escura).

## Diagnostico (folha antes lida)
- Anel lia fio rosa pendurado sob o queixo: tubo do toro 0,068
  (3,6-6,8 mm fisicos) e circulo de raio 53-59 mm pendendo ate o
  queixo; topo escondido atras da glande.
- Blush invisivel: elipsoide a 45 mm do osso da bochecha ficava
  dentro da malha (osso fundo, junto a boca); a 95 mm flutuava
  como blob vermelho (variante renderizada e rejeitada).
- Saliva invisivel no palco; variante grande/emissiva virou blob
  branco (rejeitada olhando o print).
- Veia lia linha marrom pintada: albedo com minimo 0,969 e normal
  forte com sombra de sulco. Lucas: tirar a cor, dar mais relevo.
- Mesa/cama: lencol claro (0,75) dominava o rodape como mesa
  branca; pernas dele diagonais a esquerda.

## O que mudou
- Anel: tubo grosso (0,150 base, +0,110 embaixo, +0,055 em cima),
  oval largo (largura 1,05x, altura 0,72x raio), raio 0,97x haste
  (55-61 mm), centro 75% lip_c, projecao so na retirada -10 mm /
  mergulho +4 mm (regra da succao mantida). Labio inferior le
  volume sob a haste; topo segue atras da glande (residual).
- Veia so relevo: albedo da haste/glande branco puro (zero cor de
  veia), normal xy amplificado 1,7x no asset (110-142 -> 97-154),
  normal_scale 0,85/0,45, roughness 0,28/0,36, specular 0,90.
  Peca um pouco mais escura: escala (0,58/0,37/0,28) ->
  (0,46/0,29/0,22). No print a linha marrom sumiu; relevo le no
  brilho molhado ao longo da haste.
- Blush sob o olho (osso + 72 mm p/ camera + 52 mm p/ cima),
  alpha 0,48, menor. Ainda discreto no palco (residual).
- Saliva: brilho na haste voltado p/ camera, fio/gota/ponte
  maiores que o antes e menores que o blob rejeitado, alpha 0,85.
  Brilho legivel; fio ainda discreto (residual).
- Bochecha 42 -> 46 mm/lado, mandibula 22 -> 24, so por osso,
  sem tocar vertice do rosto.
- Cama/mesa: lencol escuro (0,42/0,38/0,46), cama menor e mais
  atras; camera do palco recuada/deslocada cortando mais as
  pernas dele a esquerda sem cortar cabeca/peitos.

## Medidas/testes
32 renders finais ON/OFF Godot real, 0 SCRIPT ERROR, folha
ref x antes/depois + perfil lida (scratch loop-14258a0-2026-12-16).
Canal sem regressao: profundidade 18,9/22,8/23,6/17,8 mm,
lateral 10,3/14,3/20,9/7,3 mm (iguais ao antes).
Sem prova no S25; 0.1 segue aberto.
