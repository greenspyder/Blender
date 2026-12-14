# Receita — janela exclusiva: C2 180 jobs + passe de ID real

Estado: **preparado offline, NÃO executado**. Snapshot 3w
(`out/snapshot_guarda.json`, 2026-12-14 17:30:29 BRT): 4 Godot vivos,
loadavg 19,46/14,66/12,02 em 4 CPUs — janela não livre pelo critério
congelado (0 Godot e load1 ≤ ncpu), lidos no mesmo instante: fecham os
dois eixos. Nada aqui autoriza rodar competindo com render prioritário
(nádegas urgente, perna bugada titjob, braços, mãos, rosto, círculo preto
barriga titjob, boca) nem fazer polling esperando janela: quem chama decide
a hora; o executor confere uma vez e recusa se ocupado. Etapa manual/sem
julgamento visual enquanto offline; peito H16 perfeito não iterar, cap/bico
tL rejeitado voltar ao anterior, vestido ok.

## Vistas de julgamento — correção Lucas 2026-12-14 17:25

Toda folha/vista de julgamento: **legível**, sem roupa, **casaco oculto**,
**câmera afastada mostrando a parte julgada**, **ângulos da referência** ou
declarar **sem equivalente direto**; **render que não mostra a parte não
conta** como evidência/julgamento daquela parte — não aprova nem reprova a
parte, é vista inválida para aquele julgamento e se refaz afastada/no
ângulo certo antes do veredito. Hide normativo somente `dress_001*` +
`panties_001*`, nunca `body_010*`; casaco/`body_010` oculto só como
**exceção Lucas rotulada** nas vistas de julgamento, rotulada na folha,
sem entrar no hide normativo do passe de ID.

## A. C2 confirmatório (180 jobs, sem Godot, CPU exclusiva)

```bash
cd ~/workspace/scratch/infra-folha-veredito-id-3d-2026-12-14
python3 executor/executar_c2_guardado.py
# ocupado  -> exit 3, nada criado, declarar pendente (não repetir em loop)
# livre    -> 180 jobs, cache atômico em resultados/c2_confirmatorio/jobs/,
#             análise congelada em resultados_c2.json só com 180/180
# morte no meio -> rodar de novo retoma do cache (perde ≤1 job)
```

Desenho/critérios congelados na 3c (larguras 2/2,828/4 × categoria ×
d_vis, n=30/estrato, herdado ≥29/30, forte90 30/30, desfecho top-5 peak
`max_local`>0,04 sobrepondo pegada ±2px). Limiar da figura procedural
não transfere sozinho para a malha real.

## B. Passe de ID real (Godot, janela exclusiva)

```bash
cd ~/workspace/scratch/infra-folha-veredito-id-3d-2026-12-14
python3 executor/executar_c2_guardado.py --passe-id-checklist
```

Liberado o checklist, seguir a receita 3c B
(`../infra-folha-veredito-id-3c-2026-12-14/RECEITA_C2_E_PASSE_ID.md`):
hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*`
(casaco/`body_010` oculto é só a exceção Lucas rotulada das vistas de
julgamento 17:25 e não entra nesta receita);
ID unshaded x16, MSAA off, fundo preto; conferir com
`kit_folha_id.py conferir-id` (IoU ≥0,90, regiões esperadas, E/D
anatômicos pelo osso/grupo, nunca pelo nome `_l`/`_r` espelhado); folha
via manifesto estrito, veredito nasce pendente, vistas conforme a correção
17:25 acima. Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## C. Adoção pelas frentes

Inalterada da 3c: snippet da receita 3c C + `validar --estrito` da
biblioteca única, acrescida da correção de vistas 17:25 acima. Auditoria
3w: nenhuma frente prioritária adotou ainda dentro do método declarado
(ver `RELATORIO.md`).
