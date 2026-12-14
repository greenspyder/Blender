# Alterações feitas DEPOIS da primeira execução (transparência)

Critérios e limiares (criteria.json) NÃO foram alterados. Hash conferido em cada resultado.

## 1. Correção de bug — bojo de volume nunca era aplicado (espelho e porte Godot)
- Sintoma na 1ª execução: M e M_nb deram números idênticos; amplitude do bojo = 0 em todos os quadros.
- Causa: (a) o anel do bojo ficava inteiro na zona que encara a massa vizinha, que a máscara lateral zera;
  (b) o conjunto usado para estimar o volume (raio 0.6 R0 em volta do ponto da costura) cobria só 57 de 275
  vértices que o campo de abertura move.
- Correção (implementa a intenção original — compensar o volume deslocado): numerador = vértices que encaram
  a vizinha (N·u_vizinha > -0.25); bojo com peso FIXO por vértice na borda ao redor da costura
  (N·u_vizinha entre -0.7 e 0.2, perfil 16x²(1-x)²), denominador pré-calculado em repouso.
- Limiares e parâmetros de cenário (diâmetros, velocidades, jiggle, impulsos, Le, margem) inalterados.

## 2. Variante pós-hoc rotulada (NÃO entra no veredito)
- `M` com Le = 1.0·w (em vez de 2.0·w) para medir o efeito do alcance da onda de proa na recuperação.
  Arquivos com sufixo `_posthocLe1`. Serve só como diagnóstico para a recomendação.
