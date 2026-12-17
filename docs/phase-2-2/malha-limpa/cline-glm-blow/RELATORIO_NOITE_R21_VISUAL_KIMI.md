# RELATORIO NOITE R21 — VISUAL KIMI blow (2026-12-17)

Agente: Kimi/Cline. HEAD lido antes de qualquer edição:
`ab8a8eb93d65b7a6229cac1a6eb1ce3bffc13b0c` (`rose/menu-v2`). Uma única
mudança visual de material, sem commit e sem push. A árvore já continha
arquivos não rastreados de importação/diagnóstico; nenhum deles foi editado.

## 1. Referência e leituras

- Única imagem de referência lida no início:
  `docs/phase-2-2/reference_frames/blow_novas/folha_d9988248.jpg`.
- Textos lidos na sequência pedida:
  `RELATORIO_NOITE_R20_VISUAL_BLOW.md` e
  `RELATORIO_CAMADA2_BLOW_ESSENCIA.md`.
- A referência pede lábios pálidos selando a haste. O render ANTES mostrava,
  em t50 e t75, uma linha/arco vermelho da superfície `skin.lips` separada do
  anel pálido. Esse foi o único defeito escolhido.
- Os micro-ajustes revertidos da R20 (saliva/sheen, blush e bochecha) não
  foram repetidos.

## 2. Mudança aplicada

Arquivo único: `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (+2/−4).

Em `_override_skin_hair_albedo`, removida a dessaturação extra exclusiva de
`skin.lips` no blow (`R ×1,08; G ×0,52; B ×0,56`). Os lábios agora recebem o
mesmo `SKIN_ALBEDO_SCALE` das superfícies `skin.face.003` e `skin.face.004`.
É uma mudança de albedo, não de forma: o toro pálido do selo e todos os demais
materiais permaneceram intactos.

Não houve alteração de malha, fonte, GLB, vértice, rosto deformado, osso, H16,
câmera, animação, tamanho da peça, saliva, blush ou bochecha.

## 3. Antes/depois e leitura da folha

Renders Godot 4.7.2, GL Compatibility/OpenGL3, llvmpipe, retrato 720×1280,
corpo masculino OFF e roupa OFF, mesma câmera/luz/fases:

- ANTES: `/home/codespace/blow-scratch/r21/render_antes/`
  (`antes_ret_off_t50.png`, `antes_ret_off_t75.png`).
- DEPOIS: `/home/codespace/blow-scratch/r21/render_depois/`
  (`depois_ret_off_t50.png`, `depois_ret_off_t75.png`).
- Folha com retratos e zoom de boca lado a lado:
  `/home/codespace/blow-scratch/r21/folha_r21_antes_depois_zoom.png`
  (1720×1382), montada e lida nas duas linhas.
- Logs: `render_antes.log` e `render_depois.log`; ambos terminaram
  `[Folha] done`, sem `SCRIPT ERROR` ou `ERROR:`.

Leitura por célula:

- **t50:** o arco vermelho sobre a boca/bochecha some no DEPOIS. A junção
  fica pálida; haste, toro do selo, olhos, franja e silhueta ficam no mesmo
  lugar. Não apareceu blob, espículo ou nova linha.
- **t75:** a moldura vermelha em torno da glande/boca também some. O arco
  pálido já existente continua visível, sem mudança de posição ou espessura;
  saliva e cabelo permanecem iguais.
- Delta de pixels com limiar RGB >12: t50 **3.209/921.600 (0,348%)** e t75
  **1.358/921.600 (0,147%)**. A mudança é localizada na boca, como pretendido.

## 4. Números-guarda

Sonda `medida_noite1.gd`, cinco fases, headless, saída 0. Log:
`/home/codespace/blow-scratch/r21/medida_r21.log`; JSON e bins:
`/home/codespace/blow-scratch/r21/medida/`.

| Fase | Profundidade (mm) | Lateral (mm) | Língua→lábio (mm) | Dobra (°) | Folga tubo 55 mm | Passo máx. glande (mm) | Contato |
|---|---:|---:|---:|---:|---:|---:|---|
| t00 | 44,5 | 0,5 | 13,9 | 4,2 | 16,6 | 5,4 | contato |
| t25 | 86,2 | 0,2 | 18,1 | 11,3 | 11,3 | 7,1 | contato |
| t45 | 126,0 | 0,0 | 30,0 | 11,4 | 2,7 | 7,1 | contato |
| t50 | 127,9 | 0,0 | 30,3 | 11,4 | 2,7 | 7,1 | contato |
| t75 | 86,4 | 0,1 | 28,9 | 11,3 | 11,3 | 7,1 | contato |

- Profundidade máxima **127,9 mm**, lateral máxima **0,5 mm**, ritmo
  **1,10 Hz**, contato presente nas cinco fases.
- O HEAD já contém `1e676a5` (“profundidade da referência”), posterior à
  R20. Esse commit elevou a capacidade da garganta de 60 para **135 mm** e
  documenta ciclo de referência 45→128 mm. Portanto os números acima são
  comparados ao estado atual de 135 mm, não ao teto histórico de 60 mm da
  R20; a mudança de material desta R21 não alterou essa rota.

## 5. Testes exigidos

Godot 4.7.2 headless, após a mudança, um processo por vez:

| Suíte | Saída | Resultado |
|---|---:|---|
| `internal_anatomy_test` | 0 | `RESULT PASS`; blow glande 62 mm, lateral 0 mm |
| `v4_contact_limit_test` | 0 | `RESULT PASS` |

Logs: `/home/codespace/blow-scratch/r21/teste_internal_anatomy.log` e
`/home/codespace/blow-scratch/r21/teste_v4_contact_limit.log`. Nenhuma
asserção foi alterada ou afrouxada nesta rodada.

## 6. Defeitos restantes vs referência, item a item

- **Selo/lábios pálidos:** a linha vermelha separada foi removida em t50/t75.
  Ainda não há o volume labial contínuo e esticado da referência; o arco
  pálido procedural permanece parcialmente visível/oculto conforme a fase.
  Não foi criada geometria nova nem deformado o rosto.
- **Saliva:** segue em gotas/fios brancos alongados e discretos no retrato,
  sem o filme molhado da referência. Nenhum parâmetro de saliva foi tocado;
  os micro-ajustes revertidos da R20 não foram repetidos.
- **Blush/bochecha:** blush e volume da bochecha continuam menos cheios que
  a referência. Nenhum dos dois foi alterado nesta rodada; o ajuste de +4 mm
  e os parâmetros de blush revertidos na R20 continuam fora.
- **Língua:** a ponta não ganha leitura clara na câmera de t75. A guarda da
  fase é 28,9 mm; nenhum osso ou geometria de língua foi movido.
- **Entrada da peça:** a profundidade de referência do HEAD foi preservada
  (máx. 127,9 mm; contato em todas as fases). Não houve redução de tamanho,
  nova escala ou mudança de mira.
- **Franja/mecha:** a lâmina lateral ainda cobre parte da mandíbula/pescoço;
  franja e mecha não seguem totalmente o recorte da referência. Malha/fonte
  intactas, conforme o limite da tarefa.
- **Rosto/olhos:** olhos grandes e expressão permanecem diferentes do traço
  da referência; nenhum vértice, osso ocular ou material dos olhos foi tocado.
- **Tronco/seios/cintura:** composição e orientação do tronco continuam mais
  frontais/diagonais que a referência, com patch/perna ainda visíveis no
  retrato. H16, pose do tronco e câmera não foram alterados.
- **Masculino à esquerda:** a massa/perna dele continua um residual na vista
  paisagem; o corpo masculino e sua transformação não foram modificados.
- **Glande/haste:** eventuais costuras/brilhos da peça permanecem como estão;
  textura, normal, escala e dobra não foram tocadas.

## 7. Limites e encerramento

- Diff final de código: somente `pose_stage.gd`, +2/−4; `git diff --check`
  limpo. Sem commit e sem push.
- Não houve execução nem aprovação no Samsung Galaxy S25/Android. Testes
  verdes e folha local não equivalem a aceite no aparelho.
- Evidências e scripts de montagem ficam somente em
  `/home/codespace/blow-scratch/r21/`; o único arquivo novo no repositório é
  este relatório.

