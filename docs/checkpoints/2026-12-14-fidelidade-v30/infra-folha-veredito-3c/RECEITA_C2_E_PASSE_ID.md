# Receita — executar o C2 pré-registrado e o passe de ID real (janela exclusiva)

Estado: **preparado offline, NÃO executado** (2026-12-14: Godot ocupado por
frentes prioritárias perna/braços/mãos/rosto/círculo; infra não compete
render; peito H16 perfeito, não tocado). Nada aqui autoriza rodar fora de
janela exclusiva/um Godot via `/proc`. Desenho congelado:
`DESENHO_C2_PREREGISTRADO.md` + hash em `out/desenho_c2.json` + plano
`out/plano_c2.json` (180 jobs geométricos).

## A. C2 confirmatório (não precisa Godot; precisa CPU sem competir)

Pré-condições: janela sem render prioritário disputando CPU (ou ordem do
coordenador), plano/desenho com hash conferindo com `out/desenho_c2.json`.

1. Para cada job do plano, regenerar a pegada pela seed/slot
   (`kit_folha_id.gerar_job`) e **exigir** job regenerado == job do plano
   (determinismo conferido, não assumido — o piloto já faz esse assert).
2. Sintetizar candidato (`sintetizar_candidato`), rodar o comparador real
   infra3 com ID (`comparador_id.compare_id`), registrar por job:
   `entregue` (top-5, peak>0,04, bbox sobrepõe pegada ±2px), `peak`,
   `max_local` global, tipo/região do blob que entregou.
3. Retomável por job (cache atômico, padrão da etapa 03); nice 19, 1 processo.
4. Inválido ⇒ próximo da stream de seeds do estrato, contado e reportado.
   Sem olhar intermediário para decidir parar/continuar: n fixo 180.
5. Analisar só com a regra congelada: `kit_folha_id.py analisar resultados.json`
   (estratos, Wilson/CP, herdado, forte90, limiar com guarda de
   monotonicidade) + secundários pré-declarados do desenho.
6. Reportar limiar (ou ausência dele) com IC por estrato e a dose declarada.
   Limiar da figura procedural **não** transfere sozinho para a malha real.

## B. Passe de ID real (precisa Godot; receita 3b continua valendo)

Base: `infra-folha-veredito-id-3b-2026-12-14/RECEITA_PASSE_ID_REAL.md`
(sha256 `56e59f71adb81c1972034d141aa0c52fb23fb0b61174ddb2a5872c644f6c5f41`).
Resumo executável, com o conferidor agora na biblioteca única:

1. Janela exclusiva confirmada em `/proc`; havendo Godot prioritário, parar e
   declarar pendente.
2. Render sem roupa, hide exatamente `dress_001*`+`panties_001*`, nunca
   `body_010*`; mesma câmera/resolução nos dois passes.
3. Passe de ID: override unshaded `ALBEDO = vec3(float(rotulo)*16.0/255.0,0,0)`,
   MSAA OFF, fundo preto, sem tonemap/fog; restaurar materiais/visibilidade
   ao sair, mesmo em erro. E/D anatômicos mapeados pelo osso/grupo, nunca
   pelo nome `_l`/`_r` (espelhado vs esqueleto).
4. Conferir offline:
   `python3 biblioteca/kit_folha_id.py conferir-id --cor frente.png --id frente.id.png --espera-regioes 1,3,4,5,8,9,10,11 --saida conferencia_frente.json`
   Exigido: `passa=true`, valores ⊆ 0..12, IoU silhueta ≥0,90, regiões
   esperadas presentes (ausência só com oclusão explicada por escrito).
5. Pose assimétrica conhecida ⇒ centroides E/D no lado anatômico certo.
6. Par idêntico com ID = 0 discrepâncias, `max_local` 0; defeito plantado
   conhecido lê tipo/região plausíveis (tudo "sombreamento" = ID não chegou
   ao comparador: parar).
7. Folha real via manifesto estrito (biblioteca única, abaixo), V30 lado a
   lado na mesma pose/enquadramento ou sem-equivalente declarado+motivo por
   vista; veredito nasce pendente; Lucas/PC/S25 portão final.

## C. Adoção pelas frentes (biblioteca única, copiar o snippet, não o código)

```python
import sys, json
sys.path.insert(0, "/home/hatch/workspace/scratch/infra-folha-veredito-id-3c-2026-12-14/biblioteca")
sys.path.insert(0, "/home/hatch/workspace/scratch/infra-folha-veredito-id-2026-12-14/codigo")
import kit_folha_id as kit
import folha_veredito as fv, comparador_id
man = json.load(open("manifesto_folha.json"))
kit.validar_manifesto(man, estrito=True)   # recusa antes de montar a folha
rep = fv.build(man, "out_folha", comparador_id.compare_id)
```

CLI equivalente: `python3 biblioteca/kit_folha_id.py validar --estrito manifesto_folha.json`.
Regras cobradas: sem roupa; hide normativo exato; `body_010*` nunca oculto;
DIAG fora; V30 ou sem-equivalente **com motivo** por vista; célula com imagem
**e** ID; referência com imagem e ID; vistas não vazias. Gate `max_local`
tau 0,04; sugestão automática nunca aprova.

## O que esta receita NÃO fecha

Fidelidade ao V30, julgamento visual, limiar na malha real. Fecha, quando
executada: "C2 medido no desenho pré-registrado" e "passe de ID real existe
e é conferível" — cada um no seu portão, Lucas por último.
