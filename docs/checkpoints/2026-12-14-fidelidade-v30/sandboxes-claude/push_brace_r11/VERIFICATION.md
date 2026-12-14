# Verificação pedida pelo autor (2026-12-12)

Sandbox genérico de empurrão, Godot 4.7.2, GodotPhysics3D. Critério de
deslocamento útil de 0,03 m intacto. Nenhum número abaixo é estimado: todos
saíram dos trials headless registrados em `verify_cap.log` e
`verify_hz120.log`.

## Instrumentação e mudanças de código

- `sandbox/sandbox.gd`: contadores somente de leitura no eixo Z (eixo de
  rotação sagital, com X = frente e Y = cima). Para cada passo-junta, registra
  se `kp > I_eixo * omega_cap^2`, a fração de passos-junta limitados, quantas
  juntas distintas foram limitadas ao menos uma vez, a razão média
  `kp_efetivo/kp_pedido` e o detalhe por junta. O controle não foi alterado.
- `sandbox/sandbox.gd`: massa do pé virou configuração (`foot_mass`, padrão
  1,2 kg) para testar razões de massa tronco:pé menores a 120 Hz. Com o padrão,
  a construção é a mesma de antes.
- `verify.gd` / `verify.tscn`: runner das duas verificações. No modo 120 Hz,
  define `Engine.physics_ticks_per_second = 120` antes dos trials e aplica
  `solver_iterations` via
  `PhysicsServer3D.space_set_param(..., SPACE_PARAM_SOLVER_ITERATIONS, ...)`,
  conferindo o valor lido de volta em cada configuração.

Comandos:

```bash
godot --headless --fixed-fps 240 --path . res://verify.tscn -- --mode=cap
godot --headless --fixed-fps 120 --path . res://verify.tscn -- --mode=hz120
```

Antes de rodar, foi verificada a contenção: esperou-se uma janela sem outro
processo Godot ativo. Nenhum processo foi encerrado por esta verificação.

## 1. O teto de ganho contamina o H0? Sim — especialmente em ×4 e ×8

Condições: 240 ticks/s, `solver_iterations=16`, `load_k=3118 N/m` (o valor
calibrado do benchmark), trial completo de 6 s, 12 juntas, 17.292
passos-junta sagitais por configuração.

| k_ang | desloc. útil (m) | juntas sagitais limitadas ao menos 1× | passos-junta limitados | fração limitada | razão média kp efetivo/pedido |
|---:|---:|---:|---:|---:|---:|
| ×0,5 | 0,0104 | 2/12 | 2.882/17.292 | 16,67% | 0,929 |
| ×1 | 0,0132 | 2/12 | 2.882/17.292 | 16,67% | 0,881 |
| ×2 | 0,0148 | 8/12 | 10.104/17.292 | 58,43% | 0,752 |
| ×4 | 0,0131 | 11/12 | 15.851/17.292 | 91,67% | 0,431 |
| ×8 | 0,0133 | 12/12 | 17.292/17.292 | 100,00% | 0,251 |

Detalhe por junta:

- Em ×0,5 e ×1, só os dois tornozelos são limitados, em 100% dos passos.
- Em ×2, tornozelos, cotovelos, quadris e coluna são limitados em 100% dos
  passos; `knee_l` em 17/1.441 passos. Ombros, joelho direito e pescoço não
  são limitados.
- Em ×4, todas as juntas exceto o pescoço são limitadas em 100% dos passos.
  Razões médias `kp_efetivo/kp_pedido`: tornozelos ~0,070, cotovelos 0,265,
  coluna 0,396, quadris 0,470, joelhos 0,505, ombros 0,578, pescoço 1,000.
- Em ×8, as 12 juntas são limitadas em 100% dos passos. Razões médias:
  tornozelos ~0,035, cotovelos 0,132, coluna 0,198, quadris 0,235,
  joelhos ~0,253, ombros 0,289, pescoço 0,925.

### Veredito sobre o H0

**A insensibilidade do H0 não pode ser aceita como evidência física limpa.**
O teto comprime fortemente a varredura: em média simples entre juntas, ×4
entrega só 43,1% do kp pedido e ×8 só 25,1%. Portanto, a curva plana em
×4/×8 pode ser artefato do teto, exatamente como o autor suspeitou. O
resultado válido é mais estreito: *neste controlador corrigido, com este teto*,
subir `k_ang` não aumenta o deslocamento. Para testar a física sem essa
contaminação seria preciso uma formulação estável que entregue de fato os
ganhos sagitais pedidos, ou registrar e analisar o kp efetivo por junta como
variável independente.

## 2. 120 Hz é viável com mais iterações ou pé mais pesado? Não nas configurações testadas

Condições: 120 ticks/s, `load_k=3118 N/m`, trial completo de 6 s. “Explodiu”
usa o critério já existente no sandbox (separação de junta > 50 mm ou
velocidade > 15 m/s). Como todos explodiram, o deslocamento é registrado só
para completude e não deve ser interpretado como desempenho válido.

| solver_iterations | massa/pé (kg) | razão tronco:pé | desloc. (m) | desliz. pés (mm) | separação máx. junta (mm) | erro pelve (mm) | erro juntas (°) | ω_max (rad/s) | estado |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 16 | 1,2 | 21,7:1 | 0,0141 | 1.149,5 | 455,9 | 244,1 | 72,68 | 659,9 | explodiu |
| 32 | 1,2 | 21,7:1 | 0,0174 | 981,0 | 408,2 | 239,3 | 70,39 | 686,5 | explodiu |
| 64 | 1,2 | 21,7:1 | 0,0018 | 1.161,4 | 453,6 | 388,4 | 72,35 | 1.055,0 | explodiu |
| 16 | 2,4 | 10,8:1 | 0,0196 | 834,6 | 164,7 | 315,5 | 74,23 | 303,2 | explodiu |
| 16 | 4,8 | 5,4:1 | 0,0188 | 863,2 | 88,3 | 363,9 | 74,56 | 312,7 | explodiu |
| 32 | 2,4 | 10,8:1 | 0,0038 | 867,0 | 181,8 | 325,1 | 76,05 | 455,1 | explodiu |
| 64 | 4,8 | 5,4:1 | 0,0149 | 421,1 | 98,7 | 336,8 | 75,01 | 305,2 | explodiu |

### Veredito sobre 120 Hz

**120 Hz não sustentou a postura em nenhuma configuração testada.**
Subir `solver_iterations` de 16 para 32 ou 64 não resgatou o sistema.
Quadruplicar a massa do pé (1,2 → 4,8 kg; razão tronco:pé 21,7:1 → 5,4:1)
reduziu a separação máxima de junta (455,9 → 88,3 mm com 16 iterações), mas
continuou muito acima do limiar de explosão de 50 mm, com deslizamento de
centenas de milímetros e erro médio de juntas em torno de 75°. A combinação
64 iterações + pé de 4,8 kg também explodiu (separação 98,7 mm, deslizamento
421,1 mm).

Isso não prova que 120 Hz seja impossível em qualquer formulação; prova que,
neste sandbox e nestas variantes, nem mais iterações nem pé mais pesado
bastam. A solução vencedora a 240 Hz, portanto, não deve ser assumida
portável para 120 Hz sem re-derivar ganhos/formulação para essa taxa.

## Arquivos

- `verify_cap.log` — saída completa da varredura do teto (JSON por trial).
- `verify_hz120.log` — saída completa dos testes a 120 Hz (JSON por trial).
- `verify.gd`, `verify.tscn` — runner reproduzível das verificações.
- `FIXES.md` — correções anteriores + nota desta verificação.
