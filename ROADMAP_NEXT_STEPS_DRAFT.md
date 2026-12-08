# Rascunho — roteiro priorizado passo a passo (para o `docs/SIMILARITY.md` §9)

Preparado em 2026-12-08 para aprovação do dono. Texto proposto para substituir/acrescentar
ao §9 ("Sequenciamento") do `SIMILARITY.md`. O `SIMILARITY.md` não está neste checkout
(só no remoto, `d39d7e2`), por isso o roteiro está aqui como rascunho, não como edição do doc.
Linguagem técnica neutra, como o resto do doc. Nada aqui muda decisão já tomada — só ordena
o que já foi acordado, com a dependência e o critério de saída de cada passo.

---

## §9 — Roteiro priorizado (ordem de execução)

### O foco deste roteiro: de 15% a ~70% de semelhança

O objetivo é semelhança máxima com os vídeos de referência. Julgamento do dono no aparelho
(Galaxy S25): estamos em ~15%. Fazer bem os pontos abaixo — e só eles — é o caminho para
~70%. Por isso este roteiro foca neles, e deixa o resto para o backlog:

1. **Poses e ações naturais, não "travadas".** A personagem ainda nem está ficando nas poses
   certas. As poses precisam dar sensação de naturais — o corpo tem peso, equilíbrio,
   respiração e micro-movimento — e não de "travadas" (seguradas por força, congeladas).
   E as ações da personagem DENTRO das poses também precisam ser naturais (ela se move,
   reage, respira — está viva, não é um manequim). Este é o princípio que atravessa todos
   os passos: nenhuma pose, nenhum movimento e nenhuma reação conta como pronta se parecer
   travada no aparelho.
2. **O personagem masculino somos nós.** Nos vídeos, o parceiro é POV — só as mãos, sem
   corpo. O produto trata o personagem masculino como o jogador: o ponto de vista, as mãos
   do parceiro e a peça são "nossos". A presença masculina como jogador é central para a
   experiência, não um detalhe. O parceiro visível de corpo inteiro (primeira referência:
   V18) é trabalho futuro — mas o masculino como "nós" já é o centro agora.
3. **Toque físico, reação à gravidade, jiggle.** Extremamente crucial e ainda precisa de
   muita evolução. O toque tem de ser físico e visível: quando uma mão toca ou pressiona o
   corpo, o tecido se move/deforma sob ela — não atravessa sem mudar nada. O tecido reage
   à gravidade (pende, balança, escorre). O jiggle (movimento secundário do tecido) segue
   as frequências e os atrasos medidos nas referências. Sem isso, nada parece real.

**Como se mede a porcentagem: comparando sempre com as referências.** A porcentagem não é
um número headless nem uma estimativa — é o julgamento do dono no aparelho, comparando o
que ele vê com o vídeo de referência em que cada ponto aparece. Cada ação é especificada
pela pose em que aparece no vídeo: a ação tem de funcionar bem naquela pose específica
(ex.: a mão na cabeça na oral supina, o olhar para trás na traseira, o despir-se sozinha
na pose em que aparece) — não basta existir em geral. Este detalhe tem atenção em todos
os passos: o critério de saída de cada passo é medido contra a referência, na pose da
referência.

Regra geral: um passo só começa quando o anterior atingiu seu critério de saída **e** o
aparelho (Galaxy S25) julgou o resultado. Número headless nunca é aprovação. Cada passo é
uma tarefa só, com um prompt só. "Prossiga nas alterações" sem prompt específico não é uma
ordem válida — a ordem abaixo é o caminho; o prompt de cada passo diz o que fazer.

### Passo 1 — Aberturas (em andamento)
**O quê:** a boca abre guiada pelo tamanho da peça; as aberturas da região inferior são
autoradas no Godot como morphs (precedente: `VaginaOpen`, 24,4 mm, da outra personagem —
aberturas nunca foram modeladas no Blender, e a fonte também não tem abertura modelada).
**Depende de:** modelo corrigido + eixo da peça certo (rodada das affordances, `8a4f948`).
**Critério de saída:** boca abre exatamente ao tamanho da peça, até o limite de capacidade;
abertura inferior deforma-se seguindo o diâmetro local da peça (fenda → oval → conformada),
medido por sonda malha-vs-malha nas poses; clipping de 26–36 mm zerado nas poses medidas.
**Docs/prompts:** auditoria do clipping (`phase-2-2/CLIPPING_AUDIT.md`); prompt do clipping
(já enviado); prompt combinado de commitar as edições de contato/abertura + trazer o modelo
para o Godot como está + ZIP.
**Não fazer aqui:** modelar nada novo no Blender; tocar na BUBUROSTO.

### Passo 2 — Atrito
**O quê:** o modelo de atrito do §8 — `F = μ(local, estado) · N · (−v̂)`, N = pressão do dent,
v = velocidade da ponta — aplicado por local e por estado, sem travar nem deixar lento o
aplicativo (nada de colisão da peça contra o corpo inteiro; só os pontos de contato reais
respondem).
**Depende de:** Passo 1 (as aberturas existem; sem elas não há contato real para medir atrito).
**Critério de saída:** resistência ao movimento varia por local/estado como no §8, medida nas
poses; sem queda de desempenho (o portão de performance continua valendo).
**Docs/prompts:** §8 deste doc; já incluído no prompt do clipping (rodada do clipping, depois
das aberturas). Se a rodada do clipping não cobrir, manda-se um prompt dedicado de atrito.
**Não fazer aqui:** coeficientes apresentados como medidos — todos seguem [A VERIFICAR].

### Passo 3 — Toque físico, reação à gravidade, jiggle (extremamente crucial)
**O quê:** o toque é físico e visível (§6 deste doc): quando uma mão (dela ou do parceiro)
toca ou pressiona o corpo, o tecido se desloca/deforma sob a mão — afunda, move-se com ela
e volta — nunca atravessa sem mudar nada. O tecido reage à gravidade (pende e balança com o
movimento do corpo; o fluido escorre por gravidade). O jiggle é o movimento secundário do
tecido (seios/quadril) com as frequências e os atrasos medidos nas referências (ex.: 1,75 Hz,
atraso ~0,10 s, assentamento sem tremor).
**Depende de:** Passos 1–2 (o contato real e o atrito existem; sem eles o toque não tem o
que medir) e das poses naturais (o corpo precisa estar numa pose natural para o toque
fazer sentido).
**Critério de saída:** com a mão sobre o tecido, o tecido se desloca/deforma visivelmente
sob ela (mm medidos por sonda) e volta ao assentar; o tecido pende/balança com a gravidade;
o jiggle segue frequência, atraso e assentamento medidos — tudo julgado no S25.
**Docs/prompts:** §6 deste doc; auditoria do S25 (`phase-2-2/AUDIT_S25_A3C6F69.md`, em
andamento — mãos atravessando os seios sem mover nada; F2 e F5 sem resposta visível).
**Não fazer aqui:** mão atravessando a malha sem resposta; tecido rígido; jiggle inventado
sem medição.

### Passo 4 — Escada de reação
**O quê:** o rosto responde à magnitude do estímulo (comprimento + grossura, dois eixos) —
§2 deste doc. O canal de expressão é chaveado pela intensidade acumulada, fase do ciclo e
regime, nunca pelo evento de fluido. Não existe "reação ao fluido" em nenhum vídeo.
**Depende de:** Passos 1–3 (o estímulo precisa existir como contato real com atrito e toque
físico para a magnitude ser medida).
**Critério de saída:** variável de magnitude do estímulo existe no produto e move a escada;
rosto segue a intensidade; marcadores P-5 presentes.
**Docs/prompts:** §2 deste doc. É a próxima tarefa nova depois do toque.
**Não fazer aqui:** reação ao fluido; copiar parâmetros de uma personagem para outra.

### Passo 5 — Fluido como estado do loop
**O quê:** o fluido é um canal separado (§3): gramática por zona de contato (oral: aéreo em
3 de 8; traseira: nunca jato aéreo, sempre depositado); depois de gozar dentro, o fluido
vaza/escorre para fora por gravidade. O mecanismo de jato líquido existe no sandbox genérico
e é portado manualmente para cá, como mecanismo — a gramática por zona fica aqui.
**Depende de:** Passo 4 (o fluido é canal separado da reação; a ordem importa para não
misturar os dois).
**Critério de saída:** fluido aparece como estado do loop, com a gramática certa por zona e
o escorrimento por gravidade depois de dentro.
**Docs/prompts:** §3 deste doc.
**Não fazer aqui:** simulação de fluido pesada; nada que trave o aplicativo.

### Passo 6 — Roupa
**O quê:** §4 deste doc — removida totalmente, a roupa some (~0,2 s); removida parcialmente,
permanece vestida. O mecanismo genérico de roupa vem do sandbox; a integração é aqui.
**Depende de:** Passos 1–5 (a roupa interage com o corpo já corrigido).
**Critério de saída:** comportamento da roupa igual à regra por caso (some vs. permanece).
**Docs/prompts:** §4 deste doc.
**Não fazer aqui:** redesenhar o mecanismo de roupa do zero aqui — ele vem do sandbox.

### Passo 7 — Transições simples
**O quê:** §5 deste doc — transições simples de posição com a qualidade medida da referência
(sem corte nem fade, corpo em movimento contínuo ~0,75 s, câmera fixa, recline parcial e
modesto, ação não pausa). Só para transições simples dentro da mesma cena; troca de pose
continua sendo fade + recarregar.
**Depende de:** Passos 1–6 (o corpo e a interação precisam estar certos antes de suavizar a
troca entre eles).
**Critério de saída:** transição simples medida com os mesmos critérios da referência.
**Docs/prompts:** §5 deste doc.
**Não fazer aqui:** transição contínua para troca de pose.

### Passo 8 — Ações por pose (o prompt das ações — depois do prompt de correções do S25)
**O quê:** implementar as ações do §10 do `SIMILARITY.md`, **na pose em que
cada uma aparece no vídeo**: olhar para trás em `rear`; pegada oral da mão dela
em `low_front`; mão do parceiro na cabeça em `low_front`; `titjob` com mãos
flutuantes por lado em `chest_close`; auto-despir por ela; pausa pré-clímax /
cabeça parada. Cada ação é um item com os parâmetros medidos (§10) e o critério
de naturalidade (movimento contínuo, sem corte; a mão chega e fica; o olhar dura
o tempo medido; a ação não pausa o resto).
**Destaque — ela tem de conseguir segurar a peça naturalmente, sem bug.** Hoje isso
não ocorre nem de perto: a mão dela para na bochecha/cabelo, não alcança a peça,
ou atravessa sem segurar. A pegada oral (§10.2) é o caso central — a mão dela
segura a peça com power frouxo, desliza em ciclos próprios de ~1,5–1,8 s e não
solta mais — mas o requisito vale em geral: quando a mão dela vai para a peça,
ela tem de chegar, fechar ao redor dela e segurar de forma natural, sem bug.
Sem isso, nenhuma ação com a mão dela funciona.
**Depende de:** prompt de correções do S25 concluído e julgado no aparelho
(mira certa, F2/F5 funcionando, toque físico e visível, poses certas) — as ações
só fazem sentido sobre poses e toques que funcionam.
**Critério de saída:** cada ação, na sua pose, medida contra o vídeo de
referência (ver o método abaixo): acontece? no momento certo? com a duração/frequência
medida? parece natural (não travada) no S25?
**Docs/prompts:** `SIMILARITY.md` §10 (novo); auditoria de ações
(`phase-2-2/AUDIT_VIDEO_ACTIONS.md`); prompt de ações (a escrever após o prompt
de correções do S25).
**Não fazer aqui:** ações em poses que não existem (supina, de quatro, oral de
bruços, sentada ereta) — essas vão para o passo das poses novas, depois deste.
Não inventar ação sem referência (sem pulso da peça, sem contração das bolas,
sem reação ao fluido — §7).

### Como se mede a porcentagem (método — por pose, contra a referência)
Para cada ação, na sua pose: (1) a referência é o vídeo + o momento medido
(§10); (2) o produto é colocado na mesma pose, no aparelho (Galaxy S25);
(3) checklist: a ação acontece? no momento certo? com a duração/frequência
medida? parece natural (não travada)? (4) a porcentagem é a fração das ações
de referência — ponderada pela recorrência (quantos vídeos, quanto tempo) —
reproduzidas nas suas poses. Número headless nunca aprova; a porcentagem só
existe depois do julgamento no S25, por pose.

### Depois — visão raio-X e toon (futuro, não deste roteiro)
- **Raio-X:** o canal como volume real, peça dentro dele. Pré-requisitos: abertura modelada
  (Passo 1) + não-clipping (Passo 1). Só depois dos Passos 1–2.
- **Toon shading:** cel-shading no estilo da referência principal, aplicado sobre o corpo já
  corrigido, quando a anatomia estiver certa. Secundário e complicado; fica para depois da
  anatomia/clipping/raio-X.
- **Diálogo — ela decide espontaneamente quais ações fazer (depois dos 70%).** O diálogo
  (`CONTROL_INTERFACE_DESIGN.md` §4–§5) é o mecanismo pelo qual ela anuncia e escolhe —
  mas a escolha espontânea de quais ações executar, por ela mesma, é trabalho para depois
  de passarmos dos 70% de semelhança. Antes disso, as ações são implementadas por pose
  (Passo 8) e dirigidas pela intensidade/magnitude; a decisão espontânea dela sobre o que
  fazer vem depois, quando o corpo, as poses e o toque já estiverem certos.

### Backlog (fora deste roteiro — não é prioridade agora)
- **Quarto/mobília (cama, etc.):** a construção do quarto — camas, sofá, TV, mesas
  (TinyLivingPack) — fica no backlog. Não é o foco agora; a prioridade é a personagem, as
  poses e o toque.
- **Parceiro visível de corpo inteiro:** trabalho futuro (primeira referência: V18). O
  masculino como "nós" (POV, mãos, peça) já é o centro agora; o corpo visível vem depois.
- **Poses novas:** quatro (mãos e joelhos), vaginal supina, oral de bruços com pernas
  levantadas — referências já documentadas, implementação futura.
- Affordances e câmera por joystick: já documentados (`docs/AFFORDANCES.md`) e em
  implementação; não são passos deste roteiro.
- Qualquer coisa fora da Burnice: **foque só na Burnice** — a BUBUROSTO fica intacta como
  referência e fallback.
