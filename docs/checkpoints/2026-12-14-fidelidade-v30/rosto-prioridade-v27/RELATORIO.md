# Rosto prioridade v27 — resíduos reais da guarda v26 provados e fechados (recuperação 2026-12-15)

ROSE/Hibana 0.0.10 (não anunciar 0.1, não passar ao 0.2). Scratch
`rosto-prioridade-v27-2026-12-14/`, **sem integração/commit/push, sem
dose presumida**, baixa prioridade sem disputar render das prioridades
nádegas/braços/mãos, H16 perfeito disp0 estacionado/não iterado nem
regredido, cap/bico tL rejeitado (voltar ao anterior), vestido ok,
olhos/cabelo delta0 salvo frente própria. Biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`
(sem fork/cópia de `checkpoint_frentes/`; biblioteca **não** bloqueada
pelo runtime nesta retomada), checkpoint/DONE nunca editados à mão,
manual só após conferir preflight/métricas/manifesto. A/B/C/D/E e
pesos L/P Q13–Q15 são decisão de Lucas — não decididos aqui, abertos.
Cum sem regressão; defeito de folha não generalizado para a pose.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Recuperação (errored sem DONE)

Checkpoint de entrada conferido:
`fec7179bde75bc022b9164227ce7ed80ef10b92526e2b926e9adb0f115a9309b`
(01_fontes registrada, 02_guarda aberta sem registro, sem DONE/
RELATORIO/MANIFESTO). `plan .` (só leitura): skip 01, run 02/03,
manual 04/05 — nada duplicado. Primeira retomada foi morta por um
`timeout 1200` do próprio agente (exit 124, ~20 min, sem registro da
02; checkpoint intermediário
`3a6c9aa17ee20a57144d4d9d2283bf4a26abbf88b7df5288f3687067ff73b11f`);
segunda retomada sem timeout externo executou 02+03 (~59 min) e parou
em `aguardando_manual 04_julgamento` (exit 4, esperado). Julgamento
escrito e marcado, depois este relatório (05) e `run` final até DONE.
Escrita deste arquivo falhou uma vez por `Disk quota exceeded`
transiente (quota cheia pelas frentes paralelas, df com 46G livres);
retentada após liberar, sem apagar nada de outra frente.

## Por que offline (sem re-renderizar, sem folha nova, 0 folhas)

Snapshot único, sem polling (`out/fontes.json`
`a09cce8c9e0ec066391e3d2d97e9087e2b2d826d61f7d1df8a5361df0d2993b4`):
cabelo-depois17 running/`04_render`, **sem DONE, sem MANIFESTO, sem
folha própria, sem GLB único de origem declarada** (checkpoint
`8f6c46ccd6d2ae72c3fcc7b39b67c3882bf9522a125b911791800265420452b0`,
registro `out/fontes.json`
`bb2979af8d075a73f2c0eb551edd1284ed36dc356b6adbc54259424b535a721e`) e
corpo-unificado-v11 running/`03_render`, **sem DONE, sem MANIFESTO,
sem folha própria, sem GLB único de origem declarada** (checkpoint
`7ea82e55c806455c913cc383762e4813d39c8ea95904ab07060064f24e564bc6`,
registro `receita.json`
`5f18e83c06c7ed65ffb1ff3d78b8f03a9d292b3ccd7addf8d4e359079151c1a6`);
fila Godot **ocupada** no snapshot (1 processo via `/proc/*/exe`) e
seguia ocupada nas conferências da retomada (renders de
nádegas/braços/perna das prioridades; um Godot por vez respeitado —
esta frente não rodou Godot nenhum). Faltando qualquer condição (DONE
contendo hash do checkpoint + manifesto conferível + GLB único de
origem declarada + folha própria das duas frentes e fila livre após as
prioridades): offline, **sem avanço visual**, nenhuma folha antiga
reutilizada como entrega nova (**0 folhas**), nenhum GLB vivo
empilhado/lido como geometria. Re-render futuro: rosto inteiro
afastado legível frontal/perfil/3-4 com contexto do tronco, sem roupa
de verdade para julgamento (`body_010` oculto somente como exceção
declarada/rotulada; hide normativo só `dress_001*`+`panties_001*`,
`body_010*` nunca normativo), close apenas complemento, V30 mesma
pose/enquadramento ou declarar sem equivalente direto, render que não
mostra o rosto inteiro em ângulo legível não conta.

## Base v26 herdada (hashes em `out/fontes.json`, antes=depois)

RELATORIO `e9f2d62d56540d99006a6dda7a38d6c019c0a8ef53b364f6a6695484ae6b8242`;
MANIFESTO `96c972f101fea59266e8358ee87a5e92925482abbb5266ea45071d68977ffe26`;
checkpoint `00b0eb129af75c83321f66b46df134211d2fa98156c21258b60c1e2f8ba96a81`;
DONE arquivo `7bb16c240cd91a8190f07a17787f785f9cb1244a2eb37c50b2f975e1c64854e3`;
build `ee00fcde5fe53b87e80cafac4448e149fe97f4b9b1510b9709ba68c1ff12f517`;
receita `f143be2c4bf090d7aa921804750715a321d926717b81d94e3ef6947902b1d2eb`;
preflight `716d4c8397fbee4dec84a598ace689135de6d15474c3447bfedc40259d9c1606`;
fontes `360c30964e171c2732af3a09d72797f497cde0ba0a93894bd670433101212c93`;
métricas `9c9a21fbe58415cab73ae370e59516b8aab117b8cb20a88f9dbd87b8cb811a3f`;
julgamento `7e28a178e23b5d6dc1f6aeb7afd6d9f214abe4960be2bca79a995ec2afca9163`;
E fechado `6e35fd80e57937910c4d8773fb3685b0f8cfcd707d6b930f82a9f393f1610531`.
`max_local` lábios 5,73 / perfil 9,145 mm w100, combos
L75/L100×P25/50/75 4,724–8,257 mm herdados sem mudança; olhos/cabelo
delta 0, pesos 0/0, H16 disp0.

## Resíduos v26 provados executando a v26, fechados na v27

`build.py` executa a guarda v26 real (fonte fatiada antes dos casos
dela, hash conferido, sem escrever na v26) e a v27 sobre a **mesma
mutação/declaração**: nos 32 casos a v26 **APLICA**
(`APLICADO_SIMULADO`, furo provado, não hipotético) e a v27 aborta
limpo com alvo intocado (hash de estado completo antes/depois).
Sonda prévia direta nos validadores de imagem v26..v21 descartou os já
fechados pela subjacente (ASCII sem NUL, tag duplicada/ordem, ciclo
IFD, ICC size/tag duplicada/offset no cabeçalho, JFIF/JFXX/Adobe
interior, sRGB+iCCP, oFFs/sCAL/sPLT/pCAL, chunks ancilares
duplicados, DHT classe, XMP sem RDF; `rdf:Description` com about
duplicado segue não-furo, RDF legítimo).

Fechados (32): TIFF count zero; FLOAT/DOUBLE não-finito (NaN/Inf);
enums semânticos fora do conhecido (Compression, Photometric,
Orientation, ResolutionUnit, ColorSpace, SensingMethod e demais da
tabela); ExifVersion desconhecida; ComponentsConfiguration inválida;
DateTime/DateTimeOriginal fora de formato/calendário; valores
parcialmente sobrepostos entre si; ICC flags/atributos reservados;
mntr sem tags obrigatórias; tipo incompatível com a assinatura (wtpt
text); interior desc/text/curv/XYZ incoerente (count lixo, text sem
NUL, curv count que não cabe, gamma zero, XYZ truncado/negativo); XMP
com extensão GUID/total/offset incoerentes com o HasExtendedXMP,
declarado sem extensão ou não-GUID; JPEG DQT id duplicado;
`preservar_folhas27` por elemento exata (folha a menos →
`DIVERGENCIA_SEM_PRESERVAR_FOLHA_V27`); sem declaração v27 →
`DECLARACAO_AUSENTE_V27`. Códigos: `DECLARACAO_INVALIDA_V27` ×30 +
1 + 1. **13 positivos v27** aplicados simulados (apertos declarados
com positivo legítimo atualizado: perfil ICC legítimo virou mntr
completo — desc/cprt com interior válido, wtpt/rXYZ/gXYZ/bXYZ XYZ,
rTRC/gTRC/bTRC curv; desc/cprt sozinhos não são mais positivo — e o
JPEG legítimo ganhou extensão XMP coerente GUID/total/offset).
**4 abortos de regressão herdados** (`ALVO_NAO_FECHADO`, `DOSE_NO_HEAD`,
`SLOT_TEXTURA_DIVERGENTE`, `COLOR_DIVERGENTE`), alvo intocado.

## Hashes v27

BRIEF `cd2c35c561e31da8cf15babc1d893b933dc45d1a422e5419fd39102ee33fe2d9`;
front `c677824b8e56568ec5b37be12bb07115f2b2ff02379ad476c353a2994e884d2a`;
build `5c196720a8be126637e97323d13f80db9666aec54316fb5267b6554360e1fcc5`;
make_manifesto `74175d2f34c1bb6a39a879eba3397318cfcc823ebdfcf25b1b4db324a1ce6360`;
scripts/passo_fontes `c0150a8d2c8cb71320dcfb38bfab988c2071b3ffa8cf0d460ec03437c1ed08bf`;
fontes `a09cce8c9e0ec066391e3d2d97e9087e2b2d826d61f7d1df8a5361df0d2993b4`;
preflight `f302261da875478491c286d4c685153d54d136b1825ad15001c1411c0096c144`;
receita_v27 `2386e9c6caf154e5cdeca9be1045bd1ba6550c1d3d09b8879c7d2310c444ed96`;
métricas `9ef52fa84d473df25fc516884b9f9dc9d834e096c2d75ce857643f4e6b6a0b81`;
MANIFESTO `7974b02197bd27c82d4e97873329ea80d27fb8aba8fbb24f7c78c913d9dd1b5c`
(9 arquivos, 0 folhas, hashes reconferidos ok);
julgamento `a984efdb9d235a4eab1d3d378cf6b71c97cc7c6c3ee5495c56f9707eb9d059c1`.
Checkpoint final/DONE: hash no conteúdo do DONE (gerado pela
biblioteca no `run` final, nunca editado à mão).

## Limites e plano final

Offline e numérico apenas: **sem avanço visual provado** — nenhum
print novo, nenhuma folha, nada para Lucas julgar visualmente nesta
rodada. A guarda fecha furos de validação sobre pacote fechado
compatível por hash; não prova leitura do rosto no jogo. Próximo
passo visual só quando cabelo-depois17 **e** corpo-unificado-v11
fecharem DONE+hash+manifesto+GLB único+folha própria **e** a fila
Godot liberar após as prioridades: aí re-render frontal/perfil/3-4
afastado rosto+tronco sem roupa de verdade, V30 lado a lado na mesma
pose/enquadramento ou sem equivalente direto declarado, folha própria
olhada antes de anunciar. A/B/C/D/E e Q13–Q15 abertos para Lucas;
dose não presumida; H16 disp0 intocado.

## Aprendizado

A etapa 02 desta cadeia de guardas leva ~1 h (executa v26..v8
aninhadas); `timeout` externo curto do agente só mata e refaz do zero
— retomada deve respeitar o `timeout_s: 14400` declarado no front e
rodar em background sem teto próprio. O checkpoint fez o papel dele:
01 pulada por hash nas duas retomadas, perda ≤ etapa aberta.
