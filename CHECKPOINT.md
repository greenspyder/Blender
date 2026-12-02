# ROSE 1.4.9.1 · Final Cloth Contact Integration

Base estável `7c42147aa285f5c397257ca6f2e54ea3a6cfe4d2`. [Continuidade da 1.4.9](https://github.com/greenspyder/Blender/blob/7c42147aa285f5c397257ca6f2e54ea3a6cfe4d2/CHECKPOINT.md)

## Recuperação e baseline

A branch 1.3.5.2.1 permaneceu em `e0337c03`. Foram recuperados os protótipos e logs locais. Na blusa da BUBUROSTO, os 168 pontos penetrados do gesto lento estavam dentro de um volume têxtil. A correção adicional concentrada na borda da célula reduziu os quadros afetados de 31 para 23, mas elevou a razão P99 das arestas de 1,17 para 1,85. Distribuir a pressão pela vizinhança preservou melhor as arestas. Essa variante ainda mantinha os 31 quadros afetados na versão antiga.

Na 1.4.9, a sonda da cena principal, com a BUBUROSTO e toque emulado, mediu 61/3872 amostras visuais acima de 5 mm no gesto lento, 425/4000 no rápido e 315/3872 na queda. Os quadros afetados foram 23/32, 32/32 e 32/32. Os picos foram 24,99, 56,34 e 31,19 mm. A sonda detalhada reproduziu esses resultados com Godot 4.7.2. A opção adicional mede os nós do reticulado, persistência por fase, deformação média absoluta das arestas e deslocamento máximo. Um nó interior do reticulado pode estar dentro do corpo mesmo quando a superfície desenhada está livre.

Comando a partir de DynamicInteraction/game

```sh
godot --headless --fixed-fps 60 -s res://tests/cloth_skin_sweep_test.gd -- buburosto base integration
```

Próxima etapa: comparar a resposta localizada do tecido, conferir integridade, custo e capturas pareadas antes de empacotar.

## Contato integrado e medição local

Na 1.4.9, a sonda triangular encontrou 425/425 amostras penetradas do arraste rápido já dentro das cápsulas, 309 delas junto às coxas. A projeção pela borda e difusão entre vizinhos baixou a contagem para 351, mas manteve todos os 32 quadros afetados e elevou o pico. A distribuição mais intensa também aumentou o estiramento. Por isso a intervenção final altera a direção e a superfície de projeção disponíveis ao XPBD.

Cada peça pode selecionar um invólucro convexo para o tecido solto. Os extremos da pele apresentada definem planos no espaço normalizado de cada osso. O reajuste da caixa acompanha a pose. O solver recorta o segmento entre duas poses contra os mesmos planos usados para resolver a penetração no fim do movimento. A correção mantém as componentes tangentes e continua a ser distribuída pelos pesos baricêntricos originais.

A calça usa nove direções (18 planos) e a blusa, treze (26 planos). Na calça, nove direções permitiram a saída do contato durante a sustentação e a soltura. Na blusa, acrescentar as diagonais melhorou a cobertura nos ombros. Os planos são preparados sob demanda e reutilizados até o próximo reajuste. A calibração é declarada nos recursos dessas duas peças. Não há novos nós do reticulado ou iterações do solver.

Nos três ensaios locais, as contagens passaram a 37, 156 e 266 amostras acima de 5 mm. Os quadros afetados foram 19, 10 e 32. A queda da blusa continua exigindo inspeção visual. Regressões, comparação de tempos, importação do pacote e publicação em andamento.
