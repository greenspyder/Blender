# Sintonia local blow_grossa — contorno labial, três rejeições

Data: 2026-12-22. Base: `4b82babf`, branch `rose/blow-sintonia-local`.
Escopo: somente `RIM_S`, `RIM_CAM` e `RIM_OUT`, já expostos pelo palco.
Nenhum arquivo do jogo foi alterado; as variantes foram aplicadas por ambiente.

## Método comum

Godot 4.7.2, GL Compatibility, llvmpipe/Xvfb, `pose_stage.tscn` e
`blow_grossa`. Mesma câmera, luz e sequência `t=0,05/0,30/0,62/0,95/1,40/2,20/2,73`.
Foram reutilizados o palco, os canais e os pontos de sondagem locais da cadeia.
A sonda temporária mediu os 64 setores da borda interna do toro desenhado
contra a linha central e o raio local da peça desenhada.

- `gap = raio_interno_do_rim - raio_local_da_haste`, em mm.
- `cobertura`: porcentagem dos setores com `|gap| <= 2 mm`.
- `MAE/RMS`: erro absoluto médio/quadrático de `gap`, em mm; menor é melhor.
- Profundidade e lateral vêm de `_canal_state`; o rosto neutro usa a pose `base`.
- Cada rodada gerou folha A/B de 1080×852. A
  [folha compacta das três rodadas](FOLHA_SINTONIA_LOCAL_2026-12-22.jpg)
  tem 520×1266 e 119.439 bytes. As folhas temporárias grandes não foram versionadas.

## Antes/depois por rodada

Médias cobrem as sete fases. As colunas funda/retirada mostram
`cobertura % / MAE mm`; a decisão exige número e imagem, não apenas um deles.

| Rodada | Parâmetros (`S/CAM/OUT`) | Cobertura média | MAE médio | RMS médio | Funda t=1,40 | Retirada t=0,95 | Decisão |
|---|---|---:|---:|---:|---:|---:|---|
| Base | `1,00 / 0,22 / 0,010` | 0,00% | 19,921 mm | 21,050 mm | 0,0% / 23,86 | 0,0% / 13,16 | referência |
| R1 | `1,60 / 0,22 / 0,010` | 16,93% | 9,897 mm | 11,664 mm | 6,2% / 12,13 | 28,1% / 5,93 | **rejeitada**: arco inferior grande e solto |
| R2 | `1,35 / 0,10 / 0,006` | 9,14% | 12,276 mm | 13,703 mm | 0,0% / 16,17 | 28,1% / 5,55 | **rejeitada**: arco menor, mas ainda solto do rosto |
| R3 | `1,45 / 0,00 / 0,020` | 7,81% | 13,811 mm | 15,346 mm | 0,0% / 17,78 | 20,3% / 6,41 | **rejeitada**: contorno destacado; pior que R1/R2 na folha |

A métrica radial melhorou nas candidatas, mas a cobertura funda ficou em
0% nas R2/R3 e a folha mostrou regressão visual nas três. Portanto não houve
ganho interno confirmado. R2 e R3 foram duas rodadas consecutivas sem ganho;
depois da terceira rodada obrigatória, a condição de parada foi atendida.
Nenhuma piora foi commitada.

## Guardas

- Profundidade na funda: **125,93 mm** na base e nas três candidatas.
- Profundidade na retirada: **45,90 mm** na base e nas três candidatas.
- Lateral: **0,00 mm** em todas as sete fases e variantes.
- Rosto neutro: **0 pixels alterados** nas três comparações; os quatro JPEGs
  ficaram byte-idênticos, SHA-256
  `1a37a023b000b0854a3aebfd61245f80e49169b56bc8337b30b7299b1f8b8236`.
- `blow_opening_contact_test`: `FAILURES 0`, exit 0, na base intacta.
  Este resultado não transforma nenhuma variante rejeitada em aprovada.

## Resultado e limites

Sem commit de código, sem push de ganho e sem integração em `rose/menu-v2`.
A branch recebe somente esta documentação e a folha compacta. O residual fica
registrado: aumentar o toro reduz o erro radial, mas expõe um arco labial solto;
os parâmetros atuais não resolvem conjuntamente cobertura e leitura visual.
Não houve execução no Android/Galaxy S25 nem aprovação da experiência.
