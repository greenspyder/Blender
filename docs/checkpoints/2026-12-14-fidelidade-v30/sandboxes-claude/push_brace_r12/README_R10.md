# Rodada R10 — diagnóstico da deriva do deslocamento em 60 s

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. As tabelas saem do runner.

**Rodada só de diagnóstico.** Nenhum caso é candidato a solução, e o critério de sucesso
(intacto) não é avaliado aqui. A pergunta é uma só: **o que faz o deslocamento cair de ~0,030 m
(5 s) para ~0,018 m (60 s)** com os pés seguros (V1: 0,03024 → 0,02530 → 0,02154 → 0,01787 m)?

## Comando

```bash
godot --headless --fixed-fps 240 --path . res://bench/r10.tscn -- --load_k=3118
```

Saídas: `results/r10_240hz.md` (tabelas e veredito) e `results/r10_240hz_series.json` (todas as
amostras).

## Casos (todos com 60 s de empurrão)

| id | O que é | Status |
|---|---|---|
| P_Z4 | Z4, solver 16, sem âncora | Referência |
| V1 | Z4 + âncora do R9 (k20000, seg. 0,5, N8, ft_sign = +1, sinal da sondagem do R9) | **Inválido** pela auditoria do R9. Só diagnóstico: é o caso com pés seguros |
| H_PIN | Z4 + mãos presas à carga por `PinJoint3D` desde t_settle | **Contrafactual declarado.** Responde "e se as mãos não pudessem escorregar?" |
| S64 | Z4, solver 64 | Por último. O solver é restaurado ao fim do trial |
| K0 | Baseline padrão, 6 s | Controle de restauração |

## O que é medido (amostra a cada 5 s após o início do empurrão)

1. **Decomposição telescópica, exata, da posição X da face da carga:**
   `face = pés + (pelve − pés) + (ombros − pelve) + (mãos − ombros) + (face − mãos)`.
   A soma das partes é igual à variação da face por construção. O relatório confere isso como
   sanidade da medição. Assim dá para separar:
   - **pés:** deslizamento dos pés;
   - **pernas:** o corpo recua sobre pés parados (pelve − pés);
   - **tronco:** os ombros recuam em relação à pelve (coluna);
   - **braços:** as mãos se aproximam dos ombros (dobram, ou escorregam na face e mudam o ângulo);
   - **contato:** a mão penetra ou se afasta da face.
2. **Mãos na face:** a posição Y/Z de cada ponta de mão em relação à carga (escorregamento ao longo
   da face) e as forças normal e tangencial do contato mão-carga, com util (μ = 1,0, atrito padrão
   dos dois corpos).
3. **Juntas:**
   - **erro de perseguição sagital** (assinado, em graus) contra o alvo, para as juntas com PD;
   - **deriva dos eixos travados pelo solver** contra a pose inicial: os três eixos no tornozelo
     rígido, os dois eixos fora do sagital nas dobradiças.
4. **Balanço de forças** (média de cada intervalo de 5 s): F_cpl, F_carga, ff, G = F_carga − F_cpl,
   ΣFn das mãos e ΣFn dos pés.
5. **Posições** da pelve e do tronco (x e y) e inclinação da pelve e do tronco ao longo do tempo.

## Regras de decisão (escritas antes de rodar)

1. **Sanidade:** a soma das partes precisa bater com a variação da face em ±0,5 mm. Senão, o caso é
   marcado como medição inconsistente.
2. **Atribuição** (intervalo de 5 a 60 s): a componente com pelo menos 50% da queda é a **causa
   principal**. Se nenhuma chegar a 50%, o relatório nomeia as duas maiores.
3. **Braços como causa principal:**
   - mão escorregou ≥ 10 mm na face → **as mãos escorregam**;
   - escorregou < 2 mm → **mãos paradas, a deriva está nas juntas dos braços ou no controle**;
   - entre 2 e 10 mm → ambíguo, e fica registrado assim.
4. **Contrafactual H_PIN:**
   - queda com mãos presas ≥ 50% da queda do P_Z4 → as mãos **não** são a causa;
   - < 20% → o escorregamento das mãos **é** a causa;
   - entre 20% e 50% → as mãos explicam parte.
5. **Juntas:**
   - erro de perseguição sagital variando ≥ 2° entre 5 e 60 s → **deriva de controle** naquela junta;
   - eixos travados derivando ≥ 2° → **deriva de restrição do solver** naquela junta.
6. **Se pés ou pernas forem a causa no V1:** isso contradiz o R9, onde o deslizamento estava contido.
   Nesse caso, a deriva está nas pernas sobre pés parados, e não no contato com o chão.
7. **K0** precisa reproduzir solver 16, 0,0132 m e 24,5 mm.

## Armadilhas

- **`PinJoint3D` criado em tempo de execução:** os caminhos `node_a` e `node_b` precisam ser
  definidos antes de `add_child`, com os corpos já na árvore. Há relatos de juntas montadas em
  runtime sem efeito quando isso não é respeitado. O H_PIN segue a ordem correta. Se o H_PIN mostrar
  as mãos se movendo em relação à carga, o pino não pegou, e o contrafactual é inválido.
- **Restrições de junta também derivam.** Solvers de velocidade (PGS) corrigem o erro de posição
  com estabilização do tipo Baumgarte. Sob carga contínua, isso pode deixar erro residual ou
  crescente. Por isso a deriva dos eixos travados é medida diretamente.
- **A decomposição é só em X**, a direção útil. Movimento vertical das mãos aparece indiretamente,
  em "braços", porque muda o ângulo do braço. A coluna de Δy da mão separa os dois.

## Fontes

- Havok — *How Havok's Constraint Solver Works: PGS, Baumgarte Stabilization* (separação de junta
  sob carga; correção de erro de posição proporcional a dt² e dt).
  https://www.havok.com/blog/how-havoks-constraint-solver-works-pgs-baumgarte/
- Optimization, Optimal Control, and RL for Robotics — seção sobre *constraint drift* (erros de
  posição e velocidade se acumulam ao longo dos passos). https://arxiv.org/pdf/2610.32538
- NVIDIA PhysX — *1d Constraint Formulation* (multiplicador de Baumgarte contra a deriva).
  https://nvidia-omniverse.github.io/PhysX/physx/5.5.0/_downloads/f27bad5e4b631dc274a41ecf77568a49/constraintFormulation.pdf
- Weinstein, Teran, Fedkiw — pré-estabilização de juntas sem Baumgarte.
  https://math.ucdavis.edu/~jteran/papers/WTF06.pdf
- Godot — `Joint3D` (`node_a`/`node_b`, `solver_priority` só no GodotPhysics) e `PinJoint3D`.
  https://docs.godotengine.org/pl/4.x/classes/class_joint3d.html
- Fórum Godot — junta presa em tempo de execução sem efeito (armadilha de montagem).
  https://forum.godotengine.org/t/how-do-i-properly-attach-a-node-b-to-a-pinjoint2d-during-runtime/146406
- Unity — Ragdoll stability (o solver de juntas não consegue manter os corpos juntos sob força
  grande, e isso gera estiramento). https://docs.unity3d.com/ru/Manual/RagdollStability.html
