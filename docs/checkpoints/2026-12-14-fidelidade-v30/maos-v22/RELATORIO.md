# Mãos v22 — posição empilhada/orientação + dominância polegar corrigida (scratch, sem integração/commit/push)

Produto 0.0.10; 0.1 só prints V30 julgados por Lucas + S25; grip dele é 0.2; H16 perfeito estacionado (disp 0: geometria formaA/B intacta).
Cláusula literal: "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
Sem roupa verdade: `dress_001*`+`panties_001*`+`body_010*` ocultos (exceção rotulada; hide normativo só dress_001*+panties_001*, complemento mangaC visível rotulado à parte). Frontal afastada + close palma/dorso/polegar, V30 f080 lado a lado com equivalência PARCIAL declarada; SEM equivalente direto p/ titjob sem roupa verdade/idle.

## Nascimento/checkpoint
Destino novo pelo kit v3 (`gerar_frente_v3.py`, tipo corpo, PYTHONPATH infra-checkpoint-frentes, --raiz scratch), `--validar --estrito` ok; `plan .`+`run .` pela biblioteca única, checkpoint/DONE nunca editados à mão. Base v21 conferida por hash: RELATORIO `1f2869dfc3caff2efd63bf39a638c7c5c1d3dfe25155c700533400d42178687e`, MANIFESTO 564 linhas `b5b62082215be6a8f6cbdcb19d2ee947486490a1181121a6a8a9f3c66ed58776`, checkpoint/DONE `da122a21e631f59d8ac97b5e9d59d13fa8c545e02a63ce14eaefe646f81a99c4`, principal `9929645d9f2c1c2c865150c7eb5c1cfdb5032c43098bf76d683c559302f223f3`, interface `252378d034d57c18fc6a31a758290ffe9b4de089f5c82e1d5b2644bc605e615c`, V30 `8b555c59995ddfbaeb0c43698effbf7c6fbaa3da67496659256abb1dcedd1044`. Esperas nomeadas nádegas22rec/braços21/pelve30rec sem DONE na coleta (pelve30 e braços21 fecharam durante; nádegas22 não) — um Godot neste projeto (/proc exe/cwd), Xvfb, nice, OUT_DIR/mtime conferidos (.scn mais novos que GLB em logs/mtime_scn_glb.txt). Run1 estourou timeout sob contenção (import+main 16 probes/170 renders sem probe json), run2 morto por restart da VM no main, run3 (import pulado, vistas não-julgadas cortadas) fechou 04_render+05_folha: 306 renders, 0 SCRIPT ERROR nos 3 logs, hidden 21.

## Método (metrics `5005c6414d49a29f1bedec60db7d38f0e2e808920801c3c0cc7272871b8c5b6e`)
Sem mais dose axial/radial. Controles prop/retopoA/banda_blow/formaA/formaB v21 por hash (npz+GLB copiados, sem refazer). Pesos polegar R restaurados p/ distribuição retopoA (mesma topologia/ordem; blend denso feather massa thumb.R, L intocado saudável): sonda alpha 0,5/0,75/1,0 + authored65R; opções separadas thumbA75/thumbA/thumbB sem empilhar candidata. Posição empilhada/orientação: dicts separados empilhaY/rollX15/rollXm15/rollZ15 sobre cascataA + interface braços20 AY/AZ/BA × BB/BC/BD, sem presumir Q31/comb/saddleW/cascata/dose/manga/prop. Referências em `REFERENCIAS.md`.

## Resultado medido
- Dominância thumb R: formaA 369/0/4 → thumbA75 298/18/61 → thumbA 259/41/78 (= retopoA 262/41/78); thumbB 258/41/78. L intocado.
- Gate `max_local` 1,7 sem afrouxar: thumbA metric pior 1,687 (ass) 8/8, banda_t 7/8 (ass 1,720 vs formaA 1,713) — NÃO fecha banda; thumbA75 1,687 8/8 banda 1,718; thumbB metric 1,701 7/8 banda 1,723. Authored65R rejeitado medido: metric 2,177 3/8.
- Orientação/empilhamento (banda_t formaA/thumbA): cascataA 1,541, empilhaY 1,583, rollX15 1,611, rollXm15 1,493, rollZ15 1,538, cascataB 1,628 — sem cobrança de gate, sem ganho visual (abaixo).
- NPZ thumbA `49cc20f7930a45275b0f23defc470513035e98bb59c375ad366ba744730dd949`, thumbA75 `07251d684eca587f19236b72eb9501c1717da32b8dfa644d21792257d984e7fd`, thumbB `87cfb70c4e4c51ed64716cc1a568460d629833e68b8a1a1740c582e780ca3923`; GLB mangaB thumbA `2032ea627dd2938bf86f8108e10c4f9cf5b70604d3db8ddd2eb0c5caa487abe1`, thumbB `280450acf36e9a58867852d52ac8328eab403a60de899bbcf190a050db92539b`.

## Interface braços20/21
Build/render usaram braços20 fechada por hash (RELATORIO `1da1dadcf8a137ac053013f0ee225025048ad58ebdc155ce38af5fff0ff42379`) AY/AZ/BA/BB/BC/BD sem empilhar porque braços21 não tinha DONE+hash+folha na coleta: banda_t formaA/thumbA AY1,887/1,886 AZ1,999 BA2,066 BB1,887/1,886 BC1,975 BD2,045 (acima de 1,7; candidata não presumida). Braços21 fechou durante o render (RELATORIO `13dbf1a77220e4eafda23878d6024587765527e168a6d67e0f8e2c5f9d2c1f2d`, checkpoint/DONE `10eb2025c5d95bb2d18d0c7e727079793ba44c7dfaa5718ffc3fcd60eeec956b`, folha principal `1c2b6f5816de88cf435193de091b3f816d095a272c0fc92be59c58183a53f9de`): sonda offline BE/BF/BG em `interface_bracos21.json` `868a5006262d0314bdcb98fb6192037b53fdd70242b23420d007c463d1738f68` — thumbA banda_t 1,886/1,952/2,024, thumbB 1,915/1,931/2,002 (acima de 1,7; não renderizada/empilhada aqui — decisão Lucas/coordenador).

## Julgamento visual (detalhe `out/julgamento.md` `65024ca785071236b6fb31ddc50b141c20116314f313b46cb57e0d5fc943e98c`)
Frontal afastada indistinguível entre variantes; close herhandR polegar marginalmente mais presente em thumbA/B mas leitura segue garra fina sem palma/dorso plano; base palma/dorso garra persiste; interface braços20 massa entrelaçada em todas; dicts empilhaY/roll quase indistinguíveis do controle, dorso não vem p/ câmera. V30 f080 parcial não reproduzido.
**Veredito: NÃO fecha visual** (ganho de fundação: dominância corrigida sem cobrar gate além de banda +0,007; banda 7/8). Aprendizado: restaurar pesos retopoA sobre geometria forma é grátis em gate — opt hinge sem restrição de dominância é que colapsava; roll local de mão ±15° não é orientação (pronação tem de vir resolvida da cadeia do antebraço/interface braços) e empilhaY sem IK é invisível.

## Folhas (hashes integrais)
- principal `3f54b3bf9dd9c0eca49f45e542e6c5d4e1f973949013aecd07100e82e4c1b8a5` sheets/folha_principal_titjob_semroupa_v22.png
- interface/opções `e8532bd7931b2f2cfe9a82e08b72a250b24324defada356d8431812f6c9a6d66` sheets/folha_interface_opcoes_v22.png
- V30 lado a lado `d79ac043beea1e7cfa6f62770fd9cf707cc5ab7ce157042a06470aea4b69509c` sheets/folha_v30_lado_a_lado_v22.png

Limites: scratch sem integração/commit/push/0.2; escolha de variante/interface é de Lucas nos prints + PC/S25; grip dele 0.2; equivalência V30 parcial.
