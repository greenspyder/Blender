# Rodada R6 — esferas grandes × dobradiças

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. A tabela completa sai do runner. Os números citados como "R5" vêm da sua rodada
anterior (240 Hz, load_k = 3118 N/m).

## Comando

```bash
godot --headless --fixed-fps 240 --path . res://bench/r6.tscn -- --load_k=3118
```

Saídas: `results/r6_240hz.md` (tabela, resumo e assimetria) e `results/r6_240hz.csv`.

## Desenho da rodada

São 15 casos, todos executados, sem portão guloso. Critério intacto: deslocamento ≥ 0,030 m,
v_rms da carga ≤ 0,010 m/s, ω_max ≤ 3,0 rad/s na janela final e deslizamento ≤ 5,0 mm.

| Grupo | Casos | Configuração |
|---|---|---|
| Referência | P2 | esferas r = 25 mm + ff 0,75 (= P2 do R5) |
| Combinação principal | X1–X3 | r = 25 + dobradiças, ff {0,85; 1,0; 1,15} |
| Raio maior | Y1–Y2 | r = 35 + dobradiças, ff {0,85; 1,0} |
| Rígido × esferas grandes | Z1–Z4 | tornozelo rígido + r = 25 + dobradiças em joelho/cotovelo; ff {0,85; 1,0} × k_lin {×1; ×2} |
| Assimetria (diagnóstico extra) | D1 | igual a X2, mas com o lado direito criado antes do esquerdo |
| Solver (por último) | S1, G4 | S1 = melhor X/Y escolhido pela regra abaixo, com solver 32; G4 = referência do R5 |
| Controle | K0 | baseline padrão (caixa) depois dos casos de solver 32: confere a restauração |

Registrado por caso, como antes: deslocamento útil, deslizamento no empurrão e na acomodação
por pé, **razão de assimetria entre os pés e lado pior**, creep, inclinação do pé, valor de
`solver_iterations` lido no início do trial, v_rms, ω_max e o corpo que o atinge, F_cpl, F_carga,
F_abs, saturação e estado.

### Diferença declarada nos casos Z

Os casos R1–R9 do R5 tinham o tornozelo rígido **sem** dobradiças em joelho e cotovelo. Os Z1–Z4
têm o tornozelo rígido **com** dobradiças em joelho e cotovelo. Assim, a única diferença entre Z e X
com o mesmo ff é travar também o eixo sagital do tornozelo. É isso que responde se o rígido é
redundante.

### Geometria do raio de 35 mm (declaração)

Os centros das esferas ficam nos mesmos cantos de antes, (±0,11; ±0,04) m, com a base de cada
esfera alinhada à sola. Com o pé plano, os pontos de contato ficam no mesmo lugar para qualquer
raio, então o polígono de apoio não muda. O pé (caixa visual) mede 0,24 × 0,07 × 0,10 m.

- r = 25 mm (já usado no R5) passa 15 mm da borda da caixa, nas laterais e nas pontas.
- r = 35 mm passa 25 mm. O centro da esfera fica na altura do centro do pé e o topo encosta no
  topo da caixa.
- **35 mm é o maior raio viável com este layout.** Acima disso a esfera passa da altura do pé.
  Para ir além, seria preciso mover os centros para dentro, o que encolhe o polígono de apoio e
  confunde o teste.
- O que o raio muda de fato: quando o pé inclina θ, o ponto de contato de cada esfera anda r·sen θ
  em direção à borda. Esferas maiores "rolam" mais por grau de inclinação.

## Regras de decisão (escritas antes de rodar)

- **Combinação viva** se algum X/Y passar. Senão, viva se algum X/Y sem jitter tiver
  deslocamento ≥ 0,030 m com deslizamento abaixo de 11,9 mm (o melhor do R5, G4).
- **Raio esgotado em 25 mm** se Y não reduzir o deslizamento em pelo menos 20% contra X no mesmo
  ff.
- **Rígido redundante** se nenhum Z for melhor que o X de mesmo ff em deslizamento sem perder
  deslocamento. Se Z for melhor, o eixo sagital do tornozelo ainda contribui para o deslizamento.
- **Solver vivo** se S1 reduzir o deslizamento em pelo menos 30% contra o caso de origem sem cair
  abaixo de 0,030 m.
- **Regra de escolha de S1** (no código, `_pick_best`): entre X1–X3 e Y1–Y2 sem jitter nem
  explosão, (a) o que passa com menor deslizamento; senão (b) o de menor deslizamento com
  deslocamento ≥ 0,030 m; senão (c) o de maior deslocamento.
- **Assimetria:** se o pé pior trocar de lado entre X2 (E→D) e D1 (D→E), a assimetria é viés de
  ordem do solver, um achado nomeado e não física. Se o lado for o mesmo, a causa é geométrica ou
  de controle.
- **Controle K0** precisa reproduzir o T0 do R4 (0,0132 m; 24,5 mm) com solver lido = 16. Se não
  reproduzir, a restauração falhou e os casos depois de S1 ficam invalidados.

## Armadilhas (pesquisa + rodadas anteriores)

1. **`solver_iterations` é parâmetro do espaço e persiste.** O sandbox agora guarda o valor anterior,
   restaura em `_exit_tree` e registra o valor lido em cada trial. Mesmo assim, os casos com solver
   32 rodam por último, e K0 confere a restauração.
2. **Gauss-Seidel distribui o erro conforme a ordem dos contatos.** Isso pode gerar assimetria
   esquerda/direita num corpo simétrico. O caso D1 existe para separar isso de causa física.
3. **Atrito não é alavanca** (R5: P5/P6 iguais a P0). O atrito é por corpo no Godot, e o limite
   de Coulomb nunca esteve ativo: a força tangencial ficou muito abaixo de μN.
4. **ff ≥ 1,0 é feedforward baseado em modelo** (usa a rigidez conhecida da carga). No produto,
   troque pela força de contato medida.
5. **Escala de formas não é suportada**, então não há esfera achatada. O raio é o único parâmetro
   de forma testado nesta rodada.

## Estado das hipóteses antes desta rodada (medido no R5)

- Vivas: esferas r = 25 (deslizamento 15,5 mm; 0,0290 m) e dobradiças (inclinação do pé 77° →
  3,4°; com solver 32, 11,9 / 2,2 mm e 0,0281 m).
- Tornozelo rígido: 0,0311 m com 14,7 mm (ff 1,0, k_lin ×2). Troca deslocamento por deslizamento,
  sem passar.
- Eliminadas: atrito, CoM seguidor (C1 reprova isolado com jitter), âncora na acomodação (o
  deslizamento do empurrão continua).

## Fontes

- Godot — `PhysicsServer3D.SpaceParameter` (`SOLVER_ITERATIONS`: mais iterações, colisões e
  restrições mais precisas, mais CPU).
  https://straydragon.github.io/godot-csharp-api-doc/4.3-stable/main/Godot.PhysicsServer3D.SpaceParameter.html
- Godot — `PhysicsServer3D` (o espaço é um mundo de simulação autocontido com parâmetros próprios).
  https://docs.godotengine.org/cs/4.x/classes/class_physicsserver3d.html
- Tonge, Benevolenski, Voroshilov — *Mass Splitting for Jitter-Free Parallel Rigid Body Simulation*
  (o PGS distribui o resíduo pela ordem dos contatos). https://history.siggraph.org/?p=110584
- Andrews, Erleben, Teichmann — *Constraint reordering for iterative multi-body simulation*.
  https://core.ac.uk/download/269291941.pdf
- Columbia — *ROSI* (Gauss-Seidel não preserva simetria em impacto).
  https://www.cs.columbia.edu/cg/rosi/rosi.pdf
- Poulsen & Niebe — convergência do PGS em contato com atrito.
  https://dspace5old.zcu.cz/bitstream/11025/10868/1/Poulsen.pdf
- MathWorks — *Use Contact Proxies* (esferas na base dos pés).
  https://www.mathworks.com/help/sm/ug/use-contact-proxies.html
- Unity — Joint and Ragdoll stability (travar eixo com limite zero).
  https://docs.unity.com/en-us/engine/6000.3/manual/physics-section/physics-overview/ragdoll/ragdoll-stability
- Godot — `PhysicsMaterial` (atrito por corpo, regra do rough).
  https://docs.godotengine.org/en/4.0/classes/class_physicsmaterial.html
