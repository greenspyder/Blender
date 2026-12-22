> Estado: histórico (era 1.4.10 → transição, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE · guideline de produto

Referência do que a experiência deve parecer e como o corpo deve reagir. Não é o estado do código. O que existe está em [ARCHITECTURE.md](ARCHITECTURE.md). O que já falhou está em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md).

BUBUROSTO é a personagem principal. Rosé é legada e não é o alvo deste guideline. O texto de referência anterior nomeava Rosé. Essa indicação está corrigida.

Três camadas, que não se misturam:

- Desejado. Resultado visual, comportamento físico, identidade e critério de qualidade. Ainda não está entregue.
- Sugestão. Ideia de ferramenta ou parâmetro. Não é decisão de implementação.
- Aprovado. Regra já vigente do projeto. Não se revoga por este arquivo.

## Desejado · resultado visual

Sensação de tecido mole com peso, no corpo da BUBUROSTO. Não é visual de plataforma nem de pano sem volume.

- Seios, nádegas, coxas, lábios e barriga reagem com atraso, inércia e jiggle que continua cerca de 0,3 s a 0,6 s depois que o movimento principal para.
- O volume se deforma no contato e se redistribui. Não corta a malha nem atravessa o outro seio ou a outra nádega.
- Pele macia, specular baixo, sem aspecto plástico ou metálico. Volume de seio e quadril legível em close e em ângulo baixo ou traseiro.
- Expressão de esforço legível: boca, sobrancelha, blush. A fundação facial já aprovada não se reabre sem pedido. Ver dívida.

Anatomia alvo, ainda não medida no jogo:

- Seio em gota, com peso para baixo e separação central que não some no movimento. Deforma na mão, na mesa, na cadeira e no chão.
- Nádega cheia, separada, capaz de afundar e voltar com um overshoot curto. Coxa com volume e um jiggle lateral leve.
- Lábio volumoso, que envolve, estica e volta. Boca com profundidade visível.
- Cintura mais estreita que seio e quadril. Barriga capaz de ceder um pouco.

Cenas de referência, como sensação, não como pose nova obrigatória:

- Oral sob a mesa: cabeça inclinada, lábios ao redor, seios ainda se movendo.
- De bruços com quadril alto: nádega em volume, pele que afunda na superfície, impacto que balança.
- Inclinada de pé ou sentada, vista de trás: nádega em primeiro plano, coxa com movimento leve.
- Cadeira inclinada para a frente: seio comprimido no apoio, nádega em evidência, balanço contínuo.
- Close de peito: os dois lados envolvem, o volume não desaparece.

O critério de sucesso é de percepção: um vídeo sem rótulo deveria ser confundido com animação polida de referência, não com um protótipo. Esse critério não foi atingido. A 1.4.10 não o mediu.

## Desejado · comportamento físico

- Massa relativa maior nos volumes moles do que no resto do tronco.
- Rigidez baixa ou média. Amortecimento bastante para a oscilação morrer, não tanto que o tecido pareça morto.
- Contato de mão, superfície e peça gera uma onda que se espalha e some.
- Estável no Galaxy S25: sem explosão e sem tremor contínuo. Qualidade visual pesa mais que um tick mais barato, desde que o aparelho aguente.

Isto descreve o corpo. O XPBD atual resolve vestuário, não seio nem nádega. Não tratar o solver da roupa como se já fosse esse tecido mole.

## Identidade

Manter o rosto, o cabelo hair11 e o figurino reconhecíveis da BUBUROSTO. Refinar volume e resposta. Não trocar o personagem por outra malha sem pedido.

Android primeiro. PC é apoio. Godot 4.7.2. Aparelho de referência: Samsung Galaxy S25.

## Qualidade

- Sem corte feio de pele ou de roupa no quadro que o jogador vê.
- Sem jiggle morto quando o desejado acima for o escopo da tarefa.
- Pose apoiada. Câmera não esconde corpo no ar.
- Teste verde não aprova a experiência. Método em [VALIDATION.md](VALIDATION.md).

## Sugestão · não decidir por este arquivo

Estas ideias vieram do pedido de direção visual. Nenhuma foi aprovada como implementação.

- Densidade extra de vértices, shape keys corretivos ou simulação de soft-body no Blender antes de exportar.
- Ossos auxiliares de jiggle ao lado do armature.
- SSS, poros, rim light, bloom ou grading quente no mobile.
- Um sistema novo de "impact response" por cima do Active Body.
- Colisores adicionais só para a zona genital ou para a boca.

Quem for propor alguma precisa mostrar o defeito atual, o custo no S25 e por que o Active Body ou o XPBD da roupa não resolvem. Sem isso, continua sugestão.

## Aprovado · já vigente

- BUBUROSTO prioritária. Rosé legada.
- Active Body é a única autoridade motora do corpo. O vestuário não dirige o esqueleto.
- Qualidade visual, estabilidade e desempenho têm de caber juntos. Nenhum dos três autoriza sozinho uma troca de arquitetura.
- A arquitetura muda quando uma necessidade medida não cabe no que existe.
- A experiência no aparelho vale mais que um indicador interno.
- Complexidade por dentro. Simplicidade por fora. Liberdade de desenvolvimento.

Não usar este guideline para obrigar uma dessas sugestões na próxima branch.
