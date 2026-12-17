# RELATORIO NOITE R22 — SALIVA KIMI blow (2026-12-17)

Agente: Kimi/Cline. HEAD lido antes de qualquer edição:
`a246c883efac4ddeda522375d8b6285f1c09af8f` (`rose/menu-v2`). Uma única
mudança visual de material na saliva da retirada, sem commit e sem push. A
árvore já continha arquivos não rastreados de importação/diagnóstico; nenhum
deles foi editado.

## 1. Referências e leituras

- Relatórios lidos na ordem pedida: `RELATORIO_NOITE_R21_VISUAL_KIMI.md` e
  `RELATORIO_NOITE_R8_SALIVA.md`.
- Referências de saliva relidas: `d9988248_t2.8s.jpg` e
  `d9988248_t3.4s.jpg`, com fio/gota junto à boca na retirada.
- A R21 preservou o selo pálido, mas registrou saliva e filme molhado ainda
  discretos. A R8 já fornecia a sonda `medida_r8.gd`, reutilizada intacta.
- A R20 também foi consultada para não repetir seus microganhos globais de
  saliva, cuja diferença final tinha sido considerada insuficiente.

## 2. Mudança aplicada

Arquivo único de código: `DynamicInteraction/game/ui/menu_v2/pose_stage.gd`
(+12/−1).

- Durante `wet_exit`, a ponte lábio→glande, o fio/gota e os dois sheens da
  haste ganham opacidade e emissão de forma progressiva: saliva alfa
  **0,17→0,58**, emissão **0,08→0,32**; sheen alfa **0,12→0,42**, emissão
  **0,05→0,28** no pico da retirada.
- O fio do queixo recebe uma cópia do material original e não participa desse
  ganho. Fora da retirada, inclusive em t50, os valores permanecem os antigos.
- Não mudaram comprimento, posição, raio, número de nós, meshes, texturas,
  câmera, animação, lubrificação ou fase. O selo/lábios da R21 não foi tocado.
- Não houve alteração de malha, fonte, GLB, vértice, rosto deformado, osso,
  H16, tamanho da peça, blush, bochecha ou língua.

## 3. Antes/depois e leitura da folha

Renders Godot 4.7.2, GL Compatibility/OpenGL3, llvmpipe, retrato 720×1280,
corpo masculino OFF e roupa OFF, mesma câmera/luz/fases:

- ANTES: `/home/codespace/blow-scratch/r22/render_antes/`.
- DEPOIS: `/home/codespace/blow-scratch/r22/render_depois/`.
- Folha com retratos e zoom de boca lado a lado em t50/t75/t90:
  `/home/codespace/blow-scratch/r22/folha_r22_antes_depois_zoom.png`
  (1720×2056), montada e lida nas três linhas.
- t95 também foi aberto e comparado individualmente nos retratos ANTES/DEPOIS.
- Logs: `render_antes.log` e `render_depois.log`; ambos terminaram
  `[Folha] done`, com **0** ocorrências de `SCRIPT ERROR`/`ERROR:`.

Leitura por célula:

- **t50 guarda:** haste, glande, selo pálido, olhos, cabelo, gotas e silhueta
  ficam visualmente iguais. Delta com limiar RGB >12: **13/921.600
  (0,001%)**.
- **t75:** as faixas de sheen sobre a haste e a conexão junto à glande/boca
  passam de translúcidas e quase apagadas a claramente legíveis. O fio do
  queixo e o selo conservam posição e forma. Delta: **5.762/921.600
  (0,625%)**.
- **t90:** o filme molhado da haste e a junção lábio→glande ficam igualmente
  claros, sem deslocar a glande ou criar geometria no rosto. Delta:
  **6.229/921.600 (0,676%)**.
- **t95:** o ganho continua legível na retirada/rompimento; a gota e o fio do
  queixo não mudam de tamanho nem posição. Delta: **5.317/921.600
  (0,577%)**.

## 4. Números-guarda e sonda de saliva

Sonda R8 `medida_r8.gd`, oito fases, headless, saída 0 nas duas execuções.
Logs: `/home/codespace/blow-scratch/r22/medida_antes.log` e
`medida_depois.log`; JSON e bins em `medida_antes/` e `medida_depois/`.
Ritmo **1,10 Hz** antes/depois.

| Fase | Profundidade (mm) | Lateral (mm) | Língua→lábio (mm) | Dobra (°) | Passo máx. glande (mm) | Contato |
|---|---:|---:|---:|---:|---:|---|
| t00 | 44,5 | 0,5 | 13,9 | 4,2 | 5,4 | contato |
| t25 | 86,2 | 0,2 | 18,1 | 11,3 | 7,1 | contato |
| t45 | 126,0 | 0,0 | 30,0 | 11,4 | 7,1 | contato |
| t50 | 127,9 | 0,0 | 30,3 | 11,4 | 7,1 | contato |
| t60 | 120,1 | 0,0 | 30,3 | 11,3 | 7,1 | contato |
| t75 | 86,4 | 0,1 | 28,9 | 11,3 | 7,1 | contato |
| t90 | 52,6 | 0,3 | 19,8 | 9,3 | 6,2 | contato |
| t95 | 46,6 | 0,4 | 15,9 | 5,7 | 5,5 | contato |

Todos os valores dessa tabela são idênticos antes/depois. Profundidade máxima
**127,9 mm**, lateral máxima **0,5 mm**, contato presente nas oito fases.

Saliva no formato **brilho haste / fio lábio / raio gota / descida gota /
ponte**, em mm:

| Fase | ANTES | DEPOIS |
|---|---|---|
| t00 | 130,0 / 23,4 / 6,0 / 56,1 / 50,0 | 130,0 / 23,4 / 6,0 / 56,1 / 50,0 |
| t25 | 107,5 / 16,6 / 6,0 / 57,3 / 35,0 | 107,5 / 16,6 / 6,0 / 57,3 / 35,0 |
| t45 | 85,1 / 8,9 / 6,0 / 52,1 / 20,1 | 85,1 / 8,9 / 6,0 / 52,1 / 20,1 |
| t50 | 85,0 / 9,1 / 6,0 / 52,3 / 20,0 | 85,0 / 9,1 / 6,0 / 52,3 / 20,0 |
| t60 | 90,5 / 15,3 / 6,0 / 57,3 / 20,8 | 90,5 / 15,3 / 6,0 / 57,3 / 20,8 |
| t75 | 122,0 / 37,4 / 6,0 / 76,5 / 35,0 | 122,0 / 37,4 / 6,0 / 76,5 / 35,0 |
| t90 | 143,8 / 45,8 / 6,0 / 87,9 / 49,2 | 143,8 / 45,9 / 6,0 / 87,9 / 49,2 |
| t95 | 144,9 / 41,8 / 6,0 / 89,6 / 49,9 | 144,9 / 41,8 / 6,0 / 89,6 / 49,9 |

As únicas outras diferenças escalares são arredondamentos de 0,1 mm: fio do
queixo em t25/t60 (32,6→32,5 e 21,6→21,5) e folga do tubo 85 mm em t95
(47,1→47,2). A comparação direta dos 40 pares de bins encontrou deslocamento
máximo de vértice de apenas **0,010039 mm** (`peca_00`); não houve mudança de
contagem nem deformação mensurável de rosto, canal ou peça. A mudança visual é
de material, como pretendido.

## 5. Testes exigidos

Godot 4.7.2 headless, após a mudança, um processo por vez:

| Suíte | Saída | Resultado |
|---|---:|---|
| `internal_anatomy_test` | 0 | `RESULT PASS`; blow glande 62 mm, lateral 0 mm |
| `v4_contact_limit_test` | 0 | `RESULT PASS` |

Logs: `/home/codespace/blow-scratch/r22/teste_internal_anatomy.log` e
`/home/codespace/blow-scratch/r22/teste_v4_contact_limit.log`. Nenhuma asserção
foi alterada ou afrouxada; **0** `SCRIPT ERROR`/`ERROR:` nos dois logs.

## 6. Defeitos restantes vs referência, item a item

- **Selo/lábios pálidos:** o ganho da R21 permanece intacto em t50/t75/t90.
  Ainda não há o volume labial contínuo e esticado da referência; nenhum
  vértice, osso ou material do selo foi alterado nesta rodada.
- **Saliva:** sheen, ponte e gota agora têm leitura clara na retirada
  t75–t95. As faixas ainda são mais gráficas/regulares que o filme irregular
  da referência e os fios do queixo continuam longos; não se criou fluido novo
  nem se mudou sua geometria.
- **Blush/bochecha:** blush e volume da bochecha continuam menos cheios que a
  referência. Nenhum dos dois foi alterado.
- **Língua:** a ponta continua sem leitura clara na câmera de t75; guarda
  preservada em 28,9 mm. Nenhum osso ou geometria de língua foi movido.
- **Entrada da peça:** profundidade máxima preservada em 127,9 mm e contato
  nas oito fases. Não houve redução de tamanho, nova escala ou mudança de mira.
- **Franja/mecha:** o cabelo continua diferente do recorte da referência.
  Malha/fonte intactas; o antes/depois da mesma fase não mostra mudança.
- **Rosto/olhos:** olhos grandes e expressão permanecem diferentes do traço da
  referência; nenhum vértice, osso ocular ou material dos olhos foi tocado.
- **Tronco/seios/cintura:** composição e orientação continuam diferentes da
  referência. H16, pose do tronco e câmera não foram alterados.
- **Masculino à esquerda:** corpo masculino e transformação não foram
  modificados; a captura paisagem de guarda também foi gerada.
- **Glande/haste:** textura, normal, escala e dobra não foram tocadas; o ganho
  é exclusivamente dos materiais procedurais de saliva/sheen.

## 7. Limites e encerramento

- Diff final de código: somente `pose_stage.gd`, +12/−1; `git diff --check`
  limpo. Sem commit e sem push.
- Custo: não exibido. Nenhuma medição de desempenho foi feita nesta rodada.
- Não houve execução nem aprovação no Samsung Galaxy S25/Android. Testes
  verdes e folha local não equivalem a aceite no aparelho.
- Evidências e scripts de montagem ficam somente em
  `/home/codespace/blow-scratch/r22/`; o único arquivo novo no repositório é
  este relatório.
