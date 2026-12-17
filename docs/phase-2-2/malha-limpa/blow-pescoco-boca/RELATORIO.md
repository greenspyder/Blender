# Blow: pescoço, boca, profundidade e rosto (2026-12-17)

Base `e3e0fd03`, refs `blow_novas` (d9988248 + 5edcd3fc). Lucas julgou
pescoço descolado para trás e peça não entrando; depois pediu peça
entrando tanto quanto na referência (lábios perto da base na funda) e
melhora de rosto/personagem sem deformar o rosto.

## Variantes renderizadas e lidas (Godot real, retrato/paisagem, funda/rasa)
- A pitch menor: pior, boca abaixo da haste. Rejeitada.
- B tronco/câmera: cabeça inteira, boca ainda abaixo.
- C pitch maior: rasa melhor, funda boca vermelha abaixo.
- D cabelo/anel: lâmina de cabelo e boca abaixo persistem.
- E sem cabelo (diagnóstico): pescoço curto/recuado real, cabeça atrás
  do tronco, vão mandíbula-peito, boca abaixo da haste.
- F translação pescoço/cabeça cheia: coluna longa/fina demais.
- G metade da translação + cabelo recolhido: pescoço visível.
- H lábios/queixo herdados reduzidos: boca mais perto da haste.
- I profundidade 81 mm: quase não lia (haste fora longa).
- J profundidade de referência: ciclo 45→128 mm.
- K rosto: franja mais baixa, mecha lateral mais fina/recuada, blush
  e saliva mais legíveis.

## Medidas
- Antes: funda 57,4 mm, rasa 38,9 mm, lateral 0,0/0,2 mm.
- Depois: funda 126,0 mm, rasa 67,5 mm, lateral 0,0/0,2 mm,
  dobra inserida 12°, contato (capacidade garganta 135 mm por ordem
  de Lucas de igualar a profundidade da referência; testes do teto
  atualizados de 60 para 135 mm, sem afrouxar outra banda).

## Testes
blow_grossa_xray, internal_anatomy, v4_contact_limit,
teste_controles_02, male_body_toggle: PASS.

## Residuais honestos
Lâmina preta de cabelo ainda cobre lado da mandíbula/pescoço; boca
ainda não lê anel labial pálido fechado (vermelho sob a haste);
tronco diagonal; patch/perna visíveis no retrato; massa/perna dele
domina a esquerda na paisagem; saliva em gotas. Ganho claro vs base:
cabeça inteira, coluna do pescoço visível, lábios perto da base na
funda, glande nos lábios na rasa, blush/franja mais legíveis.
