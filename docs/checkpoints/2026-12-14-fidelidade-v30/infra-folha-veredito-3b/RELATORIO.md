# Relatório — infra 3b: calibração por largura + passe ID real preparado

Scratch, sem integração/commit/push, `proj-hibana`/protegidos intocados,
orquestrador fora. Baixa prioridade declarada: nenhum render do corpo foi
executado nem travado; Godot estava ocupado por frentes prioritárias
(perna/braços/mãos/rosto) durante toda a frente. Demo sintética infra3 ≠
print do jogo; Lucas/PC/S25 segue portão final; peito H16 não foi tocado.

## Fontes conferidas (01_fontes)

Originais infra3 por sha256 integral: RELATORIO
`0ab5ac9a40337be0f52119437269a0810e079dc070e24ec3cc1ec871327c9957`, folha
demo `abe203fb27047c3437dab405b9be0d20610fc82c8420194196a25782a53a9d5b`,
spec C2 `1d9d6e87337c30139936aebd89a225b3d999fd21f102fc4bfbeb0c36b2b35daf`,
PASSE_ID_GODOT `2f7d8b1e97a7f5f25c92468287f6df9928ed6c83693d8906b5034eb63d419d87`;
manifesto original íntegro **31/31**.

## Calibração estratificada por largura visível (02_largura)

Desenho: estratificação pós-hoc da amostra infra3 (32 jobs com ID, 28
válidos, 4 inválidos) por largura = 2×EDTmax da pegada visível.
Re-renderizou só a figura procedural (sem comparador, sem Godot, nice 19,
retomável por tentativa — a 1ª execução foi morta com 20/32 e retomou do
cache, sem recomeçar). `foot_px` recomputado conferiu igual ao original
em todas as válidas (assert no script). Entregue/peak vêm do original.

| largura (2×EDTmax) | n | entregue | taxa | IC95 Wilson | peak mediano |
|---|---|---|---|---|---|
| 2,0 | 17 | 6 | 0,353 | [0,173, 0,587] | 0,0 |
| 2,828 | 4 | 4 | 1,0 | [0,510, 1,0] | 0,279 |
| 4,0 | 5 | 5 | 1,0 | [0,566, 1,0] | 0,461 |
| 6,325 | 2 | 2 | 1,0 | [0,342, 1,0] | 0,708 |

Cruzado d_vis × largura: d_vis 8–13 com largura <3 entregou 1/8 (0,125);
d_vis ≥13 com largura <3 entregou 9/12 (0,75); d_vis ≥13 com largura ≥3
entregou 7/7. Todas as 11 falhas têm largura exatamente 2,0 — inclusive
com d_vis até 17,77 (fita fina comprida: braço sx1,10 costas). Por
categoria em largura 2–3: borda 9/18, pele 1/3 (pele segue inconclusivo,
n=4 no total). Leitura: **largura separa o que d_vis mistura** — acima de
2,0 a amostra entregou 11/11; em 2,0 entregou 6/17 e o peak mediano é 0.
Mas largura 2,0 não é falha certa (6 entregues, peaks até 0,152): dentro
da fita fina, comprimento/contraste ainda decidem. Largura é quantizada
nesta amostra (2 / 2,828 / 4 / 6,325) e 2×EDTmax tem viés ~+1px vs
2×EDTmax−1 (registrado por tentativa). **Não fecha C2**: n/faixa ≪ 20, IC
largo, estratificação pós-hoc — limiar de largura confiável exige desenho
próprio n≥20/faixa×categoria em janela exclusiva, estratificando por
largura desde o desenho (não só d_vis).

## Passe de ID real: preparado, pendente (03)

`RECEITA_PASSE_ID_REAL.md` transforma a spec infra3 em sequência
executável em janela livre futura (pré-condições, passe ×16/MSAA OFF,
conferência offline, E/D por pose assimétrica, par idêntico, defeito
plantado) e `scripts/conferir_passe_id.py` confere o 1º `.id.png` real
sem Godot: codificação x16/cru/auto declarada, valores ⊆ 0..12, IoU
silhueta cor×ID ≥ 0,90 (pega `body_010*` oculto/hide errado), regiões
esperadas, centroides E/D (reporta, não reprova por lado — convenção de
câmera varia). **Render real NÃO executado** — pendente declarado, sem
competir com as frentes prioritárias.

## Adoção do manifesto (03, sem tocar frentes prioritárias)

`ADOCAO_MANIFESTO.md` + `out/manifesto_exemplo.json` +
`scripts/validar_manifesto_estrito.py`: a frente prioritária copia o
snippet para dentro dela quando montar a folha. O validador estrito chama
o validador infra3 sem forkar e acrescenta o que ele não cobrava: motivo
obrigatório do sem-equivalente, célula com imagem **e** ID, vistas não
vazias, hide exatamente `dress_001*`+`panties_001*`.

## Testes (04_testes): 21/21

Exemplo de adoção válido; 9 negativos de manifesto recusados (hide
body_010/incompleto, com roupa, DIAG, sem V30 nem declaração,
sem-equivalente sem motivo, célula sem ID/ausente, vistas vazio);
conferidor de ID positivo x16 e cru + 4 negativos (rótulo 13, shape,
região esperada ausente, ID vazio); veredito/2 aprovado sem ID recusado,
com ID válido, `to_review` por hash de ID mudado; sanidade da largura
(soma 28, entregue total 17 = infra3).

## Limites honestos e aprendizado

- C2 continua aberto; largura é o eixo certo para o próximo desenho, mas
  esta amostra não declara limiar (pós-hoc, quantizada, n pequeno).
- Passe de ID real, folha com V30/jogo e julgamento visual: pendentes de
  janela exclusiva; nada aqui é print do jogo.
- Checkpoint provado na prática: execução morta em 20/32 retomou do
  cache por tentativa e o plano conferiu hashes antes de refazer.
- Armadilha registrada: faixa de largura larga (2–3) escondia o salto
  entre 2,0 e 2,828 — estratificar pelo valor exato quando a medida é
  quantizada, sem transformar isso em limiar declarado.
