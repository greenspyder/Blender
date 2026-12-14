# Receita — passe de ID real conferível (janela livre futura)

Estado: **preparado offline, NÃO executado** (2026-12-14: Godot ocupado por
frentes prioritárias perna/braços/mãos/rosto; infra não compete render).
Base: `infra-folha-veredito-id-2026-12-14/codigo/PASSE_ID_GODOT.md`
(sha256 `2f7d8b1e97a7f5f25c92468287f6df9928ed6c83693d8906b5034eb63d419d87`).
Esta receita transforma a spec em sequência executável e conferível; nada
aqui autoriza rodar fora de janela exclusiva/um Godot via `/proc`.

## Pré-condições (todas, antes de abrir o Godot)

1. Janela exclusiva confirmada (nenhum Godot de frente prioritária em
   `/proc`); se houver, parar e declarar pendente — não enfileirar atrás
   de render de corpo sem o coordenador mandar.
2. Harness de render da frente dona da pose já produz `<vista>.png` sem
   roupa (hide só `dress_001*`+`panties_001*`, nunca `body_010*`).
3. Fonte do rótulo decidida: cor de vértice por região (preferida, spec §1)
   ou material override unshaded lendo `COLOR.r`. Sem fonte de rótulo por
   região, o passe não nasce — não improvisar por nome de mesh de costura.

## Sequência (uma vista primeiro: frente, pose base)

1. Render de cor normal → `frente.png` (mesma câmera/resolução de sempre).
2. Segundo passe, mesma câmera: material override unshaded
   `ALBEDO = vec3(float(rotulo) * 16.0 / 255.0, 0, 0)`, MSAA OFF, fundo
   preto, sem tonemap/fog/ajuste de cor → `frente.id.png`. Hide normativo
   idêntico ao passe de cor. Restaurar materiais/visibilidade ao sair
   (mesmo em erro).
3. Conferir offline (não precisa Godot):
   `python3 scripts/conferir_passe_id.py --cor frente.png --id frente.id.png --espera-regioes 1,3,4,5,8,9,10,11 --saida conferencia_frente.json`
   Exigido: `passa=true`, valores ⊆ 0..12, IoU silhueta ≥ 0,90, regiões
   esperadas presentes (ausência só com oclusão explicada por escrito).
4. E/D anatômicos: pose assimétrica conhecida (ex.: um braço levantado) e
   conferir `centroides_xy` — `braco_E`/`peito_E`/`coxa_E` no lado
   anatômico certo. Nome `_l`/`_r` do jogo é espelhado vs esqueleto:
   mapear pelo osso/grupo, nunca pelo nome. Registrar a pose usada.
5. Par idêntico (mesmo render × ele mesmo, com ID) pelo comparador
   infra3 = 0 discrepâncias, `max_local` 0. Defeito plantado conhecido
   (dose de morph) lê tipo/região plausíveis — se tudo ler
   "sombreamento", o ID não está chegando ao comparador: parar.
6. Só então: folha real via manifesto estrito (`ADOCAO_MANIFESTO.md`),
   V30 lado a lado na mesma pose/enquadramento ou sem-equivalente
   declarado+motivo por vista; veredito/2 nasce pendente; Lucas/PC/S25
   segue portão final.

## Falhas esperadas e leitura

- IoU baixo com ID vazio/pequeno → `body_010*` oculto ou hide errado.
- Valores crus não múltiplos de 16 → MSAA/tonemap ligados no passe de ID.
- Rótulo 13+ → codificação errada ou material de cor vazando no passe.
- Região trocada E/D → mapeamento por nome `_l`/`_r` (espelhado).
- Tudo "sombreamento" → `.id.png` não passado ao comparador (modo
  degradado `passe_id=false`; rótulo não vale).

## O que esta receita NÃO fecha

C2 (exige n≥20/faixa×categoria em janela exclusiva), fidelidade ao V30,
julgamento visual. Fecha só: "o passe de ID real existe e é conferível".
