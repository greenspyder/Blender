# Julgamento v27 — offline, sem render novo (0 folhas)

Conferidos `out/preflight.json`
(`f302261da875478491c286d4c685153d54d136b1825ad15001c1411c0096c144`),
`out/metricas.json`
(`9ef52fa84d473df25fc516884b9f9dc9d834e096c2d75ce857643f4e6b6a0b81`) e
`MANIFESTO.json`
(`7974b02197bd27c82d4e97873329ea80d27fb8aba8fbb24f7c78c913d9dd1b5c`,
9 arquivos, hashes reconferidos ok, `folhas_sha256: {}`).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Snapshot único — condições de re-render NÃO fechadas

Snapshot em `out/fontes.json`
(`a09cce8c9e0ec066391e3d2d97e9087e2b2d826d61f7d1df8a5361df0d2993b4`):
cabelo-depois17 running/`04_render` e corpo-unificado-v11
running/`03_render`, **ambos sem DONE, sem MANIFESTO, sem folha própria,
sem GLB único de origem declarada**; fila Godot ocupada no snapshot
(1 processo). Conferência pontual na retomada (2026-12-15): os dois
checkpoints seguem com os mesmos hashes do snapshot
(`8f6c46ccd6d2ae72c3fcc7b39b67c3882bf9522a125b911791800265420452b0` e
`7ea82e55c806455c913cc383762e4813d39c8ea95904ab07060064f24e564bc6`),
ainda sem DONE/MANIFESTO, e a fila Godot segue ocupada pelas
prioridades (nádegas/braços/perna). Logo: **nenhum Godot rodado por
esta frente, sem avanço visual, nenhuma folha antiga reutilizada como
entrega nova, 0 folhas**, nenhum GLB vivo empilhado/lido como
geometria. Baixa prioridade não disputou render.

## Guarda v27 (offline)

Resumo do preflight: **32 furos v26 provados e fechados** (v26
`APLICADO_SIMULADO` na mesma mutação; v27 aborta
`DECLARACAO_INVALIDA_V27` ×30, `DIVERGENCIA_SEM_PRESERVAR_FOLHA_V27` ×1,
`DECLARACAO_AUSENTE_V27` ×1, alvo intocado em todos), **13 positivos
v27** aplicados simulados, **4 abortos de regressão herdados**.
Apertos declarados com positivo legítimo atualizado: perfil ICC
legítimo virou mntr completo e JPEG legítimo ganhou extensão XMP
coerente (GUID/total/offset).

`max_local` w100 herdado sem mudança: lábios **5,73 mm**, perfil
**9,145 mm**; combos L75/L100×P25/50/75 = 4,724–8,257 mm; H16 disp0,
olhos/cabelo delta0. Dose não presumida (0/0); A/B/C/D/E e pesos L/P
Q13–Q15 seguem decisão de Lucas, abertos.

## Re-render futuro (quando cabelo+unificado fecharem e a fila liberar)

Rosto inteiro afastado legível frontal/perfil/3-4 com contexto do
tronco, sem roupa de verdade para julgamento (`body_010` oculto
somente como exceção declarada/rotulada; hide normativo só
`dress_001*`+`panties_001*`, `body_010*` nunca normativo), close
apenas complemento, V30 mesma pose/enquadramento ou declarar sem
equivalente direto; render que não mostra o rosto inteiro em ângulo
legível não conta. Sem integração/commit/push, sem anunciar 0.1 nem
passar ao 0.2.
