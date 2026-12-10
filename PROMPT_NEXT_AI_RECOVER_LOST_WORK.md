# Prompt — recuperar o trabalho perdido e commitar imediatamente

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch
`rose/buburosto-phase-2-2-refinement`. Envie para o mesmo chat que está fazendo o trabalho atual —
um chat novo não tem os commits e as edições locais.)

Você é um desenvolvedor Godot / artista técnico 3D. A sua árvore local foi limpa e os commits não
empurrados de duas entregas anteriores sumiram do repo. A sua tarefa é **recuperar esse trabalho
a partir dos ZIPs empacotados e commitá-lo imediatamente** sobre o trabalho atual de poses.
Não refaça o trabalho do zero — recupere-o dos ZIPs.

## O que foi perdido

Duas entregas, ambas locais e não empurradas, sumiram quando a árvore foi limpa:

1. **Contato/abertura** — commits `461d6c4`, `7376bd8`, `66dd2e6`, `4194793`.
   ZIP `ROSE_1_4_10_Phase_2_2_Candidate_66dd2e6.zip`
   (94.986.222 bytes, SHA-256 `9288e7f1c722e6fb5bda68a99b1c2c32b0ad84b6029c69ff48793b5cb650ef6e`).
   O trabalho: as aberturas passam a abrir no tamanho do ponto de interação, o tubo no canal,
   o atrito no arraste — só para a Burnice (a outra personagem fica no caminho anterior).
   O arquivo `.blend` não foi alterado.
2. **Detalhes da malha + movimento secundário do tecido** — commits `3ff845e`, `edd9464`, `df96c07`.
   ZIP `ROSE_1_4_10_Phase_2_2_Candidate_edd9464.zip`
   (94.899.196 bytes, SHA-256 `73df44bc0c77ea329cb395b5fc4131aa63c994e20c8a05d90e34affacc3d97b9`).
   O trabalho: as UVs pintadas e as cores da fonte na exportação da Burnice (a textura pintada
   estava no TEXCOORD_2 e foi para o TEXCOORD_0; boca e `clothes.008` voltaram à cor da fonte)
   e o seguidor de segunda ordem que escreve só os morphs de tecido (88/88/190 vértices,
   picos ~6,1–6,3 mm), a 1,75 Hz. O arquivo `.blend` não foi editado.

## Ponto de partida

- **Parta do HEAD `4889f93`** (o trabalho atual de poses: commits `c3b5a8b`, `77e9a4f`,
  `4889f93`, handoff `0edea2e`). **Não desfaça o trabalho de poses** — ele fica.
  O trabalho recuperado vai por cima dele.
- **Foque só na Burnice** — não ajuste a outra personagem (BUBUROSTO); ela fica intacta como
  referência e fallback, nada dela é apagado, renomeado ou alterado.
- O push continua bloqueado (o push anterior falhou com erro de credencial). **Não trave nisso**:
  commite localmente, empacote o ZIP no fim e reporte o bloqueio no relatório final — o dono
  resolve o acesso depois.

## Como recuperar

1. **Confira se os dois ZIPs ainda existem no seu ambiente** (caminhos onde foram empacotados:
   `ROSE_1_4_10_Phase_2_2_Candidate_66dd2e6.zip` e
   `ROSE_1_4_10_Phase_2_2_Candidate_edd9464.zip`). Verifique o SHA-256 de cada um contra os
   hashes acima antes de usar — se o hash não bater, não use o arquivo e reporte.
2. **Se os ZIPs existirem:** extraia cada um para um diretório temporário fora do repo. Compare
   os arquivos do jogo extraídos com o checkout atual (`4889f93`) e com a base (`8a4f948`)
   para identificar exatamente o que cada entrega mudou — o diff do ZIP é a especificação,
   não invente nada. Aplique as mudanças do contato/abertura e depois as dos
   detalhes/movimento secundário sobre o `4889f93`, resolvendo conflitos a favor do trabalho
   recuperado. As poses não tocam os mesmos trechos que o contato/abertura e os detalhes —
   se houver sobreposição, preserve os dois: o comportamento de contato/abertura e o de
   detalhes, sem desfazer o ajuste de poses.
3. **Se um ZIP não existir mais:** reporte imediatamente qual falta e o que ainda existe —
   não invente o trabalho de volta. O dono decide como refazer.
4. **Commite imediatamente, em commits separados e pequenos**, mensagem em inglês no imperativo,
   autor `ROSE <dev@local>` via variáveis de ambiente, sem `git config`:
   - um commit para o trabalho de contato/abertura recuperado;
   - um commit para o trabalho de detalhes/movimento secundário recuperado;
   - um commit só com o registro do hash do ZIP (não muda o jogo).
   Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas temporárias.
5. **Verificação básica:** o modelo importa e a cena principal abre com 0 `SCRIPT ERROR`.
   **Não rode as suítes de testes; elas são rodadas por aqui.**
6. **Empacote o ZIP** a partir do commit limpo com `DynamicInteraction/package_integration.py` —
   **nome, tamanho e SHA-256** no relatório final.

## Regras inegociáveis

- **Active Body é a única autoridade motora do corpo.** Não passar esse papel ao tecido, a um
  soft-body novo ou a um grip de apresentação. Não alterar `cloth/xpbd.gd`, os colisores de
  `active_body.make_segment`, nem a estrutura de corpos e juntas.
- **Não remodelar proporções.** Nenhuma mudança de geometria da malha, de rig, de esqueleto ou
  de nomes de ossos. Não mudar a pose de repouso. Não editar o arquivo `.blend`.
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê
  porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.**
- **Sem push sem decisão explícita do dono** — exceto tentar o push dos commits recuperados;
  se falhar, reporte o bloqueio e entregue o ZIP local.
- **Performance é inegociável.** Nada que trave ou deixe lento o aplicativo.

## Entrega esperada

Relatório final com: se os dois ZIPs existiam (com os SHA-256 conferidos), o que foi recuperado
em cada commit (hashes), a verificação básica (importação + cena principal com 0 `SCRIPT ERROR`),
e o ZIP empacotado a partir do commit limpo — **nome, tamanho e SHA-256**. Se algum ZIP faltar,
reporte qual e o que ainda existe.
