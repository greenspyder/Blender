# Auditoria — ações dos vídeos por pose (ROSE 1.4.10)

Data: 2026-12-08. Coordenador: subagente de auditoria (3 inventários em paralelo).
Base: `VIDEO_REPRODUCTION_SPEC.md` §2.1–§2.28 (V1–V28, medições do spec, sem re-análise),
quadros em `reference-frames/v01`–`v28` (1 quadro-chave por vídeo, conferido).
Documentação cruzada: `docs/SIMILARITY.md`, `ROADMAP_NEXT_STEPS_DRAFT.md`,
`CONTROL_INTERFACE_DESIGN.md`, `AUDIT_S25_A3C6F69.md` (HEAD `4804c0c`).

Decisões do dono (não contradizer): semelhança máxima com os vídeos; estamos em ~15%
(julgamento no S25), o caminho para ~70% é fazer bem os pontos certos; poses e ações
naturais, não "travadas"; o personagem masculino somos nós (POV, mãos do parceiro, peça);
toque físico, reação à gravidade, jiggle são extremamente cruciais; **a porcentagem é
medida comparando sempre com as referências, por pose** — cada ação é especificada pela
pose em que aparece no vídeo e tem de funcionar bem naquela pose específica, não só em
geral; quarto/cama/mobília no backlog; "foque só na Burnice".

---

## 1. Resumo — o que o inventário encontrou

**203 ações inventariadas** (V1–V10: 117; V11–V20: 44; V21–V28: 42). O inventário completo,
tabela por vídeo, está no Apêndice (§6) — três tabelas, uma por faixa.

**Achado estrutural 1 — 62% das ações cabem em poses que a ROSE já tem; 35% exigem poses
novas.** Contagem por mapeamento de pose:

| Mapeamento | Ações | Exemplos |
|---|---|---|
| Pose ROSE existente (`rear`, `low_front`, `oral`, `prone`, `stand_lean`, `chest_close`) | 126 | olhar para trás em `rear`; pegada oral em `low_front`; tapa em `rear`; sucção em `oral`; titjob em `chest_close` |
| `rear` em close, corpo não observável | 5 | V13 (rampa, retirada, filetes, parada pós-fluido) |
| Pose fora da ROSE | 71 | supina (V6-D, V11, V19, V22); de quatro (V15, V18); oral de bruços (V21); sentada ereta (V16, V17); variante de `chair` (V2); em pé (V20) |
| Transição de cena (não é ação de pose) | 1 | V6, fades entre segmentos |
| **Total** | **203** | |

**Achado estrutural 2 — as ações de maior recorrência estão divididas.** As mais
recorrentes em poses existentes: olhar para trás (V5, V6-C, V23, V25), pegada oral
(V7), mão do parceiro na cabeça (V9), tapa (V8), sucção (V24), titjob (V11, via
`chest_close`). As mais recorrentes em poses inexistentes: supina (V11 titjob, V19
oral + mão na cabeça, V22 avanço lento, V6-D), de quatro (V15 olhar + vaivém, V18
parceiro visível), oral de bruços (V21 pegada mantida), sentada (V16 recline, V17
raio-X). Ou seja: o prompt de ações só pode implementar de imediato as ações das
poses existentes; as demais precisam da pose primeiro (backlog de poses novas).

**Achado estrutural 3 — a documentação cobre os mecanismos, não as ações por pose.**
O `SIMILARITY.md` documenta bem os mecanismos (escada de reação §2, gramática do
fluido §3, roupa §4, transições §5, toque §6, atrito §8) e as ausências (§7). O que
falta é a camada que o dono pediu: **cada ação, na pose em que aparece, com os
parâmetros medidos e o critério de naturalidade** — o formato que um implementador
precisa para reproduzir a ação exatamente como no vídeo. O `CONTROL_INTERFACE_DESIGN.md`
lista as ações autônomas dela em geral (§2.4: sentar, agachar, rebolar, despir-se,
iniciativa oral), sem parâmetros por pose. O roteiro (`ROADMAP_NEXT_STEPS_DRAFT.md`)
traz o foco (poses/ações naturais, masculino como "nós", toque/gravidade/jiggle) e a
regra de medir por pose, mas não tem o passo das ações nem o inventário.

---

## 2. Cruzamento com a documentação atual — o que está coberto e o que falta, por pose

Legenda: **Coberto** = especificado com parâmetros medidos e critério; **Parcial** =
mencionado sem parâmetros por pose, ou só como mecanismo geral; **Falta** = não
documentado como ação implementável. "Produto" = estado no HEAD `4804c0c` (auditoria
do S25).

### 2.1 Ações em poses existentes (implementáveis após o prompt de correções do S25)

| # | Ação | Pose | Vídeos | Doc atual | Produto |
|---|---|---|---|---|---|
| 1 | Olhar para trás (cabeça + tronco, ~135°) | `rear` | V5 (97 s), V6-C (~100 s), V15*, V23, V25 | **Falta** — só o corte N2 (§5.5, ~180° impossível); a forma V15 (~135°) está no spec, não no `SIMILARITY.md` | Não existe; exige mecanismo de torção do tronco |
| 2 | Pegada oral da mão dela — deslizamento lento (~1,5–1,8 s), power frouxo, 3 dedos, nunca solta | `low_front` | V7 (s 13–66) | **Parcial** — §6.5 cobre o deslizamento; falta a especificação por pose (entrada no alinhamento, persistência) | Quebrado/adiado: a mão para na bochecha/cabelo, não segura a peça |
| 3 | Pegada oral mantida, punho frouxo, sem bombear | oral de bruços (fora da ROSE) | V21 (clipe inteiro) | **Falta** — §6.5 cita §2.7.4, não §2.21 | Não existe (pose não existe) |
| 4 | Mão do parceiro na cabeça (chega e fica, viaja com a cabeça, não empurra) | `low_front` | V9 (s 0–37) | **Falta** — "mão na cabeça" tem 0 ocorrências no `SIMILARITY.md`; §6.1 cita "mão↔cabeça" só como caso de contato | F3 existe nas affordances, mas a auditoria do S25 achou que F3 não move a cabeça na estação |
| 5 | Mão do parceiro na cabeça (frontal, supina) | supina (fora da ROSE) | V19 (clipe inteiro) | **Falta** — idem, e "supina" tem 0 ocorrências | Não existe (pose não existe) |
| 6 | `Titjob` com mãos flutuantes por lado (pegada fixa, ~1,2 Hz, mãos não se movem, a peça se move) | `chest_close` (V11 é supina) | V11 (~12,4–31,75 s) | **Falta** — "titjob" tem 0 ocorrências no `SIMILARITY.md` | Não existe ciclo de titjob; F2 quebrado (A1 da auditoria do S25) |
| 7 | Sucção da bochecha (afunda na retirada, cheia na funda, ~0,48 Hz) | `oral` (perfil) | V24 | **Coberto** — §6.4 e §8 assinatura 6 | Não existe canal de bochecha no produto |
| 8 | Tapa do parceiro (2 contatos, 0,08 s; blur unilateral; marca persistente; reação no mesmo quadro) | `rear` | V8 (18,25 s e 19,71 s) | **Coberto** — §6.6 completo | Não existe gesto de tapa no produto |
| 9 | Pausa pré-clímax / cabeça parada antes do fluido | `low_front`, `oral`, `rear` | V7 (1,8 s), V9 (~4 s), V8 (~5 s), V26 (para ~4 s antes) | **Parcial** — §6.5 ([HIPÓTESE] da persistência da pegada) e §3 (crescimento durante a parada); falta a especificação da pausa como ação por pose | Não existe (o ciclo não tem pausa pré-clímax) |
| 10 | Abertura que segue o diâmetro local + mãos espalhando as nádegas | `rear` | V25 (fenda → 1,5× → 2× na ponta → conforma à haste) | **Coberto** — §6.4 (abertura que se conforma) e §1.5 (não-clipping) | Abertura em morph existe (rodada do clipping); F5 quebrado (A6 da auditoria do S25: sem canal visual e metas invertidas) |
| 11 | Balanço das bolas travado ao ciclo (~31 px, 0,6 Hz) | `rear` | V27 | **Coberto** — §6.4 | Não medido no produto |
| 12 | Avanço lento transitório após degrau de tamanho (~1,8× por ~8–10 s) | `rear`, `low_front` | V5 (T3), V10 (~20 s) | **Coberto** — §3 (transitório de degrau) e §8 assinatura 2 | Não existe (o avanço é estacionário) |
| 13 | Mãos do parceiro segurando o quadril (fixação contínua, viajam com o quadril) | `prone` | V4 (~1–23 s) | **Parcial** — §6.1 cita o caso; falta a especificação por pose | Não existem mãos do parceiro em `prone` (removidas na rodada 4) |
| 14 | Mãos entrelaçadas entre os joelhos (apoio, sem soltura) | `stand_lean` | V1 (0–58 s) | **Falta** — não documentado como ação | Não existe (D5 do prompt de poses pediu braços, não confirmado) |
| 15 | Agarrar o encosto + olhar por cima do ombro | variante de `chair` (fora da ROSE) | V2 (0–28,8 s) | **Falta** — `chair_lean` depreciada; a variante não está especificada | Não existe (pose depreciada) |

\* V15 é de quatro (fora da ROSE); a forma do olhar (~135°) vale para `rear` também.

### 2.2 Ações em poses inexistentes (precisam da pose primeiro — backlog de poses)

| Ação | Pose necessária | Vídeos | Doc atual |
|---|---|---|---|
| `Titjob` supino, mãos flutuantes por lado | supina | V11 | Spec §2.11; `SIMILARITY.md` não tem "titjob" nem "supina" |
| Oral supina + mão do parceiro na cabeça + braços atrás da cabeça | supina | V19 | Spec §2.19; fora do `SIMILARITY.md` |
| Avanço lento como regime (não transitório), inserção profunda mantida | supina | V22 | Spec §2.22; `SIMILARITY.md` cobre só o transitório de degrau |
| Reclinada de pernas elevadas, ciclo parcial sem retirada (~3,0 Hz) | reclinada de pernas elevadas | V6-B | Spec §2.6.2; fora do `SIMILARITY.md` |
| Supina de pernas para cima, ciclo ~2,78 Hz, pernas imóveis | supina de pernas para cima | V6-D | Spec §2.6.4; fora do `SIMILARITY.md` |
| Olhar para trás em 4 janelas + braço para trás no olhar final | de quatro | V15 | Spec §2.15; `SIMILARITY.md` só o corte N2 |
| Parceiro visível de corpo inteiro + vaivém feito por ele (~1,0 Hz) | de quatro | V18 | Spec §2.18; `SIMILARITY.md` §9 (futuro) |
| Oral de bruços, pernas levantadas, pegada mantida | oral de bruços | V21 | Spec §2.21; fora do `SIMILARITY.md` |
| Recline sentada ereta → deitada (~0,75 s, sem corte, câmera fixa) | sentada ereta → supina | V16 | `SIMILARITY.md` §5.2 (transição simples) — coberto como transição, falta a pose |
| Janela raio-X que surge (fade-in ~0,5 s, modo ativável) | sentada ereta | V17 | `SIMILARITY.md` §9 (futuro); o detalhe "modo que se ativa" não está especificado |
| Auto-despir em pé (jeans puxado para baixo, fica nas coxas) | em pé, inclinada, de costas | V20 | `SIMILARITY.md` §4.2 (roupa que desce mas não some); falta a pose |

### 2.3 O que já está coberto e NÃO precisa de adição (só de implementação)

- Gramática do fluido por zona (§3): aéreo oral 3 de 8; traseira nunca aéreo; três
  ondas (V28); crescimento gradual (V26); filetes pós-retirada (V13, V19);
  escorrimento por gravidade (§3.4). Falta implementar, não documentar.
- Roupa (§4): dois modos de abertura (V11 desabotoar em dois tempos, V12 zíper,
  V20 jeans), física de roupas 1,75 Hz (V14), regra some/permanece. Falta
  implementar, não documentar.
- Transições (§5): fade + recarregar (V1), transição simples V16 (§5.2), corte
  (§5.3), câmera ≠ pose (§5.5). Falta implementar a transição simples, não
  documentar.
- Ausências (§7): sem pulso da peça, sem contração das bolas, sem alternância
  literal, sem reação ao fluido. Já documentado — o prompt de ações não deve
  inventar nenhuma dessas.
- Atrito (§8): assinaturas, incluindo avanço lento e sucção. Falta implementar,
  não documentar.

---

## 3. Lacunas prioritárias (ordenadas por impacto na porcentagem)

A porcentagem é medida por pose contra a referência (§5). O impacto abaixo pesa
recorrência nos vídeos + centralidade (a personagem-referência é a do V5) + o
quanto o produto hoje não tem.

1. **Olhar para trás em `rear` (V5, V6-C, V23, V25).** A ação dela mais recorrente
   do conjunto — no V5 dura os ~97 s do loop. Não existe como ação especificada
   em nenhum doc (só o corte N2). Exige o mecanismo de torção do tronco.
2. **Pegada oral da mão dela em `low_front` (V7) — e, depois, em oral de bruços
   (V21).** A pegada de referência (deslizamento lento, power frouxo, nunca solta).
   O produto hoje não tem mão oral funcional — é um dos defeitos visíveis no S25.
3. **Mão do parceiro na cabeça em `low_front` (V9).** Chega e fica, viaja com a
   cabeça, não empurra. Não documentada no `SIMILARITY.md`; a forma F3 existe mas
   não move a cabeça na estação (auditoria do S25).
4. **`Titjob` com mãos flutuantes por lado em `chest_close` (V11).** Modo inteiro
   inexistente no produto (sem ciclo, sem pegada por lado, F2 quebrado). É o modo
   do peito — uma das poses da ROSE.
5. **Auto-despir por ela (V12 zíper + V20 jeans).** É a primeira recompensa de
   jogabilidade (`CONTROL_INTERFACE_DESIGN.md` §6: "por que o V12 primeiro").
   O mecanismo está documentado (§4.2); falta a especificação por pose (frontal
   em V12, em pé inclinada em V20) e o snap do rosto a 1,67 s.
6. **Pausa pré-clímax / cabeça parada (V7, V9, V8, V26).** Marcador de clímax
   presente em 4 vídeos, sem especificação por pose. (Ordem 6 — fica fora do top 5,
   mas entra no mesmo prompt de ações.)
7. **Poses novas como pré-requisito (supina, de quatro, oral de bruços, sentada
   ereta).** Sem elas, 71 ações não têm onde acontecer. É o passo seguinte ao
   prompt de ações das poses existentes — não entra no mesmo prompt.

---

## 4. Adições propostas à documentação (texto pronto para colar)

Linguagem neutra, como o resto dos docs. Termos de pose/código em crases.

### 4.1 Adição ao `SIMILARITY.md` — nova §10, "Ações por pose"

> ## 10. Ações por pose — o que ela (e o parceiro) fazem, em que pose
>
> Esta seção especifica as ações das referências **pela pose em que aparecem**.
> Uma ação só conta como implementada quando funciona bem **naquela pose
> específica**, medida contra o vídeo (§5 deste relatório de auditoria). A
> porcentagem de semelhança é medida por pose, não em geral.
>
> ### 10.1 Olhar para trás em `rear`
>
> [FATO] O olhar para trás é a ação dela mais recorrente nas referências traseiras
> (spec §2.5.1, §2.6.3, §2.15.5, §2.23.3, §2.25.4): no V5 dura os ~97 s do loop;
> no V15 aparece em 4 janelas (~38% do vídeo); no V23 e no V25 dura o clipe inteiro.
> [FIXO] Forma: **cabeça + tronco**, não torção cervical — yaw cabeça-vs-pelve
> ~120–150° (central ~135°): torção do tronco ~30–45° + yaw da cabeça ~70–90°.
> O olhar por cima do ombro em vista 3/4, com o rosto visível. [FATO] Janelas:
> recorrentes, não gatilhadas por evento (V15: ~0–5 s, ~20–23 s, ~40–47 s,
> ~53–57 s). [FATO] Expressão varia por vídeo sem mudar a forma: ofego (V5),
> sorriso (V6-C), olhos fechados + sorriso (V23), olhos abertos (V25).
> [FIXO] O olhar ~180° (rosto de frente por cima do ombro) é impossível por
> torção — o corte N2 (§5.5) continua valendo para o momento de ~180°.
>
> ### 10.2 Pegada oral da mão dela em `low_front`
>
> [FATO] A pegada de referência (spec §2.7.4): a mão dela segura a haste com
> power frouxo — 3 dedos (indicador, médio e anelar) sobre a frente da haste,
> curvatura rasa, sem fechar o punho; polegar nunca visível. [FATO] Deslizamento
> lento em ciclos próprios de ~1,5–1,8 s, independente da oscilação da cabeça e
> dos eventos de fluido; a curvatura varia levemente com a posição (mais enrolada
> junto à ponta, mais estendida no meio da haste), não com a intensidade.
> [FATO] A mão entra quando a peça se alinha (diagonal → vertical e centrada) e
> **não solta mais** (presente em todos os quadros de s 13 a s 66 no V7).
> [FIXO] A pegada é um estado com persistência própria, independente do ciclo
> boca↔peça. [FATO] Variante mantida (spec §2.21.3, pose futura de oral de
> bruços): punho frouxo ao redor da haste, ponta nos lábios, mantida sem
> bombear o clipe inteiro.
>
> ### 10.3 Mão do parceiro na cabeça em `low_front`
>
> [FATO] A mão do parceiro na cabeça (spec §2.9.4, §2.19.1): dedos espalmados
> sobre o topo da cabeça, chega e fica — no V9, contínua de s 0 a s 37; no V19,
> o clipe inteiro. [FIXO] A mão **viaja com a cabeça** (nunca fica fixa no mundo
> enquanto a cabeça oscila) e **não empurra** — repousa. É o caso mais limpo do
> padrão "ponto de contato que acompanha o segmento" (§6.1). [FATO] A mão
> permanece inclusive durante a pausa pré-clímax e o início do fluido.
>
> ### 10.4 `Titjob` com mãos flutuantes por lado em `chest_close`
>
> [FATO] O modo do peito (spec §2.11.4): uma mão flutuante traz a peça da
> direita na horizontal, gira-a para a vertical entre os seios e a posiciona
> (~1,0 s); a peça oscila sozinha entre os seios (~1,2 Hz) até as mãos chegarem;
> duas mãos flutuantes, uma por seio, na lateral externa, dedos enrolados,
> apertando os seios um contra o outro ao redor da haste, **pegada fixa**
> (~19 s, ~23 ciclos) — quem se move é a peça, não a pegada. [FIXO] As mãos
> entram as duas ao mesmo tempo e ficam sempre na mesma posição. [FATO] As mãos
> dela ficam como pose (braço direito junto à cabeça, esquerdo ao lado do corpo)
> e nunca participam — só as flutuantes conduzem. [FATO] O fluido é depositado,
> sem jato aéreo; o ciclo continua ~3,3 s após o onset.
>
> ### 10.5 Auto-despir por ela
>
> [FATO] Zíper (spec §2.12.4): um puxão único, lento-rápido-lento, sem paradas
> (cursor 0,17–1,00 s); as abas se afastam com atraso, empurradas pelos seios;
> "pop" (1,50–1,57 s) e "squash" (1,60–1,63 s); a roupa fica aberta no corpo.
> [FATO] Snap do rosto na revelação (spec §2.12.5): olhos semicerrados → fechando
> → abrem bem de repente em 1,67 s, coincidindo com a exposição total e o "pop".
> [FATO] Jeans (spec §2.20.3): puxado para baixo com as duas mãos (~0,4 s), fica
> nas coxas; a peça íntima permanece vestida. [FIXO] A roupa que desce mas não
> some permanece no corpo (§4.1).
>
> ### 10.6 Pausa pré-clímax / cabeça parada
>
> [FATO] A pausa pré-clímax é um marcador de clímax presente em 4 vídeos: V7
> (boca fora da peça, ~1,8 s), V9 (boca aberta fora da peça, ~4 s, fio sem se
> romper), V8 (peça oculta, ~5 s), V26 (a cabeça para ~4,0 s antes do fluido e
> o fluido cresce gradualmente durante a parada, ~8,5×, sem jato). [FIXO] A
> parada é o marcador do clímax, não o fluido — a cabeça para **antes** do
> fluido crescer. [FATO] Não há "reação ao fluido": a expressão não muda no
> onset (V26, V28).

### 4.2 Adição ao roteiro (`ROADMAP_NEXT_STEPS_DRAFT.md`) — novo passo das ações

> ### Passo 8 — Ações por pose (o prompt das ações — depois do prompt de correções do S25)
> **O quê:** implementar as ações do §10 do `SIMILARITY.md`, **na pose em que
> cada uma aparece no vídeo**: olhar para trás em `rear`; pegada oral da mão dela
> em `low_front`; mão do parceiro na cabeça em `low_front`; `titjob` com mãos
> flutuantes por lado em `chest_close`; auto-despir por ela; pausa pré-clímax /
> cabeça parada. Cada ação é um item com os parâmetros medidos (§10) e o critério
> de naturalidade (movimento contínuo, sem corte; a mão chega e fica; o olhar dura
> o tempo medido; a ação não pausa o resto).
> **Depende de:** prompt de correções do S25 concluído e julgado no aparelho
> (mira certa, F2/F5 funcionando, toque físico e visível, poses certas) — as ações
> só fazem sentido sobre poses e toques que funcionam.
> **Critério de saída:** cada ação, na sua pose, medida contra o vídeo de
> referência (§5 abaixo): acontece? no momento certo? com a duração/frequência
> medida? parece natural (não travada) no S25?
> **Docs/prompts:** `SIMILARITY.md` §10 (novo); auditoria de ações
> (`phase-2-2/AUDIT_VIDEO_ACTIONS.md`); prompt de ações (a escrever após o prompt
> de correções do S25).
> **Não fazer aqui:** ações em poses que não existem (supina, de quatro, oral de
> bruços, sentada ereta) — essas vão para o passo das poses novas, depois deste.
> Não inventar ação sem referência (sem pulso da peça, sem contração das bolas,
> sem reação ao fluido — §7).
>
> ### Como se mede a porcentagem (método — por pose, contra a referência)
> Para cada ação, na sua pose: (1) a referência é o vídeo + o momento medido
> (§10); (2) o produto é colocado na mesma pose, no aparelho (Galaxy S25);
> (3) checklist: a ação acontece? no momento certo? com a duração/frequência
> medida? parece natural (não travada)? (4) a porcentagem é a fração das ações
> de referência — ponderada pela recorrência (quantos vídeos, quanto tempo) —
> reproduzidas nas suas poses. Número headless nunca aprova; a porcentagem só
> existe depois do julgamento no S25, por pose.

### 4.3 Adição ao `CONTROL_INTERFACE_DESIGN.md` — §2.4 (ações autônomas, por pose)

> Estender a lista de ações autônomas dela (§2.4) com as ações por pose do
> `SIMILARITY.md` §10, cada uma com seu gatilho:
> - **Olhar para trás em `rear`:** ação autônoma dela, recorrente (janelas, não
>   gatilhada por evento). Dirigida pela intensidade acumulada; o tronco torce
>   junto com a cabeça.
> - **Pegada oral em `low_front`:** ação autônoma dela; a mão entra quando a peça
>   se alinha e não solta mais; o deslizamento é próprio, independente do ciclo.
> - **Mão do parceiro na cabeça:** ação do parceiro (jogador), não dela — chega e
>   fica, viaja com a cabeça; é a forma F3 (`docs/AFFORDANCES.md`).
> - **`Titjob` em `chest_close`:** ação do parceiro (mãos flutuantes) + ciclo da
>   peça; as mãos dela ficam como pose.
> - **Auto-despir:** ação autônoma dela, anunciada pela conversa (§4.3) antes de
>   executar; o mecanismo de roupa executa.
> - **Pausa pré-clímax:** ação dela (a cabeça para), dirigida pelo ciclo de
>   satisfação — é o marcador do clímax, não o fluido.
> Cada ação, ao ser disparada, pode emitir sua fala de anúncio (§4.3) **antes**
> de executar. Nenhuma fala promete o que a física não entrega.

---

## 5. O que o futuro prompt de ações precisaria conter

O prompt de ações (a escrever após o prompt de correções do S25, `PROMPT_NEXT_AI_S25_FIXES.md`)
precisa partir do HEAD com as correções do S25 aplicadas e julgadas no aparelho, e conter:
(1) as 6 ações do §10 do `SIMILARITY.md` (4.1 acima) com os parâmetros medidos e o critério
de naturalidade por pose; (2) a regra de medir por pose contra a referência (§4.2); (3) a
restrição de não tocar nas poses novas (supina, de quatro, oral de bruços, sentada ereta) —
essas ficam para o passo seguinte; (4) as regras permanentes ("foque só na Burnice", Active
Body como única autoridade motora, não rodar as suítes de testes — só verificação básica,
commitar e criar o ZIP imediatamente após terminar, push autorizado); (5) a proibição de
inventar ações sem referência (sem pulso da peça, sem contração das bolas, sem reação ao
fluido). O prompt não reabre os defeitos A1–A6 da auditoria do S25 — esses são do prompt
de correções, já pronto.

---

## 6. Apêndice — inventário completo por vídeo e por pose (203 ações)

Tabelas produzidas pelos três inventários em paralelo, a partir do spec. Não re-medido aqui.

### 6.1 Faixa V1–V10 (117 ações)


Fonte: `VIDEO_REPRODUCTION_SPEC.md` §2.1–§2.10 (linhas 635–3779), medições do spec citadas por seção; quadros de referência em `reference-frames/v01`–`v10` confirmados visualmente (1 quadro-chave por vídeo, no mínimo).
Convenção: "a peça" = o ponto de interação do parceiro/POV; nomes de pose da ROSE em crases; pose sem equivalente na ROSE marcada como **pose fora da ROSE**. "Não medido no spec" = o spec não traz o dado.

Colunas: Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural

---

## V1 — em pé curvada + abraço frontal + close pós-clímax (§2.1)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V1 | Mãos entrelaçadas, juntas, penduradas entre os joelhos, encostadas na face interna das coxas/joelhos (§2.1.1) | `stand_lean` | 0–58 s (F1–F3 e R1–R2) | Contínuo, ~58 s; dedos não se abrem nem mudam de posição | Ela | O contato mão↔mão + mãos↔coxas é mantido sem soltura; a única variação é o balanço do conjunto com a oscilação do quadril |
| V1 | Oscilação do quadril (flexão/extensão rítmica de pequena amplitude) com contato traseiro pulsado por oclusão cíclica (§2.1.4(i), §2.1.6) | `stand_lean` | R1, 9,2–31,2 s | ~1,3 Hz (13 picos/10 s; FFT 1,3 Hz); retirada parcial visível, haste exposta ~50–70 px, base sempre engajada | Ela (quadril) + a peça | O tronco e a cabeça acompanham o quadril sem atraso visível; a "perda" de contato é só oclusão pelo corpo, a peça nunca é vista se afastando |
| V1 | Inserção profunda mantida, quase estática, sem ciclo mensurável (§2.1.6) | `stand_lean` | R2, 45,6–54,3 s | ~8,7 s; energia de movimento ~5× menor que R1; só uma pontinha visível na borda inferior | Ela + a peça | Nádegas pressionadas juntas, fenda fechada; a diferença R1→R2 é de profundidade, não de ritmo |
| V1 | Segurar um pano branco junto à própria boca com as duas mãos, sem soltar (§2.1.1) | `stand_lean` (segunda personagem B, atrás/à esquerda) | 0–58 s | Contínuo, ~58 s | Parceira (B) | Olhos fechados ou semicerrados; o pano não toca A; some só no fade T5 |
| V1 | Abraço frontal: rosto enterrado no peito de A, mãos no quadril/abdômen de A; mão direita desliza lentamente do quadril para o baixo-abdômen (§2.1.4(ii)) | **Pose fora da ROSE** — abraço frontal em pé (A mais ereta, braços ao lado) | E1, 60–107,6 s | Contínuo, ~47,6 s; deslizamento lento ao longo do bloco | Parceira (B) | Dedos espalmados, sem soltura; micro-movimentos laterais da cabeça de B; A recebe passivamente, sem tocar B |
| V1 | Braços ao lado do corpo, mãos abertas e relaxadas, sem tocar o parceiro (§2.1.4(ii), §2.1.7) | **Pose fora da ROSE** — abraço frontal em pé | E1, 60–107,6 s | Contínuo, ~47,6 s | Ela | A não se afasta nem inicia contato; o relaxamento (sem tensão no pescoço) é o estado dominante |
| V1 | Gesto "V" com a mão junto ao rosto (indicador e médio estendidos) + língua para fora, mantidos sem variação (§2.1.4(iii), §2.1.5) | **Pose fora da ROSE** — reclinada (tronco ~30–45° para trás, cabeça para trás; apoio não resolvível) | C1, 109–125,4 s | ~16 s mantidos | Ela | Poses de reação mantidas, não respostas transitórias; o quadro é quase estático — só o brilho (fade-in) e um filete mudam |
| V1 | Olhar para a câmera / cabeça vira para a câmera nos planos frontais (§2.1.1, §2.1.5) | `stand_lean` | F1–F3 (0–9,2 s; 31,2–45,6 s; 54,3–~58 s) | Não medido no spec | Ela | Ombros e cabeça quase fixos em relação ao tronco; a cabeça vira sem que a pose mude |
| V1 | Reação facial progressiva com a pose inalterada: olhos mais fechados, boca maior, rubor mais extenso (§2.1.5) | `stand_lean` | F1 → F2 → F3 (0–58 s) | Progressão por blocos; não medido em segundos por estágio | Ela | A pose não muda, o rosto muda — a expressão é o indicador de estado principal |
| V1 | Troca de pose escondida por fade para preto; as mãos soltam e vão para neutro na troca (§2.1.2, §2.1.8) | `stand_lean` → abraço → reclinada | T5 ~58–60 s; T6 107,6–109 s | Preto total 58,9–59,3 s e 107,6–108,6 s; duração visível da transição corporal: zero quadros | Ela + parceira (B) | A mudança acontece inteira dentro do preto; os cortes duros (9,2 / 31,2 / 45,6 / 54,3 s) mudam só o enquadramento, não a pose |
| V1 | Filete de fluido desce do queixo para o peito e cresce durante o bloco (§2.1.6) | **Pose fora da ROSE** — reclinada (C1) | C1, 109–125,4 s | ~70 px em ~15 s (~5 px/s), sem gotas se desprendendo | Ela (estado posterior) | O filete é a única evolução mensurável em 109–125,4 s; o fluido permanece, sem limpeza |
| V1 | Permanência no estado pós-clímax: sem se levantar, sem limpar o fluido, sem retorno (§2.1.6) | **Pose fora da ROSE** — reclinada (C1) | C1, 109–125,4 s | ~16 s | Ela | O clímax é elidido (não mostrado); o estado posterior persiste sem pico de movimento nem recuperação postural |

## V2 — inclinada sobre cadeira, tomada única (§2.2)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V2 | Agarrar a borda superior do encosto com uma mão (dedos curvados) e repousar o outro antebraço sobre o topo, mão aberta (§2.2.4) | **Pose fora da ROSE** — variante de `chair`: ajoelhada/sentada de frente para o encosto, tronco debruçado, quadril elevado sobre o assento | 0–28,8 s | Contínuo, 28,8 s; sem deslizamento, reposicionamento ou troca de mão | Ela | Pegada de apoio com tensão no antebraço (não repouso visual); as mãos nunca deixam o encosto |
| V2 | Olhar por cima do ombro em direção à câmera, cabeça virada de lado, apoiada na direção do encosto (§2.2.1, §2.2.5) | **Pose fora da ROSE** — variante de `chair` (acima) | 0–28,8 s | Contínuo, 28,8 s | Ela | O olhar é dirigido ao observador (o parceiro não tem rosto visível); a cabeça não vira em nenhum quadro |
| V2 | Contato traseiro contínuo com deformação cíclica das nádegas (achatam/alargam, fenda abre/fecha); o quadril é movido pelo impulso do parceiro, não por extensão ativa (§2.2.4, §2.2.6) | **Pose fora da ROSE** — variante de `chair` (acima) | 0–28,8 s | ~1,0 Hz (FFT 1,043 Hz, estável do início ao fim, sem aceleração); sem retirada — só a ponta desloca-se em pequena amplitude | Parceiro (impulso) + ela (reativa) | Sem perda de contato; o que varia é a pressão, lida pela deformação e pelo deslocamento do quadril; brilho especular branco realça na compressão máxima |
| V2 | Reação constante: olhos verdes semicerrados + boca pequena em "o" + cabeça virada, sem deriva (§2.2.5) | **Pose fora da ROSE** — variante de `chair` (acima) | 0–28,8 s | Patamar fixo por 28,8 s; micro-variação (olhos um pouco mais estreitos 2–8 s; boca abre um pouco mais 13–15 s; olhos reabrem 22–24 s) | Ela | O valor de referência é a estabilidade, não a variação: sem fechamento total dos olhos, sem franzir forte, sem virada de cabeça |
| V2 | Pernas do parceiro avançam/recuam em fase com a deformação das nádegas dela (§2.2.7) | **Pose fora da ROSE** — variante de `chair` (acima) | 0–28,8 s | ~1,0 Hz, em fase com o ciclo dela | Parceiro | Só as pernas + a peça são visíveis (POV); a iniciativa rítmica vem dele, o corpo dela é reativo e contido |

## V3 — oral + contato com o tronco, POV frontal (§2.3)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V3 | Cabeça oscila ao longo do eixo da peça (oral com profundidade variável; a boca não solta a peça entre os ciclos) (§2.3.4) | `low_front` | O1 4–7 s; O2 8,5–18 s; O3 36–61,1 s; O4 ~71–75 s; O5 79–82,9 s | Ciclo de ~2 s (~0,5 Hz, ±0,15 Hz) em O3 | Ela | A cabeça desce até a peça desaparecer parcialmente e sobe até a ponta reaparecer; o contato é mantido com profundidade variável, não intermitente |
| V3 | Pressionar os seios juntos com as mãos ao redor da peça (pontas dos dedos nas laterais dos seios); a ponta fica visível entre os seios, com filete de fluido (§2.3.4) | `chest_close` | B1 18–~20 s; B2 ~33–36 s; B3 61,1–~63 s | Trechos de ~2–3 s cada | Ela | As mãos não tocam a peça diretamente — o contato é peça↔seios, mediado pela pressão das mãos; a compressão é contínua, não pulsada |
| V3 | Alternância entre os dois modos de contato (oral ↔ peça entre os seios) por cortes duros (§2.3.1, §2.3.8) | `low_front` ↔ `chest_close` | Cortes em 18,0 s e 61,1 s | Não medido no spec (transição por corte) | Ela | A troca de modo é explícita, não gradual; os closes do tronco mudam também o modo de contato |
| V3 | Reaproximação lenta da cabeça à peça após pausa, boca aberta antes do contato (§2.3.4) | `low_front` | P1→O4, ~71–75 s | ~1–2 s (estimativa do spec) | Ela | O primeiro contato é lento e visível (cabeça descendo, boca aberta), não um encaixe súbito |
| V3 | Pausa com a oral interrompida: respiração visível como movimento dominante, olhos semicerrados, boca pequena entreaberta (§2.3.2, §2.3.3) | `low_front` | P1, ~63–71 s | ~8 s | Ela | A respiração só é legível quando o contato pausa — é o estado de repouso entre esforços, não camada contínua |
| V3 | Olhos fecham com a profundidade do contato e abrem quando a cabeça se afasta (§2.3.5) | `low_front` | Todo o vídeo (O1–O3, P1, O4–K, M3) | Correlação inversa contínua, não binária | Ela | Cabeça embaixo (contato profundo) → olhos fechados; cabeça afastada (pausa, olhar) → olhos abertos; fechamento cíclico com o vaivém (~2 s) em O3 |
| V3 | Saliva: filetes brancos finos da boca para o peito/seios, acúmulo progressivo, sem limpeza (§2.3.5, §2.3.6) | `low_front` | A partir de ~37 s, em todos os quadros amostrados de 40–50 s | Contínuo, crescente até ~50 s | Ela | Os filetes descem da boca para baixo (gravidade), distintos dos jatos do clímax, que sobem em arco |
| V3 | Clímax: 4 pulsos de jato em arco sobre rosto/cabelo/laço/seios; cabeça recua em P1 e desce lentamente em 77–79 s; oral retomada entre P3 e P4 (§2.3.6) | `low_front` + `chest_close` (origem no decote) | K, 74,80–81,30 s (P1 74,80–75,75; P2 76,67–77,08; P3 79,03–79,97; P4 80,80–81,30 s) | ~2,8 s de jato efetivo em 6,5 s de evento; intervalos sem jato ~0,9 s, ~1,95 s, ~0,8 s; P1/P3 fortes ~0,95 s, P2/P4 curtos ~0,4–0,5 s | Parceiro (jato) + ela (cabeça/face) | Arcos balísticos com origem única na ponta da peça; olhos apertados no jato e depois bem abertos; a boca chega à peça ~79,0 s e o contato oral existe entre P3 e P4 — os pulsos tardios atravessam a cena com a boca já na peça |
| V3 | Acúmulo persistente do fluido: permanece exatamente onde caiu, sem escorrimento, deslizamento, gotejamento ou desvanecimento; sem limpeza (§2.3.6) | `low_front` | O5/M3, 79–88,5 s | Persistente por ~9,5 s observados | Ela | Um filete fino pende do lábio inferior até os seios a partir de ~79,0 s e permanece até 85,4 s; olhos semicerrados, leve sorriso, respiração lenta |
| V3 | Língua para fora sobre a ponta da peça entre os pulsos (§2.3.6) | `low_front` | Intervalo 1, 76,6 s | Instantâneo medido; não medido no spec como duração | Ela | Olhos bem abertos para cima, boca aberta — a língua aparece no intervalo sem jato, não durante o pulso |
| V3 | Entrada da personagem em quadro (quadro 1 só a peça contra o quarto vazio; ela entra a partir do quadro 2) (§2.3.1) | `low_front` | O1, 4–7 s | Não medido no spec | Ela | Tronco apresentado em direção à câmera, próximo à lente nos quadros 3–4 |
| V3 | Olhar para a câmera nos trechos de plano médio + corações flutuando junto ao rosto (§2.3.2, §2.3.5) | `low_front` | M1–M2, ~20–33 s (corações ~21–22 s e ~28–29 s) | Não medido no spec | Ela | Corações só nos trechos de olhar para a câmera, nunca durante a oral profunda — marcador de engajamento/olhar |

## V4 — `prone` na cama (§2.4)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V4 | Manter `prone`: braços estendidos para a frente junto à cabeça, mãos no lençol — uma com punho fechado segurando o lençol, outra espalmada (§2.4.1, §2.4.4) | `prone` | 0–27,4 s | Contínuo, 27,4 s; as mãos não se movem em nenhum momento | Ela | As mãos são apoio/ancoragem, não toque ativo; quadril como ponto mais alto, peito apoiado, tronco horizontal |
| V4 | Mãos do parceiro seguram o quadril/nádegas (pegada de fixação, dedos espalmados, polegares para dentro; indentam levemente a pele) (§2.4.4, §2.4.6) | `prone` | ~1–~23,4 s (quadros f002–f024) | Contínuo, ~22 s; posição praticamente fixa, com microajustes que acompanham a oscilação | Parceiro | As mãos viajam com o quadril, não ficam fixas no mundo; somem do quadro junto com a peça em E3 |
| V4 | Ciclo da peça em entrada/saída parcial (o comprimento visível varia, nunca sai por completo até E2); o quadril é quase estático — a oscilação é carregada pela peça (§2.4.4, §2.4.6) | `prone` | E1, ~1–~23 s | ~1,5 Hz (FFT 1,50–1,55 Hz), sem aceleração; centroide y das nádegas com desvio-padrão de 0,79 px | Parceiro (peça) | O oposto de V1-R1 e V2: em `prone` o ciclo é da peça, com o quadril quase parado; oscilar o quadril quebraria a pose |
| V4 | Rampa facial por estágios (olhos abertos → semicerrados → bem fechados; boca fechada → entreaberta → aberta com língua; rubor leve → forte) (§2.4.5) | `prone` | E1, ~0–23 s; E2–E3 até 27,4 s | Rampa contínua, sem patamares; estágios ~0–5 s / ~6–15 s / ~16–23 s / E2–E3 | Ela | Cada mudança acompanha a continuidade do contato, não um evento discreto; o corpo não muda — braços, pernas e tronco imóveis |
| V4 | Retirada completa da peça como evento de estado, em 1 quadro (§2.4.2, §2.4.6) | `prone` | E2, 22,95–23,00 s | ≤0,05 s; a peça retirada permanece visível à direita até ~23,75 s e sai do quadro entre 23,80–23,95 s, junto com as mãos do parceiro | Parceiro | Não há quadros intermediários de saída parcial; a saída completa é um evento de estado, não um instante do ciclo |
| V4 | Fluido escorre entre as nádegas até o lençol e forma poça (§2.4.2, §2.4.6) | `prone` | E3, ~24–27,4 s | Filete toca o lençol entre 23,75–24,00 s; poça cresce até ~24,5 s e fica estática de 25,0–27,1 s | Ela (estado posterior) | Só o fluido escorre; não há relaxamento postural, suspiro visível ou saída da pose; fade a ~27,15 s |
| V4 | Fluido junto ao ponto de contato já presente antes da retirada; flash branco editorial (§2.4.6) | `prone` | Fluido já presente a 20,50 s; flash ~20,0–20,4 s (pico ~20,05–20,10 s, ~0,35 s, luminância +17%) | Não medido o início exato do fluido (anterior a 20,5 s) | Ela + edição | O flash é pulso editorial sem mudança de pose ou de contato; o fluido aparece logo após o flash (~20,2 s) |

## V5 — curvada em quatro apoios, POV traseiro (§2.5)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V5 | Olhar por cima do ombro mantido durante todo o loop traseiro, olhando para a câmera (§2.5.1, §2.5.5) | `rear` | T1–T6, ~3–100 s | Contínuo, ~97 s | Ela | A cabeça não acompanha a oscilação do quadril (desacoplamento cabeça↔tronco); o olhar não se perde em nenhum quadro |
| V5 | Oscilação do quadril avanço/recuo em relação ao POV (§2.5.4, §2.5.6) | `rear` | T1 ~3–18 s; T3 ~31–55 s; T4 ~55–64 s; T5–T6 ~68–100 s | T1 período ~1,00 s, amplitude 13,4% da altura do quadro; T3 período ~1,25 s, amplitude 22,0%; T4-close período 0,50 s; T2 quadril parado; T5/T6 deriva lenta sem ciclo | Ela + a peça | Acoplamento quadril↔peça total e em fase (quadril para trás = profundo = ponta oculta; para frente = retirada = ponta visível), sem atraso visível (<0,2 s); o ritmo muda por trecho, não é constante |
| V5 | Rolamento da pelve (~3–5°, lado direito mais baixo) + balanço lateral + alongamento vertical na aproximação (§2.5.4) | `rear` | T1 e T3 (medido a 30 fps, 840 quadros em 4 janelas) | Rolamento estático ~3–5°; em T3 a inclinação modula com o ciclo e inverte de sinal nos extremos; balanço lateral ±~16 px (~1,5% da largura) na frequência do ciclo; aspecto da massa ~1,6 (afastado) → ~1,1 (próximo), variação ~30% | Ela | As duas nádegas movem-se juntas (correlação +0,98–1,00, atraso 0) — não há anti-fase vertical; o que alterna é o rolamento da massa, como rotação da pelve |
| V5 | Medir a peça com uma régua: mão direita segura a régua vertical (depois inclinada), mão esquerda toca a ponta da peça (§2.5.2, §2.5.4) | **Pose fora da ROSE** — insert frontal de frente para a câmera (em pé/frontal com régua) | R0 0–~3 s; R1 ~29–~31 s; R2 ~64–~67 s | ~3 s cada, 3 ocorrências | Ela | A peça cresce entre os inserts (ponta a ~40% / ~65% / ~100% da régua); a reação escala junto em cada insert — é um gag fixo de medição, repetido igual |
| V5 | Escada cumulativa de marcadores: rubor → língua → corações → suor → sopro → grade rosa do fundo (§2.5.3, §2.5.6) | `rear` | Fluido ~18,7 s; corações ~33 s; suor ~63 s; sopro ~70 s; grade rosa ~78 s | Cada marcador entra e não sai (exceto o fluido); progressão ao longo de ~100 s | Ela | O driver é a magnitude do estímulo (tamanho da peça, medido pela régua), não o tempo decorrido; a face não muda com a fase do ciclo nem com o lado |
| V5 | Fluido como estado do loop: aparece, some quase por completo, volta abrupto pela peça (§2.5.4, §2.5.6) | `rear` | Aparece ~18,7 s; pesado 55–64 s; limpo 70–87,6 s (~17 s ou mais); retorno abrupto 87,6–88,0 s (zero a correntes espessas em ≤0,4 s) | Ciclo seco → fino → pesado → limpo → pesado | Ela + a peça | O contato continua normalmente durante a limpeza (o vaivém não para nem desacelera); suor e sopro persistem durante a limpeza — só o fluido some |
| V5 | Avanço mais lento transitório após degrau de tamanho, facilitando para o avanço estacionário (§2.5.11, adendo) | `rear` | Início de T3, 31–41 s | Avanço ~18 quadros no início → ~10 quadros no regime; fator ~1,8× por ~8–10 s (~8–10 ciclos); transição brusca entre ~39–41 s | Ela + a peça | O avanço estacionário não depende do tamanho (T1: 11,0 quadros; T3: ~10,75/9 quadros); o fluido visível aparece tarde (~18,67 s) e não marca a mudança de ritmo |
| V5 | Fenda mantida aberta pela peça grossa: a cúpula fica visível entre as nádegas com a coluna da haste abaixo (§2.5.11) | `rear` | T6, ~91–99 s (peça R2) | Não medido como série (não medido no spec) | Ela + a peça | Em T1 a peça fina quase some (só uma pontinha no extremo de retirada, fenda de resto fechada); a "resistência" aparece como encaixe, não como tempo |
| V5 | Push-in/wipe diagonal da câmera acoplado à intensidade, sem mudança de pose (§2.5.7, §2.5.8) | `rear` | ~23–28 s; ~55–64 s; ~85–100 s | Não medido no spec | Parceiro (POV/câmera) | Os push-ins são ações do parceiro (aproximar-se); o insert da régua é um gag, não uma mudança de pose |

## V6 — compilação, segmentos A–E (§2.6)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V6-A | Arco de atitude em 5 estágios: contrariedade → surpresa → flerte → envolvimento → saturação, cada um com gatilho de cena (§2.6.1) | `low_front` + `chest_close` | A0 ~0–13 s; A1 ~14–19 s; A2 ~20–30 s; A3 ~31–65 s; A4 ~66–148 s; A5 ~149–155 s | Estágios de ~5–80 s; arco completo ~155 s | Ela | Único segmento de V6 com arco emocional completo; os olhos são o marcador principal (bem abertos → piscando → semicerrados); o rubor cresce monotonicamente |
| V6-A | Mão na cintura, em pé junto ao quadro-negro, repreendendo (legenda "Are you doodling in class again?!") (§2.6.1) | **Pose fora da ROSE** — em pé junto ao quadro-negro | A0, ~0–13 s | ~13 s | Ela | Expressão contrariada; é o estado pré-contato de atitude — sem ele, a cena começaria já no contato |
| V6-A | Surpresa ao ver a peça: olhos bem abertos, rubor, gotas de suor, balões de fala "!!!?" / "IS THAT.." (§2.6.1) | `low_front` (close do rosto) | A1, ~14–19 s | ~5 s | Ela | Corte duro para o close após a cartela de título (13,16–14,16 s, 1,0 s); a surpresa é a reação à visão da peça |
| V6-A | Flerte: um olho piscando/fechado, sorriso leve, rubor; ainda vestida (§2.6.1) | `low_front` (close do rosto) | A2, ~20–30 s | ~10 s | Ela | Sem peça visível no quadro; o flerte é o estágio entre a surpresa e a apresentação |
| V6-A | Apresentação do tronco + oral rasa: a ponta encontra a boca mas a boca não a engole (ponta visível contra os lábios) (§2.6.1, adendo) | `low_front` + `chest_close` | A3 ~31–65 s; A4 ~66–148 s | ~0,7 Hz (±0,15; mergulhos profundos, irregular, com pausas; componente ~1,0–1,1 Hz também presente) | Ela | A peça alterna entre dois pontos — entre os seios e na altura da boca — sem que se resolva contato sustentado; o segmento mais lento de V6 |
| V6-A | Mãos segurando as laterais do tronco (pegada de apresentação, dedos espalmados, sem soltura) (§2.6.1) | `chest_close` | A3–A5, ~31–155 s | Contínuo, ~124 s | Ela | As mãos acompanham o tronco quando ele se inclina; no close (44,4–47,4 s) a haste fica presa entre os seios e eles se abaúlam nas laterais |
| V6-A | Olhos acoplados à fase: abertos quando a cabeça está em cima, fechados/semicerrados quando está embaixo (em contato) (§2.6.1, adendo) | `low_front` | A3–A4, ~40–50 s | Travado à fase do ciclo | Ela | Mesma estrutura do acoplamento de V3 e de V6-D |
| V6-B | Reclinada de pernas elevadas e afastadas, sobre a mesa, vista frontal/lateral, sorrindo para a câmera (§2.6.2) | **Pose fora da ROSE** — reclinada de pernas elevadas (mesma família postural de D) | B0 ~156–162 s; B1 ~163–205 s; B2 ~208–223 s; B3 ~224–229,4 s | ~73 s no total | Ela | A configuração exata das pernas muda por corte (uma estendida para cima, outra flexionada com o pé próximo ao quadril); tronco reclinado ~45–60° da vertical |
| V6-B | Mãos apoiadas nas próprias coxas/quadril — apoio, não manipulação (§2.6.2) | **Pose fora da ROSE** — reclinada de pernas elevadas | B1, ~163–205 s | Contínuo no trecho | Ela | Não seguram a peça nem o parceiro; acompanham a perna quando ela se move |
| V6-B | Ciclo parcial contínuo da peça, sem retirada; pernas, pelve e tronco imóveis — só a peça entra/sai (§2.6.2, adendo) | **Pose fora da ROSE** — reclinada de pernas elevadas | B1–B2, ~163–223 s | ~3,0 Hz (picos de engajamento a cada ~0,33 s; confirmado ~3,01 Hz a 50 fps) | Parceiro (peça) | Acoplamento ausente — o oposto de V5; a pele ao redor do ponto de entrada indenta levemente no engajamento e relaxa na retirada |
| V6-B | Sorriso como marcador estável; some só em B2, quando os olhos se fecham (§2.6.2) | **Pose fora da ROSE** — reclinada de pernas elevadas | B0–B1 sorrindo; B2 ~208–223 s sem sorriso | Regime fixo por ~73 s | Ela | A face é uma rampa lenta (~5 s) enquanto a peça alterna em ~0,5 s — ela não reage a cada ciclo, reage ao estado acumulado |
| V6-B | Tela dividida vertical: close do contato à esquerda + rosto sorrindo à direita, simultâneos (§2.6.2) | **Pose fora da ROSE** — reclinada de pernas elevadas | B3, ~224–229,4 s | ~5,4 s | Ela + edição | Painel esquerdo ~55% (contato ciclando) + direito ~45% (rosto); o único momento do conjunto em que rosto e contato são simultâneos sem espelho |
| V6-C | Aceno com a mão levantada e parada (palma aberta, dedos espalhados), sustentado (§2.6.3, adendo) | `rear` | C0 ~231–272 s; C1 ~272–290 s; C2 ~291–324 s | Sustentado por janelas inteiras (240–250 s e 278–290 s medidas); ~100 s de segmento | Ela | Não é um movimento repetido de levantar/abaixar — é uma pose de mão sustentada, sem frequência própria, desacoplada do ciclo da peça (~2 Hz) |
| V6-C | Olhar por cima do ombro sorrindo para a câmera (§2.6.3) | `rear` | C0–C2, ~231–324 s | ~100 s como estado fixo | Ela | Mesmo gesto de V5, aqui com sorriso em vez de ofego; a outra mão permanece fora de quadro (provavelmente apoiada) |
| V6-C | Ciclo traseiro contínuo, peça nunca retirada (§2.6.3, adendo) | `rear` | C0–C3, ~231–335,3 s | ~1,6 Hz (±0,2; confirmado ~1,60 Hz a 50 fps) | Ela + a peça | Tronco curvado ~70–85° da vertical (quase horizontal, quadril no ponto mais alto); rosto virado ~180° por cima do ombro |
| V6-C | Fluido em dois eventos com limpeza no meio, sem parar o contato; reação é a continuidade (sorriso e aceno mantidos) (§2.6.3) | `rear` | C1 ~272–290 s (onset ~272 s); C2 limpo ~291–324 s; C3 ~324,0–335,3 s (onset ~324,0 s) | Dois eventos de ~18 s e ~11 s; limpeza completa em ~288–290 s | Ela | Um filamento fino em arco liga o contato à altura da mão (278,0–283 s); nem o piscar nem a boca mudam nos 60 quadros de C1 |
| V6-D | Supina de pernas elevadas na vertical e afastadas, pés no ar nos cantos superiores; rosto visível entre as pernas, invertido, olhando para a câmera (§2.6.4) | **Pose fora da ROSE** — supina de pernas para cima | D0 ~337–350 s; D1 ~351–363 s; D3 ~371–388 s | ~55 s no total | Ela | Pernas mantidas elevadas sem apoio visível; pés flexionam/apontam levemente entre quadros — o único movimento das pernas além da oscilação acoplada |
| V6-D | Ciclo parcial contínuo da peça vertical, pernas imóveis (§2.6.4, adendo) | **Pose fora da ROSE** — supina de pernas para cima | D1 ~351–363 s; D3 ~371–388 s | ~2,78 Hz (período 0,36 s; confirmado ~2,77 Hz a 50 fps) | Parceiro (peça) | Pernas não se movem durante todo o evento (confirmado nos quadros 355,0 e 365,0 s); nenhuma mão visível em D |
| V6-D | Fluido escorrendo da região genital sobre as coxas internas com a peça fora de quadro; gramática flash → fluido → flash → retomada (§2.6.4, adendo) | **Pose fora da ROSE** — supina de pernas para cima | D2 ~358,6–364,7 s (~6,1 s); D4 ~387,5–392 s | Peça fora de quadro 360,8–364,0 s (~3,2 s) enquanto o fluido continua escorrendo; flash ~357,6 s e ~364,4–364,6 s | Ela | Não há jato da peça — é escorrimento para baixo; pequeno coração branco junto à cabeça em ~362,4–363,0 s |
| V6-D | Olhos fechados na fase longa/profunda e abertos na fase curta/retirada (§2.6.4, adendo) | **Pose fora da ROSE** — supina de pernas para cima | D1, ex.: 365,4/366,4/367,4 fechados; 365,2/366,2/367,2 abertos e sorrindo | Travado à fase do ciclo | Ela | Igual em estrutura ao acoplamento de V6-A; a face desacopla do ciclo rápido no resto do segmento (rampa lenta) |
| V6-E | Mão esquerda segura a peça clara pela base e acompanha o movimento da cabeça, com solturas e retomadas (§2.6.5) | `low_front` | E1, ~406–442 s | Soltura/retomada observável — a única em V4–V6 | Ela | Quando a cabeça recua, a mão recua junto (coordenação mão–boca); a mão viaja com a peça/cabeça, não fica fixa |
| V6-E | Mão direita segura a peça escura continuamente, sem soltura e sem ciclo (§2.6.5) | `low_front` | E1–E2, ~406–447 s | Contínuo, ~41 s | Ela | A peça escura é objeto segurado, não agente de contato — não há ciclo de movimento visível nela; dedos com unhas vermelhas, pegada firme |
| V6-E | Lambidas em blocos (~4 s) separadas por pausas de ~1,4 s; sem vaivém (§2.6.5, adendo) | `low_front` | E1, 410–420 s medido | Blocos ~4 s, pausas ~1,4 s; componente rápida ~4 Hz (a lambida) e lenta ~0,7 Hz (o balanço/os blocos) | Ela | A ponta da peça clara fica junto à boca/língua, sem inserção; único segmento de V6 sem vaivém |
| V6-E | Mãos do POV seguram a cabeça/cabelo dela (dedos com unhas vermelhas, curvados, estáticos — fixação) (§2.6.5, adendo) | `low_front` | E1, ~406–442 s | Estáticas durante todo E1 | Parceiro | Resolvido a 5 fps em close: dedos, unhas e articulações agarrando o cabelo nos dois cantos; a autoria (mãos do POV) é inferência, a natureza (dedos) é fato |
| V6-E | Fluido facial: filetes finos em voo em arco sobre o cabelo, depois depósito denso e estático (§2.6.5, adendo) | `low_front` | E2, onset ~440,2 s (±0,1 s); filetes em voo 440,2–440,9 s; depósito estabelecido ~441,0 s, persistindo sem mudança em 443–447 s | Evento único; as duas peças ficam estáticas em 443–447 s | Parceiro (jato fino) + ela | Há jato em voo, fino (não espesso como V3); olhos bem fechados o tempo todo; boca bem aberta com a língua estendida para baixo em 443,0–446,0 s, retraindo em ~446,2 s |
| V6-E | Esforço/concentração como estado base (sobrancelhas franzidas), língua para fora funcional (lamber) (§2.6.5) | `low_front` | E1, ~395–442 s | Regime fixo por ~47 s | Ela | Único segmento de V6 com essa expressão; em E2 vira olhos fechados + boca aberta + língua para fora, com corações rosa |
| V6 | Transições entre segmentos por fades para preto (não cortes) (§2.6.0) | — (troca de cena) | Fades em ~154,7–157,2 s; ~229,4–230,8 s; ~335,3–336,5 s; ~392,0–395,2 s (com cartela "the next day..") | Preto total ~0,1 s em cada fade (ex.: ~155,5 s) | Edição | Cada segmento é uma cena independente (pose distinta e, em E, personagem distinta); a gramática é a mesma dos fades do V1 |

## V7 — oral em POV, mão segurando (§2.7)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V7 | Mão dela segura a haste da peça (power frouxo: 3 dedos — indicador, médio e anelar — sobre a frente da haste, unhas roxas; polegar nunca visível) (§2.7.4) | `low_front` | Entra em s 13; contínua até s 66 | ~53 s de pegada contínua; não solta mais após s 13 | Ela | A pegada não muda de tipo em nenhum momento; não há aperto/soltura legível com a intensidade, a batida ou o fluido |
| V7 | Deslizamento lento da mão ao longo da haste, em ciclos próprios, independente da cabeça e do fluido (§2.7.4, §2.7.6) | `low_front` | Janela medida s 55,5–57,0 | Ciclo completo ~1,5 s (meio da haste 55,5 → logo abaixo da glande 56,0 → permanência ~0,5 s → meio da haste 57,0); período ~1,8 s (±0,2 s) | Ela | A curvatura dos dedos varia levemente com a posição do deslizamento (mais enrolada junto à glande, mais estendida no meio da haste), não com a intensidade |
| V7 | Entrada da mão coincide com o alinhamento da peça (diagonal → vertical e centrada, boca na glande) (§2.7.4) | `low_front` | s 12,5 → 13,5 | Transição em ~1 s | Ela | O driver da entrada é alinhamento/estabilização, não intensidade: nada muda na expressão ou no ritmo entre s 12,5 e s 13,5 além da peça e da mão |
| V7 | Oscilação da cabeça ao longo do eixo da peça (aproximação/afastamento); tronco acompanha com leve inclinação (§2.7.1, §2.7.4) | `low_front` | s 1–53 | Período ~1,8 s (±0,2 s); sem aceleração mensurável | Ela | A peça permanece praticamente fixa no centro do quadro; ela move a peça indiretamente com a cabeça — o POV não a move |
| V7 | Olhos travados em lag zero com a oscilação da cabeça (abertos no topo da excursão, semicerrados embaixo, fora de quadro na profundidade máxima) (§2.7.5) | `low_front` | Medido em 1–12 s | Correlação r = −0,79 em lag 0,0 ± 0,2 s (n=330); rampas de ~1 s, não chaveamento | Ela | A alternância (a)↔(b) é função contínua do ciclo, não chaveamento numa fase fixa |
| V7 | Aproximação profunda: só o topo da cabeça é visível (§2.7.2) | `low_front` | s 6–7 | ~1 s | Ela | Profundidade máxima do ciclo; olhos fora de quadro nesse instante |
| V7 | Cabeça inclinada longe para o lado (quase perfil), olhos semicerrados, boca em torno da peça (§2.7.2, §2.7.5) | `low_front` | s 48–53 | ~5 s | Ela | Estado (b) sustentado; o olhar desvia da câmera e a boca fecha em torno da peça sem o "o" aberto |
| V7 | Batida pré-clímax: boca fora da peça, cabeça inclinada e praticamente estática, lábios fechados em linha reta, um olho aberto de lado + outro fechado (§2.7.6) | `low_front` | 53,2–55,0 s | ~1,8 s | Ela | A saída e o retorno são abruptos (1 quadro); a mão não é visível em nenhum quadro da batida — a continuidade da pegada nesse intervalo é não observável |
| V7 | Retorno brusco com fluido simultâneo (primeiro quadro 55,07 s); fios aéreos finos arqueando da ponta, persistentes (§2.7.6) | `low_front` | 55,03–55,07 s retorno; fluido 55,07–~56,7 s | Fios visíveis até ~56,7 s; quantidade de fluido não cresce após ~55,8 s | Ela + a peça | O fluido é simultâneo ao retorno da boca à ponta; não há jatos em arco balístico espesso como em V3; pulsos discretos não contáveis |
| V7 | Aberturas amplas breves da boca (escancarada, língua visível, ponta no lábio inferior) (§2.7.6) | `low_front` | ~56,3 s e ~60,9–61,2 s | ~0,3–0,4 s cada | Ela | A de ~61,0 s não é um segundo evento de fluido (mesmo fio branco fino, sem jato novo); a boca alterna "o" sobre a ponta com pequenas separações |
| V7 | Closes do tronco por corte (apresentação do tronco, sem mudar pose nem fase) (§2.7.2, §2.7.8) | `low_front` / `chest_close` (enquadramento) | s 24–26 (3 s); s 36 (1 s); s 42–43 (2 s) | 3 cortes | Edição | Seio preenche o quadro, ponta da peça no topo, mão segurando a haste; mesmo recurso de "apresentação do tronco" de V3 |

## V8 — curvada traseira com espelho + tapa (§2.8)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V8 | Apontar para a câmera sorrindo, boca aberta (moldura do celular, estado de saudação/convocação) (§2.8.5) | **Pose fora da ROSE** — personagem na tela do celular, de frente | s 0–6 | ~6 s, imagem essencialmente estática | Ela | Único momento de V7–V9 em que a personagem se dirige ao espectador com gesto (apontar) antes da cena |
| V8 | Oscilação do quadril com alternância peça visível/oculta em fase com a distância do quadril (§2.8.4) | `rear` | s 7–40 | ~1 Hz no início; acelera após os tapas: intervalos ~0,79–1,12 s (7–18 s) → ~0,83–0,87 s (22–25 s) → 0,54–0,66 s (25,4–29,5 s) → 0,42–0,50 s (30–36 s) | Ela | Peça visível em s 9–14, 24–27, 30–33 (quadril próximo); oculta em s 15–17, 34–35, 36–40 (quadril afastado); o mecanismo (retirada vs. oclusão) é não observável |
| V8 | Tapa 1 e tapa 2 do parceiro na nádega do lado direito do quadro (palma espalmada, dedos juntos para cima-esquerda, entrando pela base-direita) (§2.8.4, §2.8.10) | `rear` | Contatos 18,25–18,29 s e 19,71–19,75 s | 2 quadros cada (0,08 s); sem apoio nem deslizamento; a mão levanta imediatamente após o contato | Parceiro | Mão flutuante em POV (tom mais escuro que a pele dela, sem braço visível); a mão que aparece no espelho depois (18,33–18,75 s e 19,83–20,42 s) é a mesma se afastando |
| V8 | Blur de impacto unilateral, só na nádega atingida (resposta do tecido) (§2.8.6, §2.8.10) | `rear` | 19,00 s (1 quadro); 20,46–20,50 s (2 quadros) | ~0,71–0,75 s após cada contato | Ela (tecido) | Os blurs de pico de ciclo são bilaterais; estes são unilaterais — não são picos de velocidade do ciclo |
| V8 | Marca da mão em vermelho na nádega atingida (impressão com dedos visíveis), unilateral, persistente (§2.8.9, §2.8.10) | `rear` | Aparece 19,04 s; reforçada 20,54 s; persiste até o fade (~51 s) | ~32 s; fração de vermelho salta de 0,020 para 0,287 em 19,00 s; patamar tardio 0,077–0,085 em 43,5–50,5 s | Ela (marca) | Só a nádega atingida marca — a outra nunca marca; não há terceiro tapa em 33–34 s (o reforço aparente é fase do ciclo) |
| V8 | Reação ao tapa no mesmo quadro do impacto: rosto (b)→(c) no espelho + dois corações rosas surgindo flanqueando o rosto (§2.8.5, §2.8.10) | `rear` | 19,00 s | Reação imediata ao impacto (mesmo quadro), não ao contato (18,25 s, 0,75 s antes); corações persistem até o fade (~51 s) | Ela | O segundo tapa não produz mudança nova de rosto (já em (c)); o corpo não dá sobressalto além do blur local — não há deslocamento do quadril |
| V8 | Pausa de peça oculta antes do fluido, sem oscilação periódica (§2.8.6) | `rear` | 36–41,7 s | ~5 s; largura aparente das nádegas em patamar ~0,93 (36,92–38,79 s), recuo para a base ~0,86 às 39,00 s | Ela | Equivalente da batida de V7 e do recuo de V9; no espelho, olhos semicerrados, boca em "o" pequeno, expressão estável |
| V8 | Fluido: filete único contínuo por gravidade, sem pulsos, sem jato aéreo, sem arco (§2.8.6) | `rear` | Primeira gota 41,67–41,79 s; filete 41,9–42,5 s (auge ~42,0–42,2 s); última gota ~43,08 s; ausente a partir de 43,13 s | Fluxo visível ~1,3 s (41,75–43,08 s); filete ~40 px de largura no auge | Ela | O fluido emerge de entre as nádegas (origem oclusa — a peça nunca aparece) e escorre reto para baixo sobre o lençol, formando poça/estrias |
| V8 | Estado pós-fluido (g): boca e olhos bem abertos, sustentados (§2.8.5, §2.8.6) | `rear` | Primeiro quadro confirmado 43,17 s; sustentado até ~51,2 s | ~8 s — o estado pós-clímax mais longo de V7–V9 | Ela | Transição direta (e)→(g) entre 43,125 s e 43,167 s (1 quadro); o quadril permanece elevado/próximo, sem colapso |
| V8 | Espelho como canal de rosto: reflexo mostra o rosto de frente, sincronizado com a pose, durante `rear` (§2.8.1, §2.8.5) | `rear` | s 7–52 | Contínuo; 6 estados confirmados (a)–(e) + (g), cada um por 4–15 s | Ela | O rosto real nunca é visto diretamente; o reflexo acompanha a cena sem atraso visível — a boca segura cada estado por 4–15 s enquanto o quadril oscila a ~1 Hz, sem travamento de fase |
| V8 | Flash branco único, editorial, precedendo transição de expressão (§2.8.6) | `rear` | 33,71–33,83 s (4 quadros, pico 33,75 s, brilho médio 232,3 vs ~125 da linha de base) | ~0,12 s; único quadro acima de 150 em todo o vídeo | Edição | Precede a transição do rosto (c)→(d) em 34,00 s; nenhuma causa visível na cena — marca transição de expressão, não o fluido |

## V9 — oral de perfil, mão na cabeça (§2.9)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V9 | Dedo indicador levantado (gesto estático, erguido junto ao peito, demais dedos enrolados) (§2.9.1, §2.9.4) | `low_front` (perfil) | s 0–~8 | ~8 s mantido; mesma posição e ângulo em s 1,0 / 4,0 / 8,0 — sem oscilação, tremor ou deslocamento | Ela | Gesto mantido, não movimento; a transição para abaixado cai dentro do flash preto de s 9,4–9,7 e não é observável |
| V9 | Mão do parceiro na cabeça: dedos espalmados sobre o topo da cabeça, pulso para cima-esquerda, viajando com a cabeça (§2.9.4) | `low_front` (perfil) | s 0–37 (contínuo; legível sempre que resolvível, s 10,5–36,0) | Contínuo, ~37 s; sem mudança de abertura dos dedos, pressão ou posição relativa à cabeça — inclusive durante a batida e o início do fluido | Parceiro | A mão acompanha o movimento da cabeça (nunca fica fixa no mundo enquanto a cabeça oscila); não empurra — repousa; é o caso mais limpo do padrão "ponto de contato que acompanha o segmento" |
| V9 | Cabeça inclinada para trás mantida (pescoço estendido, queixo elevado) (§2.9.1) | `low_front` (perfil) | s 0–37 | Contínuo, ~37 s | Ela | Tronco ereto; olhos semicerrados olhando para cima durante todo o perfil |
| V9 | Oscilação da cabeça ao longo do eixo horizontal da peça, com variação de profundidade (§2.9.1, §2.9.4) | `low_front` (perfil) | s 0–29 | Não medido no spec (frequência não medida) | Ela | O tronco acompanha com leve balanço; o perfil é o enquadramento de validação do alinhamento (o POV frontal esconde desvios de eixo) |
| V9 | Saliva: massa branca rendilhada nos lábios + fio pendendo do queixo, terminando em gota no ar (sem tocar a peça) (§2.9.4, §2.9.6) | `low_front` (perfil) | Desde s 0; presente em todas as células de 29,0–34,04 s | Contínuo; fio mais longo ~40 px a 34,96 s → ~90 px, até o meio do peito, a 35,96 s (gotejamento pós-fluido) | Ela | O fio alonga quando a cabeça recua e encurta quando ela avança; não se rompe durante a batida — varia só de comprimento; é o marcador de contato mais legível de V7–V9 |
| V9 | Recuos da cabeça com saliva alongada (§2.9.2) | `low_front` (perfil) | s 18–23; s 28–29 | Não medido no spec | Ela | Cabeça recuada em alguns quadros amostrados; fios de saliva alongados entre boca e peça |
| V9 | Batida pré-clímax: boca aberta e fora da peça, fio de saliva pendendo do queixo (§2.9.2, §2.9.6) | `low_front` (perfil) | s 30–33 | ~4 s amostrados | Ela | O fio não se rompe — está presente em todas as células de 29,0 a 34,04 s; a "ligação visual" é por proximidade/direção, não por fio contínuo boca↔peça |
| V9 | Fluido: massa branca rendilhada surge de repente no ponto de contato, sem trajetória aérea, sem arco, sem jato (§2.9.6) | `low_front` (perfil) | Primeiro quadro 34,08 s (último limpo 34,04 s) | Transição em 1 quadro (40 ms); evento único, sem pulso adicional; massa estática de 34,08 a ~37,9 s | Ela + a peça | A cabeça não se move entre 34,04 e 34,08 s; nenhuma mudança de expressão no início do fluido (olhos semicerrados antes, durante e depois) |
| V9 | Dissolve perfil→frontal, mesma pose, só a câmera muda (§2.9.2, §2.9.7) | `low_front` | s 38 | Dissolve em dupla exposição (fantasma do perfil sobre o rosto frontal) | Edição | O corpo não muda de pose no corte (a boca continua na peça); mesmo padrão "câmera ≠ pose", aqui com dissolve |
| V9 | Corações rosas flutuando ao redor da cabeça no trecho frontal (§2.9.5) | `low_front` (frontal) | Primeira aparição no dissolve de s 38; persistem até s 46 | ~8 s | Ela (marcador gráfico) | Marcador gráfico de estado, não estado corporal; só existe no trecho frontal |
| V9 | Loop fechado: fade para escuro e reinício do ciclo em perfil idêntico à abertura (§2.9.2, §2.9.8) | `low_front` (perfil) | Fade s 47–48; reinício s 49 | Flash preto de ~0,4 s totalmente preto em s 9,4–9,7 (luminância ~23,0) esconde a troca do gesto do dedo | Edição | O vídeo é um loop fechado com duas batidas editoriais (flash em s 9,5; fade+restart em s 48–49) |

## V10 — oral em perfil, "testing" (dois tamanhos) (§2.10)

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V10 | Entrada deslizante da peça: desliza da direita para dentro do quadro, a ponta chega a ~x=700 em ~t=10 s; a boca está aberta, língua para fora, esperando (§2.10.2) | `low_front` (perfil) | s 7–8 (entrada); fade-in s 4,75–5,96 | ~1–3 s de deslizamento | Parceiro (peça) | A personagem aparece sozinha antes da peça (fade-in); a boca espera aberta — a entrada é deslizante, não encaixe súbito |
| V10 | Loop oral com a peça pequena: boca abre (língua para fora) no recuo, fecha em torno da peça no avanço (§2.10.2, §2.10.4) | `low_front` (perfil) | s 6–41,6 | ~0,63 Hz (período ~1,6 s) em 10–40 s | Ela | A língua aparece só no recuo, nunca durante o avanço engajado; é a posição de repouso da boca fora da peça, não lambida como regime |
| V10 | Cartões de diálogo como máquina de estados (abertura impaciente → meio → encerramento inconclusivo → continuação marcada) (§2.10.2, §2.10.8) | `low_front` (perfil) | Abertura s 0–4,6 ("HEY, HURRY UP." / "TAKE IT OUT ALREADY."); meio s 41,6–45,8 ("NOT YET..." / "WE'RE JUST GETTING STARTED ♥"); encerramento s 114,5–119,5; continuação s 120,5–123,9 | 4 blocos sobre preto, mesma caixa lilás | Ela (texto) | Os cartões de abertura precedem a entrada da peça — são impaciência de abertura, não reação ao tamanho; os do meio marcam o degrau de tamanho como os inserts da régua no V5 |
| V10 | Degrau de tamanho 1: haste ×1,65, glande ×~1,7–1,9 (§2.10.6) | `low_front` (perfil) | ~45,8–46,2 s (cartões + flash/brilho branco 45,83–46,17 s, 9 quadros) | Haste 73–75 px → 122–123 px (x=880); glande ~60×50 px → ~100×95 px | Parceiro (peça, editorial) | O crescimento mensurável é grossura + glande; o comprimento é não observável como razão limpa (o suporte também muda) |
| V10 | Degrau de tamanho 2: haste ×1,18 sobre o passo 1 (§2.10.6) | `low_front` (perfil) | ~62 s, sem flash e sem cartão | Haste 122–123 px → 141–146 px (×1,95 sobre a peça pequena) | Parceiro (peça, editorial) | A separação entre "segundo degrau discreto" e "engrossamento gradual" não é limpa — estimativa com dois patamares, não rampa monotônica |
| V10 | Transitório irregular de ritmo por ~20 s após o degrau de tamanho (§2.10.6) | `low_front` (perfil) | Janela 47–70 s | ~20 s sem pico limpo de FFT — só deriva lenta (0,04–0,13 Hz) | Ela | Análogo oral do transitório de adaptação do V5 (§2.5.11); aqui o transitório é no ritmo, não no avanço — e dura mais (~20 s) |
| V10 | Loop oral com a peça grande: ritmo dobra, cabeça passa mais tempo profunda (§2.10.6) | `low_front` (perfil) | 70–96 s | ~1,3 Hz (período ~0,77 s) | Ela | Não há aceleração gradual dentro de cada fase — o ritmo muda no degrau, não em rampa |
| V10 | Escada por tamanho: blush forte, fio de saliva ~52 s, lágrima ~78 s, filete escorrendo ~90 s (§2.10.5, §2.10.6) | `low_front` (perfil) | Fio de saliva ~52,0 s (visível em 52,04 s); lágrima ~78 s (gotícula → filete até ~90 s) | Estágios por tamanho, não por tempo | Ela | A peça pequena sustenta (a)/(b) por ~36 s sem progressão; a peça grande produz (c) em ~30 s; não há lágrima em nenhum quadro da peça pequena |
| V10 | Blink preto de 3 quadros no meio do loop, sem cartão e sem mudança de pose (§2.10.2) | `low_front` (perfil) | 52,08–52,17 s (quadros 1251–1253) | 3 quadros (~0,09 s) | Edição | Corte seco para preto no meio do loop — batida editorial |
| V10 | Clímax sem pausa prévia: boca engajada até o flash; fluido ~0,4 s depois do flash, simultâneo à saída da boca (§2.10.7) | `low_front` (perfil) | Flash 96,42–96,54 s (4 quadros); primeiro quadro com fluido ~96,9 s (último limpo 96,83 s; primeiro 96,92 s) | Boca sai da peça em ~0,1 s (em 97,0 s a peça já está claramente fora) | Ela + a peça | Caso sem pausa do caminho fora (como V6-E2), contraponto a V7/V9; o fluido aparece como respingo/depósito sobre haste/base e boca, sem arcos balísticos, sem fios aéreos, sem trajetória em voo; evento único, sem pulsos |
| V10 | Loop pós-fluido mais escuro, com resíduo hachurado/pontilhado; a peça volta a engajar (§2.10.7) | `low_front` (perfil) | s ~106–112 | ~6 s; sem fluido novo | Ela | Boca em torno da haste, olhos fechados com lágrima; não há relaxamento, afastamento nem retorno a neutro; fade ~112–113,25 s |
| V10 | Oral sem mãos: nenhuma mão em nenhum quadro; a peça é ancorada no suporte (barra vertical branca à direita) (§2.10.4) | `low_front` (perfil) | Todo o vídeo (1 fps + 24 fps nos trechos de transição) | Contínuo, 128,7 s | — | Caso-limite oposto ao V7: a peça se sustenta pelo suporte, não pela pegada; a peça não se move com a cabeça — a cabeça se move ao longo dela |

---

## Resumo por vídeo

| Vídeo | Ações | Poses ROSE | Poses fora da ROSE |
|---|---|---|---|
| V1 | 12 | `stand_lean`, `chest_close` (enquadramento) | Abraço frontal em pé; reclinada (C1) |
| V2 | 5 | — (variante de `chair`) | Ajoelhada/sentada de frente para o encosto |
| V3 | 12 | `low_front`, `chest_close` | — |
| V4 | 7 | `prone` | — |
| V5 | 9 | `rear` | Insert frontal com régua |
| V6 | 27 (A 7, B 5, C 4, D 4, E 6, + 1 transição) | `low_front`, `chest_close`, `rear` | Em pé junto ao quadro (A0); reclinada de pernas elevadas (B); supina de pernas para cima (D) |
| V7 | 11 | `low_front`, `chest_close` (enquadramento) | — |
| V8 | 11 | `rear` | Personagem na tela do celular (s 0–6) |
| V9 | 11 | `low_front` | — |
| V10 | 12 | `low_front` | — |
| **Total** | **117** | | |

### 6.2 Faixa V11–V20 (44 ações)


Fonte: `VIDEO_REPRODUCTION_SPEC.md` §§2.11–2.20 (linhas 3780–5678). Todas as medições são do spec; nada foi re-medido. Quadros de referência em `reference-frames/v11`–`v20` conferidos visualmente (amostra por vídeo). Quando o spec não mede um dado, está escrito "não medido no spec".

Convenção de pose: nome de pose da ROSE quando mapeável (`oral`, `rear`, `chair`, `low_front`, `prone`, `stand_lean`, `chest_close`, `free`); caso contrário, nome descritivo + "pose fora da ROSE".

| Vídeo | Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|---|
| V11 | Desabotoar o pijama em dois tempos: as duas mãos puxam as abas para os lados (abertura parcial no alto) → as abas voltam e o pijama fecha → puxam de novo e abre por inteiro; as abas caem para os lados do tronco (§2.11.4) | Supina na cama — **pose fora da ROSE** (supina não existe na ROSE) | 1º tempo ~0,58–1,0 s; fecha ~1,1–1,25 s; 2º tempo ~1,3–1,5 s | Dois tempos em ~1 s; abertura parcial → fecha → total | Parceiro (mãos flutuantes) | Movimento contínuo sem corte; o "abre, fecha, abre" é o tease; as mãos dela nunca participam — só as flutuantes |
| V11 | Retirar o sutiã: uma mão pressiona o abdômen como âncora e o sutiã desliza para baixo como um todo, com blur, e some abaixo do quadro (§2.11.4) | Supina na cama — **pose fora da ROSE** | Mão no abdômen ~2,4–4,35 s; deslize ~4,3–4,5 s | Deslize em ~0,2 s | Parceiro (mão flutuante) | A mão ancora antes de a peça deslizar; não há desengate visível — o mecanismo é deslizar para baixo e sumir |
| V11 | Trazer a peça e posicioná-la: uma mão flutuante traz a peça da direita na horizontal, gira-a para a vertical entre os seios e a posiciona (§2.11.4) | Supina na cama — **pose fora da ROSE** | ~6,0–7,0 s (entra no centro ~6,3 s; vertical e em posição ~7,0 s) | ~1,0 s | Parceiro (mão flutuante) | A mão some depois de posicionar; a peça fica sozinha entre os seios até as mãos do titjob chegarem (~12,4 s) |
| V11 | `titjob` sem mãos: a peça oscila verticalmente entre os seios, sem mãos flutuantes (§2.11.4) | Supina na cama — **pose fora da ROSE** (`chest_close` é a pose ROSE correspondente ao `titjob`, mas a pose supina não existe) | ~7,0–12,4 s | Período ~0,85 s (0,7–1,0 s), ~1,2 Hz; excursão da ponta ~0,20 da altura do quadro (~140 px) | Parceiro (a peça) | A peça nunca sai do sulco — não há retirada nem pausa; o sulco fica mais aberto sem as mãos |
| V11 | `titjob` com mãos: duas mãos flutuantes, uma por seio, na lateral externa, dedos enrolados, apertando os seios um contra o outro ao redor da haste; pegada fixa (§2.11.4) | Supina na cama — **pose fora da ROSE** | ~12,4–31,75 s | ~19,35 s (~23 ciclos a ~1,2 Hz); pegada sem abrir/fechar com o ciclo | Parceiro (mãos flutuantes) | As mãos entram as duas ao mesmo tempo e ficam sempre na mesma posição; quem se move é a peça, não a pegada |
| V11 | Fluido depositado: fios brancos finos surgem já depositados sobre rosto, pescoço e peito, sem jato aéreo nem trajetória em voo; 3 flashes brancos marcam onset e engrossamentos (§2.11.6) | Supina na cama — **pose fora da ROSE** | Flash 1 ~27,80 s; onset ~28,4–28,5 s; flash 2 ~28,50 s; flash 3 ~29,62 s; engrossamento 28,6–29,5 s e 29,9–31,75 s | Evento único, sem pulsos contáveis; o `titjob` continua ~3,3 s após o onset, até ~31,7 s | Parceiro (fluido) / ela recebe | O ciclo não pausa nem acelera antes do clímax; o fluido engrossa em número e cobertura (fração branca 0,32 → 0,47–0,49) sem mudar a expressão dela |
| V11 | Saída por corte: a peça e as duas mãos flutuantes somem juntas num corte; resíduo congelado (quadro estático, sem escorrimento nem limpeza) até o dissolve (§2.11.6) | Supina na cama — **pose fora da ROSE** | Saída ~31,75 s; resíduo ~31,8–38,8 s; dissolve ~39,5–39,9 s | Resíduo congelado ~7 s | Parceiro (saída) | A saída é por corte editorial, não por deslize; depois dela nada mais se move |
| V11 | Mãos dela estáticas como pose: braço direito levantado junto à cabeça, esquerdo ao lado do corpo, o vídeo inteiro — nunca participam de nada (§2.11.1) | Supina na cama — **pose fora da ROSE** | t=0 até o reinício | Vídeo inteiro (41,6 s) | Ela (estado, não ação) | É o caso mais limpo de "mãos dela como pose, não como ação" — o contraste com as mãos flutuantes que conduzem tudo |
| V12 | Puxar o zíper para baixo em pinça: a mão esquerda pinça o cursor (polegar + indicador) e desce num puxão único, lento-rápido-lento, sem paradas (§2.12.4) | De frente para a câmera, cabeça aos quadris — **pose fora da ROSE** (postura inferior não observável no spec) | Cursor desce 0,17–1,00 s; rastejo até o repouso ~1,50 s; mão em repouso sobre o cursor em y≈0,90 de ~1,5 s ao fim | Percurso y 0,35 → 0,90 (~0,55 da altura do quadro); lento ~0,53 alturas/s no início, rápido ~1,4 alturas/s no meio (0,50–0,83 s) | Ela (mão esquerda) | Um só puxão contínuo; a mão começa levantada junto à boca (f1–5) e desce ao peito para pinçar o cursor (f6–11) antes de puxar |
| V12 | Abertura com atraso + "pop" e "squash": as abas se afastam empurradas pelos seios depois que o cursor passa; os seios saltam para fora ("pop") e assentam ("squash") (§2.12.4) | De frente para a câmera — **pose fora da ROSE** | Abertura 0,33–1,90 s; "pop" 1,50–1,57 s; "squash" 1,60–1,63 s; máxima abertura 1,83–1,90 s | Largura da pele no meio do peito 0 → ~0,57 final (pico 0,619 no "pop"); segue crescendo ~0,9 s depois de o cursor parar (~1,0 s) | Ela (os seios empurram as abas) | O tecido cede com atraso — a abertura continua depois que o cursor para; o "pop" é o beat da saída dos seios, seguido do assentamento |
| V12 | Snap do rosto na revelação: olhos semicerrados olhando para o lado → fechando progressivamente → abrem bem de repente, olhando para a câmera, no instante da exposição total (§2.12.5) | De frente para a câmera — **pose fora da ROSE** | Estágio A 0–0,47 s; B 0,50–1,60 s; snap B→C em 1,67 s (fechados em f49, 1,60 s → bem abertos em f51, 1,67 s); mantido até 3,90 s | Transição de olhar em ~0,07 s | Ela | O snap coincide com a exposição total e com o "pop" dos seios — o rosto é chaveado à revelação, não a um evento de fluido (não há fluido) |
| V12 | Balanço suave final dos seios no estado aberto mantido: onesie aberto, seios expostos, mão em repouso no cursor (§2.12.2, §2.12.3) | De frente para a câmera — **pose fora da ROSE** | ~2,10–3,90 s | Balanço ±0,005 na largura, período ~0,3–0,5 s | Ela (estado) | Depois do snap, nada mais muda — o estado aberto é o próprio fim do arquivo |
| V13 | Contato engajado com rampa de intensidade: peça engajada entre as nádegas, haste curta visível, movimento suave que cresce para vigoroso, sem ritmo estacionário (§2.13.2, §2.13.4) | Traseira em close — pose corporal **não observável** no spec (enquadramento corta abaixo das nádegas); aproxima-se de `rear` | 0–~18 s (suave 0–~10 s; vigoroso ~10–18 s) | Energia de movimento 1,2 → 3,9 por s; frequência de vaivém não mensurável (FFT sem pico periódico) | Os dois (contato) | Rampa lenta, sem evento delimitável; o balanço das nádegas é conjunto, não alternado (correlação +0,46 entre os lados) |
| V13 | Retirada da peça: a haste visível alonga (curta em 18 s → longa em 20 s) e o movimento cai (§2.13.2, §2.13.4) | Traseira em close — pose corporal **não observável** | ~18–20 s | ~2 s; energia de movimento 2,23 → 0,63 | Parceiro (retirada) | A retirada separa os dois estados; não há pausa pré-retirada delimitável — a retirada faz o papel da pausa |
| V13 | Fluido depositado em filetes na haste retirada: filetes brancos ramificados aparecem já depositados sobre a haste, sem jato nem gotas em voo (§2.13.4, §2.13.6) | Traseira em close — pose corporal **não observável** | Onset ~20,5 s; filetes presentes até o fim (23,85 s) | Retirada→fluido ~0,5–2,5 s; sem pulsos | Parceiro (fluido) | Em 20 s a haste está limpa; em 22 s carrega filetes — o fluido aparece como resíduo já depositado; terceiro caso traseiro "nunca aéreo, sempre depositado" (V5, V8, V13) |
| V13 | Símbolo rosa infla no evento: marcador gráfico (círculo com quadrado no centro) presente o vídeo inteiro, cresce ~2× a partir de ~18 s (§2.13.6) | Traseira em close — pose corporal **não observável** | Crescimento ~18–24 s | Fração rosa ~0,21 até ~18 s → ~0,47 em 22–24 s | Marcador gráfico (não é ação de personagem) | O crescimento concentra-se nos últimos ~6 s e é maior que o das nádegas — parte é do marcador, não só do zoom lento |
| V13 | Parada pós-fluido: quase-parada com os filetes na haste retirada e o símbolo grande, até o fim do arquivo (§2.13.2, §2.13.6) | Traseira em close — pose corporal **não observável** | ~19–23,85 s | Energia de movimento 0,37–0,63 por s | Os dois (estado) | Sem relaxamento, afastamento, retorno a neutro nem saída da pose — o estado pós-fluido é o fim do arquivo |
| V14 | Balanço do peito com a roupa: peito balançando em regime estacionário, blusa vinho justa acompanhando; o tecido justo segue o corpo com lag zero (§2.14.3) | De frente para a câmera, boca à cintura — **pose fora da ROSE** (postura inferior não observável) | 0–42,19 s, estado único estacionário | ~1,75 Hz (período ~0,57 s); centroide da pele faixa ~10% da altura do quadro; ponto do V faixa ~14,8% | Ela (o corpo balança; a roupa acompanha) | Um só regime, sem evento nem mudança; correlação centroide↔ponto do V +0,953 com lag 0 quadros a 60 fps — o tecido justo não atrasa |
| V14 | Decote estica com o balanço: o V abre e fecha — estreita em cima e alarga embaixo quando o peito sobe, e vice-versa (§2.14.3) | De frente para a câmera — **pose fora da ROSE** | 0–42,19 s | Mesma frequência do balanço, ~1,75 Hz; largura do decote em y=0,40 faixa ~18,8% da largura do quadro | Ela (tecido) | A abertura muda de forma, não desliza sobre o corpo: largura em y=0,40 anti-correlacionada com o centroide (−0,738), em y=0,50 positivamente correlacionada (+0,842) |
| V14 | Pingente pendular: o pingente de lua crescente é o único elemento solto — balança com movimento próprio, sem seguir o peito (§2.14.3) | De frente para a câmera — **pose fora da ROSE** | 0–42,19 s | Em x na frequência do balanço (FFT 1,733 Hz, faixa 6,4% da largura); vertical com componente em 1,73 Hz sobre deriva lenta dominante | Acessório (pingente) | O laço, preso ao tecido, cavalga a roupa sem movimento próprio (FFT 1,756 Hz em x, quase estático em y) — o contraste define o que é solto e o que é preso; lag do pingente não medido no spec |
| V15 | Vaivém traseiro em POV: peça engajada entre as nádegas, pelve balançando em ritmo que varia ao longo do vídeo; nádegas movem-se juntas (§2.15.3) | De quatro, debruçada sobre a cama, de costas para a câmera — **pose fora da ROSE** (a ROSE não tem pose de quatro) | 0–57,68 s | ~1,2 Hz no trecho estacionário (20–40 s), ~1,35–1,4 Hz no início e no fim; centroide das nádegas faixa p10–p90 ~0,13 da altura do quadro (30–45 s); correlação entre os lados +0,979 na seção estacionária | Os dois (o vaivém; ela apoiada na cama) | O ritmo não é uma frequência única fixa — varia por trecho; o balanço é conjunto da pelve, sem alternância literal |
| V15 | Olhar para trás em 4 janelas: rosto virado para a câmera em vista 3/4, tronco torcido, sorriso leve e boca aberta; entre as janelas, a nuca (§2.15.5) | De quatro, debruçada — **pose fora da ROSE** | ~0–5 s, ~20–23 s, ~40–47 s e ~53–57 s (total ~22 s de 57,68 s, ~38% do vídeo) | 4 janelas de ~3–7 s cada | Ela | Janelas recorrentes, não gatilhadas por evento; yaw cabeça-vs-pelve ~120–150° (central ~135°): torção do tronco ~30–45° + yaw da cabeça ~70–90° — giro de cabeça + tronco, não torção cervical de ~180° |
| V15 | Braço direito estende-se para trás no olhar final, em direção ao parceiro (mão perto da perna dele) (§2.15.1, §2.15.5) | De quatro, debruçada — **pose fora da ROSE** | ~53–57 s | Duração não medida no spec (dentro da janela final de olhar) | Ela | A extensão do braço acompanha a torção do tronco do olhar final; não há pegada na peça em nenhum quadro |
| V15 | Fluido depositado com gotejamento por gravidade: filetes brancos sobre a haste exposta e nas nádegas; um fio desce pela nádega direita e outro pela perna do parceiro; o vaivém continua depois (§2.15.6) | De quatro, debruçada — **pose fora da ROSE** | Onset ~52 s (primeiro visível no quadro de 52 s; sinal branco na haste 0,0009 → 0,0044 em 54–56 s); persiste até o fim | Retirada→fluido ~0 s (o fluido aparece junto com a exposição da haste); sem jato, sem pulsos | Parceiro (fluido) / ela continua o vaivém | Ao contrário do V13 (que para), o vaivém continua após o evento (~1,35 Hz em 40–58 s); a haste fica marcadamente mais exposta (retirada parcial — fração escura 0,18 → 0,39), mas a ponta permanece entre as nádegas |
| V15 | Inclinar-se para a frente (mudança de pose): ela inclina-se e a haste fica mais exposta (§2.15.2, §2.15.3) | De quatro, debruçada — **pose fora da ROSE** | ~20 s | Não medido no spec (duração da inclinação) | Ela | A mudança é gradual e o vaivém não pausa; a haste mais exposta é o marcador visível da inclinação (fração escura 0,095 → 0,210) |
| V16 | Recline de sentada ereta para deitada de costas, em movimento contínuo, sem corte nem fade, câmera fixa (§2.16.3) | Sentada ereta na cama → deitada de costas — **pose fora da ROSE** (nem sentada ereta nem supina existem na ROSE) | ~1,75–2,5 s (quadros ~105–150) | ~0,75 s; centroide vertical do rosto 0,153 → 0,201; brilho da banda superior 80 → 177 | Ela | O que a torna sutil: (1) sem corte nem fade; (2) câmera fixa, rosto no mesmo lugar do quadro; (3) recline parcial e modesto (cabeça desce só ~0,05 da altura do quadro); (4) a ação não pausa — o engajamento continua; (5) a mudança de fundo (cabeceira → lençol) é consequência do corpo se mover |
| V16 | Janela raio-X presente desde o quadro 0: slot vertical vermelho-rosado sobre a virilha mostrando o canal em corte, a peça dentro dele e filetes brancos persistentes ao redor da haste (§2.16.2) | Sentada ereta → deitada — **pose fora da ROSE** | Quadro 0 até o fim (6,95 s) | Janela estável (não pisca, não se move, não muda de tamanho); ponta da haste na cauda y 0,647–0,662, desvio-padrão 0,005 | Dispositivo de apresentação (não é ação de personagem) | O branco dentro da janela é persistente (estado do canal), não um evento: está presente desde o quadro 0, sem onset, jato ou pulso; a peça permanece engajada o clipe inteiro |
| V16 | Mãos do parceiro segurando os quadris/coxas dela o clipe inteiro, sem soltar — apoio/controle do quadril durante o recline e o engajamento (§2.16.5) | Sentada ereta → deitada — **pose fora da ROSE** | 0–6,95 s | Centroide vertical das mãos ~0,83–0,88 da altura do quadro, estável | Parceiro (mãos em POV) | As mãos se movem pouco e não soltam durante a transição — o apoio é contínuo, não um gesto pontual |
| V16 | Rosto acompanha a transição: olhos abertos → olhos fechados + sorriso logo após deitar → olhos abertos com a boca levemente aberta (§2.16.3) | Sentada ereta → deitada — **pose fora da ROSE** | Olhos abertos 0–1,5 s; fechados + sorriso ~2,5 s; abertos com boca levemente aberta 5–6,9 s | Não medido no spec (durações exatas das fases do rosto) | Ela | A expressão muda com a transição e com a intensidade acumulada, não com nenhum evento de fluido (não há evento de fluido no clipe) |
| V17 | Vaivém rápido na abertura: ponta da haste oscila entre y 0,67 e 0,72; o ciclo mais rápido do conjunto (§2.17.2) | Sentada ereta na cama — **pose fora da ROSE** | t=0–2 s | ~3,0 Hz (período ~0,33 s); amplitude ~0,05 da altura do quadro (~32 px); 12 cruzamentos de zero em 2 s | Os dois (o vaivém) | Regular e rápido na abertura; depois que a janela surge (t>3,5 s) o vaivém some da medida e o regime muda para engajamento mantido, sem evento marcando a mudança — transição de regime gradual |
| V17 | Janela raio-X surge no meio do clipe: ausente no início, tênue, depois totalmente presente com a mesma geometria do V16 (§2.17.3) | Sentada ereta na cama — **pose fora da ROSE** | Onset ~3,0–3,5 s; fade-in de ~0,5 s (ausente em t=2,5 s; tênue em t=3,25 s; presente em t=3,75 s) | Fade-in ~0,5 s; depois fica até o fim | Dispositivo de apresentação | A cena continua a mesma — só a visualização do canal aparece; sugere que a visão raio-X pode ser um modo que se ativa, não precisa estar sempre ligada |
| V17 | Engajamento mantido na cauda: após a janela surgir, a ponta da haste estabiliza e a peça fica engajada, com movimento residual pequeno (§2.17.2) | Sentada ereta na cama — **pose fora da ROSE** | t=4–7 s | Ponta da haste faixa 0,697–0,728, desvio-padrão 0,008 | Os dois (estado) | Sem retirada; a mudança de regime (vaivém → mantido) é gradual, sem corte, pausa ou evento |
| V17 | Mãos do parceiro pulsando: seguram os quadris pelas laterais, dedos espalmados, apertam e afrouxam no ritmo do vaivém na abertura (§2.17.1) | Sentada ereta na cama — **pose fora da ROSE** | Abertura do clipe (t=0–2 s, junto com o vaivém) | Pulso no ritmo do vaivém (~3,0 Hz); duração exata não medida no spec | Parceiro (mãos em POV) | As mãos são mais proeminentes aqui que no V16 e o aperto é rítmico — acompanha o ciclo em vez de ser apoio estático |
| V18 | Vaivém estável, feito pelo parceiro: a pelve dele oscila para a frente e para trás; o corpo dela fica praticamente parado, apoiado na cama (§2.18.3) | De quatro na cama — **pose fora da ROSE** (a ROSE não tem pose de quatro) | 0–6,97 s, estável o clipe inteiro | ~1,0 Hz (6 cruzamentos de zero em 0–3 s; 8 em 3–7 s; FFT em 1,0 Hz); centroide dele x 0,692–0,731, desvio-padrão 0,0121 | Parceiro (o vaivém) / ela apoiada | A cabeça dela acompanha o ciclo (pico em 1,01 Hz) acoplada ao vaivém, sem mover o corpo — o movimento é dele, ela é o apoio |
| V18 | Janela raio-X oval em perfil: oval vermelha sobre o quadril/nádega mostrando o canal em corte de perfil, com pregas desenhadas, a haste entrando na horizontal e o anel da abertura (§2.18.2) | De quatro na cama — **pose fora da ROSE** | Quadro 0 até o fim (6,97 s) | Janela estável (x 0,588–0,747; y 0,447–0,703; fração de vermelho ~0,013–0,016); sem fluido branco visível dentro (fração 0,0 em t=2/4/6,9 s) | Dispositivo de apresentação | A borda é suave — a pele ao redor está ruborizada e funde-se com a pele dela, sem contorno duro; mostra o comprimento do canal e o caminho da haste, ao contrário do slot frontal do V16/V17 |
| V18 | Parceiro masculino visível de corpo inteiro: ajoelhado atrás dela, tronco inclinado para a frente, braços estendidos, mãos apoiadas na cama ao lado dos quadris/cintura dela, cabeça em perfil olhando para baixo (§2.18.1) | De quatro na cama — **pose fora da ROSE** | 0–6,97 s | Presente o clipe inteiro; expressão dele não legível (não medida no spec) | Parceiro (corpo inteiro) | Primeiro parceiro visível de corpo inteiro do conjunto (nos outros ele é só mãos/peça em POV); pele marrom, bem mais escura que a pele pálida dela — o contraste de tons é parte do desenho |
| V18 | Rosto dela intensifica ao longo do clipe: olhos meio abertos em t=1 s → fechados (apertados) em t=6,5 s, rubor mais forte; boca levemente aberta (§2.18.4) | De quatro na cama — **pose fora da ROSE** | t=1 s → t=6,5 s | Intensificação gradual ao longo de ~5,5 s | Ela | A expressão muda com a intensidade acumulada, não com evento — não há evento de fluido no clipe |
| V19 | Contato oral mantido: a peça fica na boca dela com pequenos movimentos de cabeça/boca, sem vaivém periódico (§2.19.3) | Supina na cama, braços atrás da cabeça — **pose fora da ROSE** (`oral` na ROSE não é supina) | Peça engajada t≈1,4–4,7 s | Sem ciclo mensurável (FFT da energia de movimento com pico em 0,33 Hz, fatia 0,28 — sem pico dominante) | Parceiro (a peça) / ela recebe | É contato mantido, não vaivém rítmico — o oral aqui não tem ritmo a reproduzir |
| V19 | Mão do parceiro na cabeça dela o clipe inteiro, dedos no cabelo, segurando a cabeça durante o oral (§2.19.1) | Supina na cama — **pose fora da ROSE** | 0–6,89 s, o clipe inteiro | Presente do início ao fim, sem soltar | Parceiro (mão em POV) | Segunda referência de "mão na cabeça" do conjunto (depois do V9, de perfil) — aqui em POV frontal; a mão chega e fica, não é um gesto pontual |
| V19 | Fluido em filetes: fios brancos ligando a boca dela à peça retirada, sem jato aéreo, sem arcos, sem gotas em voo, sem pulsos (§2.19.2) | Supina na cama — **pose fora da ROSE** | Onset ~4,7 s (fração de branco 0,0044 em 4,7 s → 0,032 em 6,5–7,0 s); persiste até o fim | Evento único, sem pulsos; a peça já está retirada no onset (em t=5,0 s a glande está fora da boca, com um fio ligando-a aos lábios) | Parceiro (fluido) | Terceiro caso oral depositado (depois de V9 e V10): a retirada antes do onset produz filetes; a boca fica aberta depois, com a língua para fora |
| V19 | Braços dela atrás da cabeça: cotovelos abertos para os lados, mãos atrás da nuca, cabeça no travesseiro — ela não usa as mãos no oral (§2.19.1, §2.19.6) | Supina na cama — **pose fora da ROSE** | 0–6,89 s, o clipe inteiro | Presente o clipe inteiro | Ela (pose) | Os braços ficam fora do caminho por decisão dela; o controle é todo do parceiro (mão na cabeça + peça) |
| V20 | Puxar o jeans para baixo com as duas mãos: mãos na cintura/quadris, jeans desce até as coxas e fica lá; nádegas nuas (com calcinha fio) ficam para a câmera (§2.20.1, §2.20.3) | Em pé, levemente inclinada para a frente, de costas — **pose fora da ROSE** (não mapeada no spec) | Movimento t≈0,9–1,3 s; jeans abaixo das nádegas em t≈1,5 s, até o corte em 4,95 s | Gesto de ~0,4 s; estado "jeans nas coxas" mantido ~3,5 s | Ela (as duas mãos) | O jeans desce mas não some — fica nas coxas; a calcinha permanece vestida o segmento inteiro; confirma a regra "não removida totalmente → permanece" |
| V20 | Balanço lento e irregular das nádegas depois que o jeans desce (§2.20.2) | Em pé, inclinada para a frente, de costas — **pose fora da ROSE** | t≈1,5–4,95 s | Energia de movimento 0,59–1,13 por s; sem vaivém periódico (FFT com pico em 1,01 Hz, fatia 0,12 — sem pico dominante) | Ela | Balanço lento e irregular, não ciclo rítmico como V15 (~1,2 Hz) ou V17 (~3,0 Hz) |
| V20 | Retirar a jaqueta em pé, com a própria mão: puxa a jaqueta para baixo atrás das costas; em t=6,5 s ela está meio caída, pendurada atrás dela (§2.20.1, §2.20.3) | Em pé, em 3/4 — **pose fora da ROSE** (não mapeada no spec) | Segmento 2: t=5,0–6,92 s | Ação de mão única, sem ciclo; duração do gesto não medida no spec | Ela | A jaqueta sai mas não some — fica pendurada atrás dela; segundo gesto do auto-despir em dois tempos (jeans + jaqueta) |

## Notas de encenação (não são ações de personagem, mas afetam a naturalidade)

- **V11:** câmera fixa o vídeo inteiro; 3 flashes brancos (~27,80 / ~28,50 / ~29,62 s) marcam o clímax; loop fechado com dissolve pontilhado + azul sólido e reinício na pose de abertura (§2.11.8).
- **V12:** câmera fixa; bolhas decorativas nas bordas a partir de ~1,67 s; arquivo termina aberto, reinício por corte seco (§2.12.8).
- **V13:** câmera fixa; zoom lento de aproximação [ESTIMATIVA] (§2.13.8); não é loop.
- **V14:** câmera fixa; primeiro e último quadros quase idênticos (loop de balanço estacionário) (§2.14.8).
- **V15:** câmera fixa, POV baixo traseiro; quarto vivido legível (prateleira com pôsteres, violão, luminária de tripé, sofá, pôster "JUST LISTEN") — primeira referência de cenário do conjunto (§2.15.8, §2.15.9); não é loop.
- **V16:** câmera fixa, frontal em POV; não é loop (§2.16.6).
- **V17:** câmera fixa, frontal em POV; não é loop (§2.17.5).
- **V18:** câmera fixa em perfil lateral; não é loop (§2.18.5).
- **V19:** POV frontal com zoom-out contínuo de re-enquadramento nos primeiros ~1,4 s, depois fixa; animação a 12 fps (container 60 fps); não é loop (§2.19.3, §2.19.5).
- **V20:** câmera fixa em cada segmento; corte único em t=4,95 s (diff 51,61) liga dois momentos — montagem, não tomada única; animação a 12 fps; não é loop (§2.20.1, §2.20.5).

## Resumo por vídeo

- **V11:** 8 ações — desabotoar em dois tempos, retirar o sutiã, trazer/posicionar a peça, `titjob` sem mãos, `titjob` com mãos, fluido depositado com flashes, saída por corte + resíduo, mãos dela estáticas.
- **V12:** 4 ações — puxar o zíper, abertura com atraso + "pop"/"squash", snap do rosto, balanço suave final.
- **V13:** 5 ações — contato engajado em rampa, retirada, fluido em filetes na haste retirada, símbolo rosa que infla, parada pós-fluido.
- **V14:** 3 ações — balanço do peito com a roupa (~1,75 Hz), decote que estica, pingente pendular.
- **V15:** 5 ações — vaivém ~1,2 Hz, olhar para trás em 4 janelas, braço direito para trás no olhar final, fluido depositado com gotejamento, inclinar-se para a frente.
- **V16:** 4 ações — recline contínuo, janela raio-X presente desde t=0, mãos do parceiro segurando o quadril, rosto que acompanha a transição.
- **V17:** 4 ações — vaivém ~3,0 Hz, janela raio-X que surge, engajamento mantido na cauda, mãos do parceiro pulsando.
- **V18:** 4 ações — vaivém ~1,0 Hz feito pelo parceiro, janela raio-X oval em perfil, parceiro visível de corpo inteiro, rosto dela que intensifica.
- **V19:** 4 ações — contato oral mantido, mão do parceiro na cabeça, fluido em filetes, braços dela atrás da cabeça.
- **V20:** 3 ações — jeans puxado para baixo com as duas mãos, balanço das nádegas, jaqueta retirada com a própria mão.

**Total: 44 ações inventariadas.**

### 6.3 Faixa V21–V28 (42 ações)


Fonte: `VIDEO_REPRODUCTION_SPEC.md` §§2.21–2.28 (linhas 5679–7295). Medições citadas do spec, não re-medidas. Quadros de referência em `reference-frames/v21`–`v28` conferidos visualmente (1 quadro representativo por vídeo, no mínimo).
Convenção: termos técnicos/identificadores de pose em crases; "a peça", "a personagem", "o ponto de interação". "Não medido no spec" quando o dado não existe no spec.

## V21 — Oral de bruços, pernas levantadas (6,88 s, 413 quadros @ 60 fps; toon 3D, 12 fps)

Pose: **oral de bruços com pernas levantadas — pose fora da ROSE** (não é `low_front` nem `prone`; §2.21.6).

| Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|
| Mão direita dela segura a peça junto à boca, punho frouxo ao redor da haste, ponta nos lábios o clipe inteiro | Oral de bruços, pernas levantadas (fora da ROSE) | t=0–6 s (clipe inteiro) | Mantida, sem bombear; quadros de t=0 e t=3,0 s quase idênticos | Ela | A mão chega à peça e fica nela; não há deslizamento, troca de pegada nem vaivém da mão (§2.21.1, §2.21.3) |
| Pose mantida de bruços: pernas dobradas para cima atrás dela, tornozelos cruzados, solas para cima, seios pressionados contra a cama | Oral de bruços, pernas levantadas (fora da ROSE) | t=0–6 s | Energia de movimento ~0,2 por s (a menor de V19–V22); FFT sem pico dominante (pico 2,33 Hz, fatia 0,10) | Ela | Só respiração/micro-movimento; o clipe é um estado mantido legítimo, não uma falha de animação (§2.21.2, §2.21.6) |
| Virada de cabeça para a câmera e olhos fechados | Oral de bruços, pernas levantadas (fora da ROSE) | ~6,6 s (quadro 397, t=6,62 s; diff 40,72; depois 7,27 em 6,70 s e 10,85 em 6,78 s) | Evento único no fim do clipe (arquivo termina em t=6,88 s) | Ela | Único evento do clipe; antes só pequenos movimentos de cabeça em 6,03–6,53 s (diffs ~3–5) — a virada é um gesto discreto, não um corte (§2.21.2) |
| Olhos abertos olhando para a câmera, boca levemente aberta | Oral de bruços, pernas levantadas (fora da ROSE) | t=0–~6,5 s | Contínuo até a virada de ~6,6 s | Ela | O olhar é sustentado o clipe inteiro; a única mudança de expressão é o fechar dos olhos na virada (§2.21.4) |
| Mão esquerda dobrada, junto à cabeça/cabelo | Oral de bruços, pernas levantadas (fora da ROSE) | t=0–6 s | Contínuo, sem movimento medido | Ela | Postura de apoio estável; a mão não interfere na pegada da mão direita (§2.21.1) |

## V22 — Vaginal supina, pernas abertas (6,93 s, 416 quadros @ 60 fps; toon 3D, 12 fps)

Pose: **supina de pernas abertas — pose fora da ROSE** (as vaginais da ROSE são `prone`, `rear` e `chair`; nenhuma é supina; §2.22.5).

| Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|
| Avanço lento com inserção profunda mantida: a peça entra fundo e fica lá, com retirada parcial só no fim | Supina, pernas abertas (fora da ROSE) | Inserção profunda ~t=2,1 s (contagem de pixels da peça cai 178→53 em t=2,0–2,5 s; entrada da haste salta y ~23→41,1 em t=2,12 s); mantida profunda t=3–6 s (~53–143); retirada parcial ~6,0–6,3 s (contagem sobe para 207) e volta a entrar | Uma ida-e-volta lenta no clipe inteiro; FFT com pico em 0,29 Hz (fatia 0,25); ~3 cruzamentos de zero suavizados (~0,22 Hz) — não é ciclo, é regime | Parceiro (peça em POV) | O avanço lento **é** o regime, não um transitório; movimento lento e suave, energia média 0,28 por s, máximo 3,36, sem solavancos (§2.22.2, §2.22.5) |
| Peça engajada o clipe inteiro, sem retirada total nem re-entrada | Supina, pernas abertas (fora da ROSE) | t=0–6,93 s | Contínuo | Parceiro (peça em POV) | A haste é visível entrando o clipe inteiro; o engajamento não se interrompe (§2.22.1) |
| Braços atrás da cabeça, cotovelos abertos para os lados | Supina, pernas abertas (fora da ROSE) | t=0–6,93 s | Contínuo | Ela | Postura supina canônica desta personagem (igual ao V19); os braços ficam fora do caminho (§2.22.1, §2.22.5) |
| Pernas abertas e levantadas, joelhos dobrados, coxas afastadas, pés para cima | Supina, pernas abertas (fora da ROSE) | t=0–6,93 s | Contínuo | Ela | Pose estável o clipe inteiro; pose exata dos pés/pernas abaixo do joelho não observável (fora do quadro) (§2.22.1) |
| Expressão estável: olhos abertos, leve sorriso, sem intensificação visível | Supina, pernas abertas (fora da ROSE) | t=0–6,93 s | Contínuo, sem mudança | Ela | Sem mudança de expressão e sem evento de fluido — a estabilidade é o estado (§2.22.3) |

## V23 — Traseira inclinada, olhar para trás, loop 1,6 Hz (6,96 s, 167 quadros @ 24 fps; toon 3D, 24 fps cheios)

Pose: `rear` (inclinada para frente, apoiada à frente — não é `rear` em pé reta nem `prone`; §2.23.7, V23-C1). Mesma fonte que o V25 (§2.23, §2.25.7).

| Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|
| Vaivém traseiro em loop exato, com assimetria ida/volta | `rear` | Loop a partir do quadro 30 (t=1,25 s) até o fim; quadros 1–30 são introdução | Período 15 quadros (0,625 s → 1,6 Hz); amplitude da ponta/haste visível x ≈ 447–478 (~31 px, ~10% da largura das nádegas); dois pulsos por ciclo — moderado ~10,9 e forte ~14,5, separados por 3 quadros (FFT com pico em 3,18 Hz, 2º harmônico) | Parceiro (peça em POV) e ela (quadril) | Loop perfeito e contínuo (‖f_k − f_{k+15}‖ ≈ 1,6 a partir do quadro 30); a ida e a volta têm velocidades diferentes, sem corte (§2.23.2) |
| Olhar para trás com transição de expressão: olhos abertos → fechados + sorriso | `rear` | Olhos abertos em t=0, 0,33 s e 0,63 s (quadros 1, 8, 15); fechados + sorriso em t≈0,92 s (quadro 22); loop mantém olhos fechados a partir do quadro 30 | Transição única na introdução (~0,6–0,9 s), depois fixa | Ela | A expressão muda uma vez, acoplada ao início do loop, e depois não muda mais; o rosto fica virado para trás por cima do ombro o clipe inteiro (§2.23.3) |
| Peça engajada em vaivém contínuo, sem retirada | `rear` | Engajada do quadro ~8 ao fim (no quadro 1 ainda não está visível) | Contínuo; nunca retirada por completo | Parceiro (peça em POV) | O regime é vaivém contínuo com a peça engajada, sem retirada parcial nem total (§2.23.1, §2.23.6) |
| Mão dela no quadril/nádega; outra mão apoiada à frente | `rear` | t=0–6,96 s | Contínuo | Ela | Apoio estável durante o vaivém; as mãos não se movem ao longo do clipe (§2.23.1) |
| Nádegas movem-se juntas com o vaivém, sem alternância de altura esquerda/direita | `rear` | t=0–6,96 s | Acoplado ao ciclo de 1,6 Hz | Ela | O movimento é o vaivém do quadril inteiro com deformação das duas juntas; o brilho em cada nádega desloca-se com o vaivém; a peça entra entre as nádegas sem afastá-las (§2.23.4) |

## V24 — Oral em perfil, sucção com a bochecha (6,77 s, 203 quadros @ 30 fps; 2D anime, 30 fps cheios)

Pose: `oral` em perfil lateral (não é `low_front` frontal; §2.24.7, V24-C1).

| Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|
| Sucção: a bochecha afunda na posição recuada e fica cheia na posição funda | `oral` (perfil) | Recuada (lábios no meio da haste): quadros ~45, ~122 — concavidade clara ao redor da boca; funda (lábios na base): quadros ~15, ~30, ~184 — bochecha cheia/neutra | Alterna cheia/afundada a cada ciclo (~0,48 Hz) | Ela | Canal de expressão acoplado à **fase do ciclo oral**, não ao fluido (não há evento de fluido); a boca é puxada para dentro ao redor da haste no recuo (§2.24.2, §2.24.6) |
| Vaivém oral lento e assimétrico: recuo lento + empurrão rápido, com paradas nas duas fases | `oral` (perfil) | Paradas fundas nos quadros ~16, ~78, ~141; paradas recuadas nos quadros ~50, ~113, ~176 | Período ~62–63 quadros (2,07–2,1 s → ~0,48 Hz); recuo lento ~1 s (diff sobe gradual ~0,4→~8,9); empurrão rápido ~0,35 s (picos de diff ~10,7 nos quadros 60–62, 122–124, 184–188); paradas ~0,3–0,5 s | Ela | Sequência contínua por ciclo: parada funda → recuo lento → parada recuada → empurrão rápido → parada funda; ritmo oral próprio, diferente do vaivém vaginal rápido (§2.24.3, §2.24.6) |
| Boca aberta no tamanho da peça: lábios esticados ao redor da haste grossa | `oral` (perfil) | t=0–6,77 s | Contínuo; a boca desliza entre a base e o meio da haste; a peça nunca sai da boca | Ela | A abertura acompanha o diâmetro da haste (a peça mais grossa do conjunto) sem atravessar — referência direta da regra de não-clipping oral (§2.24.1, §2.24.6) |
| Saliva contínua: fio fino/gotas saindo do canto da boca | `oral` (perfil) | Visível na maioria dos quadros (ex.: quadros 15, 30, 45, 60) | Contínuo pré-clímax, sem evento | Ela | A saliva desce por gravidade e é contínua — distinta do fluido de clímax (§2.24.2, §2.24.6) |
| Olhos semicerrados/meio abertos olhando para cima/para a câmera, com rubor | `oral` (perfil) | t=0–6,77 s | Expressão estável, sem mudança em nenhum momento | Ela | Só a bochecha afunda/incha com o ciclo e a boca muda de posição ao longo da haste; a expressão em si não muda (§2.24.4) |
| Fala/legenda "Yeah yeah" (texto branco, centro inferior) | `oral` (perfil) | Surge no quadro 53 (t=1,77 s) e fica até o fim | Contínuo após o onset | Ela (fala legendada) | É uma fala/legenda, não um marcador de fluido (§2.24.4) |

## V25 — Inserção em close-up: a abertura segue o diâmetro local (6,83 s, 164 quadros @ 24 fps; toon 3D, 24 fps cheios)

Pose: `rear` (mesma pose do V23; plano aberto traseiro + close-up das nádegas). Mesma fonte que o V23 (§2.25.7). Três partes com dois cortes duros (quadro 94, t=3,92 s, diff 40,64; quadro 137, t=5,71 s, diff 50,90).

| Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|
| A abertura se abre antes do contato: fenda estreita → oval | `rear` (close-up) | Quadro 100 (t=4,17 s): fenda vertical estreita, ~30–35 px de largura, pregas internas visíveis, ponta ainda sem tocar o centro; quadro 110 (t=4,58 s): oval vertical, ~45–47 px (~1,5× a fenda), ponta mais perto mas ainda sem entrar | Abertura em ~0,4 s (q100→q110) | Ela (abertura) + parceiro (mãos espalham as nádegas, §2.25.3) | A abertura já se alargou **antes do contato**, em parte porque as mãos espalham as nádegas — é uma fenda que se deforma, não um buraco fixo (§2.25.2) |
| A abertura se estica na ponta e se conforma à haste: a largura acompanha o diâmetro local do objeto | `rear` (close-up) | Quadro 120 (t=5,0 s): ponta na abertura, esticada ao redor dela (~60+ px, ~2× a fenda); quadro 130 (t=5,42 s): ponta dentro, haste entrando, abertura ao redor da haste (~40 px — a haste é mais fina que a ponta) | Sequência de entrada ~1,25 s (q110→q130) | Ela (abertura) + parceiro (peça) | Os lábios se conformam ao formato do objeto; a abertura nunca é atravessada nem fica aberta num buraco fixo (§2.25.2, §2.25.6) |
| Mãos do parceiro pressionando e espalhando as nádegas, uma mão em cada nádega, dedos espalhados | `rear` (close-up) | Close-up inteiro, quadros 94–136 (t=3,92–5,67 s, ~1,75 s) | Paradas no close-up inteiro — não se movem ao longo dele | Parceiro (mãos flutuantes em POV, sem braços visíveis) | A função é segurar/espalhar, não bombear; o espalhamento ajuda a abrir a abertura antes do contato — mecanismo secundário de abertura (mãos → nádegas → abertura) (§2.25.3, §2.25.6) |
| Movimento de antecipação das nádegas sem a peça engajada | `rear` (plano aberto) | Parte 1, quadros 1–93 (t=0–3,88 s); a peça não está visível | Energia de movimento ~3,1–3,3 por s (mais lenta que o loop do V23) | Ela | As nádegas se movem em antecipação, sem a peça — o corpo se move antes da entrada (§2.25.1) |
| Olhar para trás com olhos abertos o clipe inteiro | `rear` (plano aberto) | Partes 1 e 3 (quadros 1, 48, 90, 140, 160); no close-up o rosto não aparece | Contínuo; olhos roxos olhando para a câmera, boca levemente aberta, sorrindo, rubor | Ela | Contrasta com o V23 (olhos fechados no loop) — o mesmo olhar para trás tem duas expressões possíveis (§2.25.4, §2.25.6) |
| Sequência de inserção em três partes com cortes para close-up | `rear` | Parte 1 (q1–93, sem peça) → corte q94 → parte 2 (q94–136, close-up da entrada) → corte q137 → parte 3 (q137–164, peça engajada) | Sem ciclo periódico (FFT sem pico dominante, maior fatia 0,021) | Encenação (câmera) | A inserção é mostrada como sequência (sem peça → close-up da entrada → com peça); o close-up é o momento de revelação da entrada, não um estado permanente (§2.25.1, §2.25.5, §2.25.6) |

## V26 — Oral, ciclo que desacelera + cabeça parada e fluido crescendo (6,92 s, 166 quadros @ 24 fps; toon 3D, 24 fps cheios; marca @Code_Arct)

Pose: `oral` (frontal em POV, plano médio).

| Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|
| Ciclo oral que desacelera: cabeça balança ao longo da haste, depois para | `oral` | Mínimos (cabeça em cima) em f1-3, f16-19, f33-36, f57-60, f81-84; máximos (cabeça embaixo) em f9-10, f26-27, f45-47, f69-71; **cabeça para em f96-97 (t≈4,0 s)** | Dois primeiros ciclos ~17 quadros (0,71 s → ~1,4 Hz); dois seguintes ~24 quadros (1,0 s → ~1,0 Hz); autocorrelação com pico no lag 21 quadros (~1,14 Hz, média); amplitude do balanço ~108 px pico a pico (~30% da altura do quadro) | Ela | O ritmo não é constante — desacelera antes da parada; a desaceleração precede a parada do clímax (§2.26.1, §2.26.5) |
| Cabeça parada com a boca na peça, precedendo o fluido | `oral` | f96-97 (t≈4,0 s) até o fim (f166) | Diffs colapsam de ~2–5 para ~0,06–0,09; cena praticamente estática de f96 ao fim (diffs 0,04–1,8) | Ela | A parada é o marcador do clímax, não o fluido — a cabeça para **antes** do fluido crescer (§2.26.1, §2.26.5) |
| Fluido cresce gradualmente durante a parada, sem jato aéreo | `oral` | Onset mensurável ~f100 (t≈4,2 s); primeiro filete fino visível ~f120–130 (t≈5,0–5,4 s); jorro grosso f160–166 (t≈6,7–6,9 s) | Fração de branco na caixa boca/peito: ~0,021 (f96-99) → 0,023 (f100) → 0,050 (f150) → 0,181 (f166), ~8,5×, crescimento monotônico | Parceiro (fluido) / ela (boca parada) | O fluido escorre/deposita a partir da boca, sem trajetória aérea, arco balístico nem gotas em voo; cresce durante a fase parada (§2.26.2) |
| Peça engajada no onset, sem retirada | `oral` | Onset ~f100; quadros 96–130 | Contínuo | Parceiro (peça) | A boca está na peça no onset; a cabeça parada com a boca na haste (§2.26.2) |
| Haste sem pulso visível durante o evento (ausência medida) | `oral` | f96–166 (fase parada) | Largura da haste constante 74–76 px em y=250; o único alargamento (f139–146, 106–139 px) é o filete de fluido cruzando a linha de medição, não a haste | — (ausência medida) | Corrige a expectativa de pulso visível da haste no clímax — em V26 não há (§2.26.3, §2.26.5) |
| Expressão estável, sem mudança no onset do fluido | `oral` | Antes, durante e depois do onset (~f100) | Contínuo; olhos abertos com leve sorriso | Ela | Não há "reação ao fluido": a expressão não muda no onset (§2.26.3) |

## V27 — Traseira, vaivém 0,6 Hz com as bolas balançando junto ao ciclo (6,75 s, 162 quadros @ 24 fps; toon 3D, 24 fps cheios; marca @Code_Arct)

Pose: `rear` (traseira em POV por trás, plano médio, inclinada para frente).

| Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|
| Vaivém traseiro lento, com retirada total e inserção total a cada ciclo | `rear` | Inserção total (extensão da haste na coluna x=430: 73–83 px) em f1, f41, f81, f121, f161; retirada total (extensão 0) em f10-11, f25-30, f50-51, f65-70, f90-91, f105-110, f130-131, f145-151 | Ciclo de 40 quadros (1,67 s → 0,6 Hz); repete quase perfeito (‖f1−f41‖ = 4,35; ‖f41−f81‖ = 5,88; ‖f81−f121‖ = 3,45; ‖f121−f161‖ = 3,61); dois picos de movimento por ciclo (diffs a cada ~20 quadros: 11, 29-30, 51, 70, 90-91, 110, 131, 151) — a retirada é mais lenta que a inserção | Parceiro (peça) e ela (quadril) | A retirada e a inserção são os dois tempos do ciclo, com velocidades diferentes; o ciclo repete quase perfeito sem corte (§2.27.1) |
| Bolas balançam travadas ao ciclo: descem na retirada, sobem na inserção | `rear` | Borda inferior das bolas: y≈328 (inserção total) → y≈359 (retirada, cortada pela borda do quadro), ~31 px ou mais; largura na linha y=300 oscila 34↔69 px com o mesmo período (69 px na inserção, 34–35 px na retirada) | Descida ~13 quadros (f1→f14, 0,54 s); subida ~10 quadros (f31→f41, 0,42 s); embaixo ~17 quadros por ciclo (f14–30, 0,71 s); período 40 quadros (0,6 Hz) | Parceiro (anatomia) | Balanço suave travado ao ciclo — as bolas têm movimento próprio acoplado ao vaivém, não ficam paradas; a largura aparente muda porque as bolas descem, não porque encolhem (§2.27.2, §2.27.6) |
| Sem contração própria das bolas, sem pulso da haste, sem fluido (ausência medida) | `rear` | Clipe inteiro (f1–162) | Nenhum evento distinto de subida/aperto fora do ritmo do vaivém; nenhum encolhimento mensurável; diâmetro da haste varia só com a fase do vaivém, sem espessamento rítmico independente; fração de branco na caixa de contato oscila 0,016–0,042 travada ao ciclo, sem pico nem onset | — (ausência medida) | O balanço é o regime estacionário do vaivém, não uma contração de clímax; o branco na haste é brilho especular desde o quadro 1, não fluido (§2.27.2, §2.27.3, §2.27.6) |
| Nádegas movem-se juntas com o vaivém, sem alternância | `rear` | t=0–6,75 s | Acoplado ao ciclo de 0,6 Hz | Ela | Mesmo resultado de V5/V15/V23 — sem alternância literal (§2.27.5) |

## V28 — Oral no carro, fluido em três ondas (6,83 s, 164 quadros @ 24 fps; toon 3D, 24 fps cheios)

Pose: `oral` (frontal em POV, plano médio, no banco do carro — primeiro cenário de carro do conjunto; §2.28.4). A peça **não é visível em nenhum quadro** — só os filetes saindo da boca (§2.28.2).

| Ação | Pose | Momento | Duração/Frequência | Quem | O que a torna natural |
|---|---|---|---|---|---|
| Assentamento inicial: cabeça/cabelo se acomoda, boca passa de fechada a levemente aberta | `oral` | Quadros 1–20 (0–0,83 s) | Diffs decaem de ~10,7 para ~1,5; sem ciclo estacionário no clipe | Ela | O clipe começa com a personagem se acomodando, não no meio de um ciclo — o assentamento é parte da ação (§2.28.1) |
| Fluido em três ondas, cada uma somando mais que a anterior | `oral` | Onset ~f57 (t≈2,4 s); **onda 1** f57–80 (pico ~0,0205, filetes até y≈220); **recesso parcial** f81–101 (~0,0136); **onda 2** f102–108 (pico 0,0323); platô ~0,028–0,033 (f109–139); **onda 3** f140–147 (pico 0,0389); platô ~0,036 até o fim (f164) | Três ondas com recessos parciais entre elas; picos crescentes 0,0205 → 0,0323 → 0,0389 | Parceiro (fluido) / ela (boca) | Não é um único crescimento monotônico (V26) nem um jato em pulsos (V3) — é um terceiro regime de entrega do fluido oral: ondas com recesso parcial (§2.28.1, §2.28.5) |
| Filetes engrossam em vez de alongar depois de chegarem ao peito | `oral` | Fundo dos filetes chega a y≈220 em f73 e fica por ali; depois disso os filetes engrossam | Contínuo após f73 | Parceiro (fluido) | O fluido depositado tem um alcance (até o peito) e depois acumula em espessura (§2.28.1, §2.28.5) |
| Fluido escorre/deposita da boca pelo peito, sem jato aéreo | `oral` | f57–164 | Contínuo após o onset | Parceiro (fluido) / ela (boca) | Sem jato, arco balístico ou gotas em voo — só filetes/correntes escorrendo (§2.28.1, §2.28.5) |
| Expressão estável, sem mudança no onset | `oral` | Antes, durante e depois do onset (~f57); em f140 os olhos estão mais fechados, como parte da progressão do clipe, não um salto no onset | Contínuo; olhos abertos/semicerrados, leve sorriso | Ela | Não há "reação ao fluido" (§2.28.3) |

---

## Resumo por vídeo

| Vídeo | Pose | Ações inventariadas | Regimes / achados principais |
|---|---|---|---|
| V21 | Oral de bruços, pernas levantadas (fora da ROSE) | 5 | Pegada oral mantida (punho frouxo, sem bombear); pose mantida como regime; virada de cabeça ~6,6 s |
| V22 | Supina, pernas abertas (fora da ROSE) | 5 | Avanço lento com inserção profunda mantida (não é ciclo); braços atrás da cabeça |
| V23 | `rear` | 5 | Loop traseiro exato 1,6 Hz com assimetria ida/volta; olhar para trás com transição de expressão |
| V24 | `oral` (perfil) | 6 | Sucção da bochecha acoplada à fase do ciclo; vaivém oral lento ~0,48 Hz assimétrico; boca no tamanho da peça; saliva contínua |
| V25 | `rear` | 6 | Abertura segue o diâmetro local (fenda → 1,5× → 2× na ponta → conforma à haste); mãos do parceiro espalham as nádegas |
| V26 | `oral` | 6 | Ciclo oral desacelera (~1,4 → ~1,0 Hz); cabeça para antes do fluido; fluido cresce gradual sem jato; haste sem pulso (ausência medida) |
| V27 | `rear` | 4 | Vaivém 0,6 Hz com retirada/inserção total; bolas balançam travadas ao ciclo (~31 px), sem contração própria; sem fluido |
| V28 | `oral` (carro) | 5 | Fluido em três ondas com recessos parciais; filetes engrossam em vez de alongar; cenário de carro |
| **Total** | | **42** | |

## Notas transversais da faixa

- **Poses fora da ROSE:** V21 (oral de bruços, pernas levantadas) e V22 (vaginal supina, pernas abertas) — referências de pose para futuras poses (§2.21.6, §2.22.5).
- **V23 e V25 são dois recortes da mesma fonte** — contam como uma fonte para confirmação independente (§2.23, §2.25.7).
- **Ausências medidas (não preencher a lacuna):** nenhum dos três vídeos V26–V28 mostra pulso visível da haste nem contração distinta das bolas no clímax (V26: haste 74–76 px constante; V27: balanço travado ao ciclo, sem contração própria; V28: peça não visível, pulso/contração não observáveis) — §1.4.1 e §§2.26–2.28.
- **Sem "reação ao fluido" em nenhum vídeo da faixa:** a expressão não muda no onset do fluido em V26 (§2.26.3) nem em V28 (§2.28.3); V21–V25 não têm evento de fluido.
- **Fluido depositado, nunca aéreo, em V26 e V28:** escorre/deposita a partir da boca, sem jato, arco ou gotas em voo (§2.26.2, §2.28.1).
