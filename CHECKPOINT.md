# ROSE 1.3.5.2 · Adaptive Physical & Cloth Refinement

Branch `rose/adaptive-physical-cloth-refinement-1.3.5.2`. Base `6cad99403ea010c144c78a20a0d3ba2a3907d4b3`. O teste físico da 1.3.5.1.5 no Galaxy S25 reportou roupa atravessando o corpo durante o arraste e pés suspensos após a soltura. [Checkpoint da baseline](https://github.com/greenspyder/Blender/blob/6cad99403ea010c144c78a20a0d3ba2a3907d4b3/CHECKPOINT.md)

## Acomodação da perna após soltar

A memória horizontal da baseline gravava a cadeia inteira quando qualquer parte do corpo estava apoiada. Uma perna sustentada no ar pela pega podia permanecer sustentada pela referência depois de soltar. Agora cada perna tem uma memória provisória própria. A confirmação exige baixa velocidade e apoio distal, ou abertura perto da altura da referência atual com o corpo apoiado. Diante de elevação, a memória verifica apoio distal e o esforço de joelho. Apoio insuficiente persistente reduz gradualmente a influência da captura. O Active Body continua fornecendo forças e torques pelo alvo corrente, com gravidade e limites articulares do rig. As poses personalizadas continuam guiadas pela Dynamic Pose Reference.

O teste de toque emulado elevou a perna com a personagem de costas e de bruços. Em quatro combinações, o pé da baseline permaneceu 347–433 mm acima da altura inicial após 3,5 s. A candidata ficou a menos de 4 mm da altura inicial em cada combinação. O maior deslocamento por tick ficou entre 7,5 e 11,6 mm. A abertura lateral intencional foi preservada nas quatro combinações do teste existente. Também passaram a integração de postura e vestuário e a sonda de contato da pele e dos volumes no chão.

## Próxima etapa

A sonda têxtil da baseline reproduz até 104 mm de interseção na Rosé e 46 mm na BUBUROSTO. O XPBD varre o movimento relativo na primeira iteração e termina com redistribuição de forma e costuras. Experimentos com varredura após a última redistribuição reduziram entradas, mas elevaram o alongamento P99 acima de 2× em vários cenários. Avaliar o percurso da pega e a resolução de contato mantendo a estabilidade da malha, depois consolidar a comparação, capturas, regressão e ZIP.
