# RELATORIO NOITE R23 — BLUSH/BOCHECHA KIMI blow (2026-12-17)

Agente: Kimi/Cline. HEAD lido antes de qualquer edição:
`44d83dd` (`rose/menu-v2`), commit “Rodada 22 noite (Kimi): saliva retirada
fio/sheen mais legiveis (ganho visivel no zoom) + relatorio”. Sem commit e sem
push. A árvore já continha arquivos não rastreados de importação/diagnóstico;
nenhum deles foi editado.

## 1. Referências e defeitos restantes lidos

- Relatórios lidos na ordem pedida: `RELATORIO_NOITE_R21_VISUAL_KIMI.md` e
  `RELATORIO_NOITE_R22_SALIVA_KIMI.md`.
- Referências visuais relidas: `folha_d9988248.jpg` e `folha_5edcd3fc.jpg`.
  Ambas mostram blush rosado largo e contínuo sobre bochechas e nariz e
  bochecha cheia.
- A R20 também foi consultada: seu passo revertido era blush alfa 0,55 e
  bochecha +4 mm. Esta rodada usa um salto deliberadamente maior, sem repetir
  aquele micro-ajuste.
- O ANTES confirmou blush claro e restrito sob os olhos. O selo pálido da R21 e
  a saliva/sheen da R22 foram preservados e não entraram no escopo da edição.

## 2. Mudança visual única e bounded

Arquivos de código alterados:

1. `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (+6/−6):
   - cor do blush `(0,99; 0,58; 0,56)` → `(0,99; 0,42; 0,44)`;
   - alfa `0,44` → `0,82`; expoente radial `1,4` → `1,15`;
   - elipses das bochechas `0,074/0,046` → `0,082/0,058 m`;
   - ponte do nariz `0,050/0,031` → `0,058/0,044 m`;
   - deslocamento para dentro `0,020` → `0,028 m`, após a primeira leitura do
     zoom, para conter o rosado longe do cabelo/fundo sem perder a faixa.
2. `DynamicInteraction/game/poses/hibana_blow_grossa.gd` (+1/−1):
   - `CHEEK_OUT_M` `0,048` → `0,056 m`: bochecha +8 mm por osso, o dobro do
     passo de +4 mm revertido na R20.

São os mesmos três decalques, o mesmo shader e os mesmos ossos já existentes.
Não houve novo nó, mesh, material, passe, textura ou fonte. Não se tocou em
selo/lábios da R21, saliva/sheen da R22, câmera, animação, H16, malha/GLB,
tamanho ou mira da peça.

## 3. Antes/depois e leitura da folha

Renders Godot 4.7.2, GL Compatibility/OpenGL3, llvmpipe, retrato 720×1280,
corpo masculino OFF e roupa OFF, mesma câmera/luz/fases. A sonda também gerou
t60/t75/t95 e a paisagem de guarda; a folha pedida contém t00/t50/t90.

- ANTES: `/home/codespace/blow-scratch/r23/render_antes/`.
- DEPOIS: `/home/codespace/blow-scratch/r23/render_depois/`.
- Folha retratos + zoom de rosto lado a lado:
  `/home/codespace/blow-scratch/r23/folha_r23_antes_depois_zoom_rosto.png`
  (1720×2056), montada e lida nas três linhas.
- Logs: `render_antes.log` e `render_depois.log`; ambos terminaram
  `[Folha] done`, sem `SCRIPT ERROR` ou `ERROR:`.

Leitura por célula:

- **t00:** o blush deixa de ser uma mancha clara sob os olhos e passa a formar
  uma faixa rosada forte, larga e contínua entre bochechas e nariz. A bochecha
  mantém silhueta estável; selo, glande, olhos e franja não mudam de posição.
- **t50:** o mesmo ganho é claro no fundo do ciclo. O arco pálido do selo, a
  haste, a boca e os fios permanecem no mesmo lugar; não há espículo ou blob
  novo sobre a boca.
- **t90:** a faixa continua legível na retirada. Sheen, ponte, fio e gota da
  saliva conservam geometria, posição e leitura da R22.

Delta de pixels com limiar RGB >12: t00 **69.468/921.600 (7,538%)**, t50
**65.310/921.600 (7,087%)** e t90 **71.663/921.600 (7,776%)**. O salto é muito
maior que o micro-ajuste revertido da R20. A contenção final reduziu o delta da
primeira variante sem perder a leitura. Resta um bleed suave do decalque fora
da silhueta junto ao nariz/cabelo, registrado nos defeitos restantes.

## 4. Números-guarda

Sonda R8 `medida_r8.gd`, oito fases, headless, saída 0 antes/depois. Logs:
`/home/codespace/blow-scratch/r23/medida_antes.log` e `medida_depois.log`; JSON
e bins em `medida_antes/` e `medida_depois/`. Comparação direta em
`comparacao_guardas.log`.

| Fase | Profundidade (mm) | Lateral (mm) | Língua→lábio (mm) | Dobra (°) | Passo máx. glande (mm) | Contato |
|---|---:|---:|---:|---:|---:|---|
| t00 | 44,5→44,5 | 0,5→0,5 | 13,9→13,9 | 4,2→4,2 | 5,4→5,4 | contato→contato |
| t25 | 86,2→86,2 | 0,2→0,2 | 18,1→18,1 | 11,3→11,3 | 7,1→7,1 | contato→contato |
| t45 | 126,0→126,0 | 0,0→0,0 | 30,0→30,0 | 11,4→11,4 | 7,1→7,1 | contato→contato |
| t50 | 127,9→127,9 | 0,0→0,0 | 30,3→30,3 | 11,4→11,4 | 7,1→7,1 | contato→contato |
| t60 | 120,1→120,1 | 0,0→0,0 | 30,3→30,3 | 11,3→11,3 | 7,1→7,1 | contato→contato |
| t75 | 86,4→86,4 | 0,1→0,1 | 28,9→28,9 | 11,3→11,3 | 7,1→7,1 | contato→contato |
| t90 | 52,6→52,6 | 0,3→0,3 | 19,8→19,8 | 9,3→9,3 | 6,2→6,2 | contato→contato |
| t95 | 46,6→46,6 | 0,4→0,4 | 15,9→15,9 | 5,7→5,7 | 5,5→5,5 | contato→contato |

Profundidade máxima **127,9 mm**, lateral máxima **0,5 mm**, ritmo **1,10 Hz**,
contato presente nas oito fases. Folgas do tubo e raios da glande também ficam
idênticos. As medidas de saliva conservam brilho, ponte e raio da gota; há
somente arredondamentos de 0,1 mm em fio/descida, como nas rodadas anteriores.

Todos os bins mantêm as contagens de vértices. Deslocamento máximo da peça:
**0,015184 mm**; braço: **0,001205 mm**; canal da garganta: **0,112378 mm**.
O enchimento ósseo intencional move pele da face até **7,710598 mm** e vértices
com peso compartilhado em `skin.lips` até **28,092499 mm** (t00; 23,614084 mm em
t90 e ≤7,723288 mm nas demais fases). Não há mudança de contagem nem malforma-
ção visível; o selo procedural e a boca permanecem alinhados na folha e as duas
suítes anatômicas passam. Esses deltas ficam declarados, não ocultados.

## 5. Testes exigidos

Godot 4.7.2 headless, após a mudança final, um processo por vez:

| Suíte | Saída | Resultado |
|---|---:|---|
| `internal_anatomy_test` | 0 | `RESULT PASS`; blow glande 62 mm, lateral 0 mm |
| `v4_contact_limit_test` | 0 | `RESULT PASS` |

Logs: `/home/codespace/blow-scratch/r23/teste_internal_anatomy.log` e
`/home/codespace/blow-scratch/r23/teste_v4_contact_limit.log`. Nenhuma asserção
foi alterada ou afrouxada.

## 6. Defeitos restantes vs referência, item a item

- **Selo/lábios pálidos:** o ganho da R21 permanece visualmente intacto em
  t00/t50/t90. Ainda não há o volume labial contínuo e esticado da referência;
  nenhum material, vértice ou transformação do selo foi editado nesta rodada.
- **Saliva:** o ganho da R22 permanece visível na retirada. As faixas ainda são
  mais gráficas/regulares que o filme irregular da referência e os fios do
  queixo continuam longos; nenhum parâmetro de saliva foi tocado.
- **Blush/bochecha:** agora há salto claro para a faixa larga, rosada e contínua
  em bochechas+nariz, e a bochecha recebeu +8 mm por osso. A pintura ainda não
  reproduz exatamente o traço da referência e o decalque deixa bleed suave fora
  da silhueta junto ao nariz/cabelo; a leitura de volume continua estilizada.
- **Língua:** a ponta continua sem leitura clara na câmera de retirada; guarda
  de t75 preservada em 28,9 mm. Nenhum osso ou geometria de língua foi movido.
- **Entrada da peça:** profundidade máxima preservada em 127,9 mm e contato nas
  oito fases. Não houve redução de tamanho, nova escala ou mudança de mira.
- **Franja/mecha:** o cabelo continua diferente do recorte da referência.
  Malha/fonte intactas; o antes/depois não mostra mudança de posição.
- **Rosto/olhos:** olhos grandes e expressão permanecem diferentes do traço da
  referência. Nenhum vértice foi editado manualmente e nenhum osso/material
  ocular foi tocado; não apareceu rosto deformado nas capturas.
- **Tronco/seios/cintura:** composição e orientação continuam diferentes da
  referência. H16, pose do tronco e câmera não foram alterados.
- **Masculino à esquerda:** corpo masculino e transformação não foram
  modificados; a captura paisagem de guarda também foi gerada.
- **Glande/haste:** textura, normal, escala e dobra não foram tocadas. Os bins
  da peça variam no máximo 0,015184 mm e as medidas de contato são idênticas.

## 7. Custo, limites e encerramento

- Custo: não exibido. Não houve novo nó, mesh ou passe e nenhuma medição de
  desempenho foi feita nesta rodada.
- Diff final de código: somente `pose_stage.gd` e `hibana_blow_grossa.gd`,
  +7/−7; `git diff --check` limpo. Sem commit e sem push.
- Não houve execução nem aprovação no Samsung Galaxy S25/Android. Testes verdes
  e folha local não equivalem a aceite no aparelho.
- Evidências e scripts ficam somente em `/home/codespace/blow-scratch/r23/`;
  o único arquivo novo no repositório é este relatório.
