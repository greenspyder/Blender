# Adendo da manhã — 2026-12-15 (vale junto com PASSAGEM_GROK_0.1.md + PROMPT_GROK_0.1.md)

Se houver conflito com a PASSAGEM no estado das nádegas, este adendo vence: ele registra o julgamento do Lucas desta manhã (2026-12-15, ~05:54–06:05 BRT) sobre a folha `folha_manha_v21_v22.png`. O resto dos dois documentos segue valendo integralmente.

## O que o Lucas julgou esta manhã

- **Vista de trás falha em todas as poses**: sem divisão de um lado para o outro, reto, uma superfície só. Nas palavras dele: "parece a mesma folha que voce tinha me mandado antes" — apesar de o loop ter ido de v9 a v22 durante a noite.
- **Perfil funciona em três linhas**: 2ª linha (base), 4ª linha (`ass`) e última linha (`amazon`).
- **Perfil do `ride` (6ª linha) não lê redondo** — única exceção entre os perfis.
- A folha anotada por ele está em `~/workspace/user/files/1797325264801_28_9gxd.png`; as folhas v22 em `~/workspace/scratch/nadegas-pose-deformacao-v22-2026-12-14/sheets/` (`folha_manha_v21_v22.png`, `folha_principal_v22_bandas.png`, `folha_v30_aprox_v22.png`, `zoom_v22_perfil_tras.png`).

## Alvos estreitados, nesta ordem

1. **Vista de trás com as duas bandas separadas pelo sulco**, lendo como duas massas redondas igual ao V30, em todas as poses — sem regredir os perfis aprovados (base/`ass`/`amazon`) nem a base. Esta vista é o portão.
2. **Perfil do `ride` redondo**, sem regredir o resto.

Regra nova explícita a partir deste julgamento: **melhora só de métrica, sem mudança visual na vista de trás, não conta como avanço.** Não entregar versão nova só com número melhor (esticamento/flare/rugosidade caindo) se de trás continuar reto e sem divisão. Se a rota atual de ajuste fino não mudar a vista de trás, pivotar de eixo cedo e avisar problema de fundação na hora — foi exatamente o erro reconhecido nesta manhã.

## Estado honesto da noite (contexto, sem inflar)

- O loop de adequação das nádegas às poses foi de v9 a v22 em scratch (não integrado): ganhos medidos sucessivos (esticamento máximo e flare radial caindo sobre a versão anterior, rugosidade da máscara −60% na v10, corretivo intermediário pose-space, forma dirigida recolhendo a folha lateral), base preservada idêntica à aprovada — mas, pelo julgamento desta manhã, **o ganho visual de trás foi pequeno/nulo**. A forma em repouso/base e os perfis acima estão certos; o defeito restante é a leitura de trás nas poses extremas.
- Arquivo profundo da noite (snapshot da madrugada, referência — não é a entrada principal): `~/workspace/scratch/documentacao-passagem-grok-01-v63-2026-12-14/PASSAGEM_GROK_01.md`.

## O que não muda

- **Peito H16: perfeito, estacionado. Não iterar.**
- **Bico:** variante nova rejeitada — vale o desenho anterior. Vestido como está.
- **Perna da titjob v6:** julgada "Bem melhor" — continuar daí.
- **Ordem do Lucas:** nádegas primeiro (prioridade absoluta), depois braços/mãos, só então reaplicar o desenho do peito removido (sem repetir a variante rejeitada) e a naturalidade das dobras de pernas/braços.
- **Critério do 0.1 inalterado:** prints sem roupa de verdade (casaco `body_010` oculto também), afastados, parte para a câmera, V30 lado a lado na mesma pose ou "sem equivalente direto" declarado — julgamento do Lucas, S25 como portão final. Não passar ao 0.2 antes dele fechar o 0.1.
- **Divisão de trabalho:** Grok dono do corpo/0.1 a partir desta passagem; Lucas julga os prints; Muse documenta métodos e aprende em paralelo. Peça/mãos do parceiro bugados na titjob são 0.2 — não contaminam o julgamento do 0.1.
- Método verificado segue o do prompt (helper/twist primeiro, corretivos com máscara por direção com intermediário onde o colapso é não linear, normal por região só medindo, base intacta como critério duro, renderizar e olhar antes de commitar/anunciar, commits pequenos e frequentes do estado verificado).
