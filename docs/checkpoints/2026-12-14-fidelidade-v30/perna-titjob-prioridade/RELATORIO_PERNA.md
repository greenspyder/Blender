# Perna titjob — pivô + receita P0–P4 (2026-12-14)
Scratch `~/workspace/scratch/perna-titjob-prioridade-2026-12-14/`, sem
integração/commit/push/dose presumida, protegidos/proj-hibana intocados.
Pivô Lucas 13:29: variante bico W parada/rejeitada (evidência em
`titjob-protoW-2026-12-14/PIVO_REJEITADO.md`, não apresentada como
direção), vestido ok, prioridade perna/braços/mãos/rosto. Peito H16,
bico pré-tL e vestido preservados (base `cage_V20_t10.glb`
`7ccfebebd4e5917cf62a7020185922cda0fff263d9fd52008ab38d48b88e29f8`;
pesos só perna/virilha, morphs só perna). Diagnóstico aplicado:
RELATORIO `f7ff2ae33632b046e2803361afaea39f8a09276a3dd614581066fc177fe839f5`,
RECEITA `0eec8e593d88e4b4a479b3c2126ee0b917c810aaec80090de5120955ee6d1449`.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
V30 f080 sem equivalente de perna inteira (declarado nas folhas).
Hide normativo só `dress_001*`+`panties_001*` (hidden 11 no probe),
nunca `body_010*`; DIAG rotulado separado. 3 tags novas × 9 vistas
(Rstack0/Rstack05/RDIAG) + base Vt10 reusada como Rbase (mesmo
GLB/dict/stack1), script_err 0, mtime GLB 16:51 < import 17:26 <
render 17:31 UTC conferidos.

## Aplicado
- P0 partilha simétrica linha média (|x|<30 mm, y .95–1.05) — sozinho
  piora p99 virilha (3,18→5,38): partilha sem suavização não basta.
- P1 desempilhar: `legstack` 0/0.5/1 escala 9 morphs de coxa
  (D_groin/G/H/I/J/M/Q/R/S), mantendo `protoN_grointopo_a`.
- P2 suavização pesos mascarada perna+virilha 60 it λ0,5, AUX-knee
  preservado, truncado top-4 e re-medido.
- P3 dict estreitar −5°/−10° (rotação local z DEF-thigh): largura
  AUMENTOU 1,163→1,210/1,253 m — eixo errado, rejeitado como testado;
  pose larga segue aberta (dict é a causa-mãe, abdução 77,3°).
- P4 AUX-knee faixa y .60–.72 + morph `protoPerna_rotula` 6 mm.
- GLB `proj/cage_perna_receita.glb`
  `1296f16e45fac634196b1142899b24ebe26fc2e82ab4ab23d3207f5e19b5d943`.

## Medições (`out/receita_metricas.json`, stretch ref rest+morph)
Base stack1: virilha p99 3,175/max 12,507; perna p99 1,958.
Receita P0P2P4 stack0: virilha p99 3,309/max **4,654**; perna p99
**1,878**/max 4,654. Stack0.5: max 5,540, p99 1,893. Stack1: max
4,709, p99 1,904. **Portões NÃO fechados**: virilha max <3 ✗,
p99 perna ≤1,65 ✗ (melhora grande, teto top-4/pose). Largura perna
1,163 m inalterada sem dict.

## Visual (olhado, `out/julgamento.md`)
Stack0: topo da coxa mais cheio/menos tubo liso; pose sapo igual,
joelho pouco definido, canela fina igual, artefato escuro linha
média da virilha + manchas no close. Stack0.5 intermediário.
Não está igual ao V30 nem "perna corrigida" no olho.

## Folhas
`folha_v30_perna.png` `377c4df79270288b230c8f222df30052c8fea8acae390fd11e77689d47e3acf3`,
`folha_perfil_perna.png` `1a34e79370a83867438a7f183ab2fe753751b050889ea4a718ea587d9fb3296d`,
`folha_zoom_perna.png` `24606595ffbfefd25ffda9553c13d901ae0c26b1241f77e9b3bbf6861f537b95`.
Manifesto integral `MANIFESTO.sha256` (exceto `.godot/`/`__pycache__/`).

## Aprendizado
1. P0 isolado piora; P0+P2 juntos derrubam max 12,51→4,65. Top-4
   come parte do ganho denso do diagnóstico (5,54/1,578 era teto).
2. Desempilhar (stack0) não melhora p99 (ref muda) — forma no print
   é quem decide, dose do Lucas.
3. P3 no eixo local errado alarga; estreitar pose pede eixo de
   abdução real do DEF-thigh, medido antes de renderizar.
4. Artefato de linha média aparece no close mesmo com max menor:
   número melhor ≠ costura invisível.
Próximo passo único: Lucas julgar base×stack0.5×stack0 nas folhas;
se aprovar direção, P3 eixo certo + costura média. Lucas/PC/S25 final.
