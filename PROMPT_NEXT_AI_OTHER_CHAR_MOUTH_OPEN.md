# Prompt — Procurar abertura de boca nas outras personagens (referência para a Burnice)

## Contexto

- Projeto ROSE 1.4.10, Godot 4.7.2, repositório `greenspyder/Blender`.
- Branch: `rose/buburosto-phase-2-2-refinement`. HEAD atual: `8bb73ed` (auditoria híbrida da animação `oral`).
- A auditoria anterior (`AUDIT_HYBRID_ORAL.md`, commit `8bb73ed`) e o relatório seguinte (`AUDIT_ORAL_MOUTH_OPEN.md`, commit local `bbb4017`, sem push) concluíram que **nenhuma das 129 ações em `burnice_blow.blend` abre a boca da Burnice**. O que parecia uma boca no arquivo é um mesh estático chamado `mouth`, filho de `rig.001` / `kat.002` na coleção `ceasar` — outra personagem, não a Burnice.
- **Foque na Burnice como destino.** As outras personagens são só referência de leitura — não ajuste nenhuma delas (nem a BUBUROSTO). O objetivo é aprender como a boca abre numa outra personagem e aplicar isso na Burnice.

## Arquivos-fonte

- Todos os 8 arquivos em `blender-models/`, na branch `rose/burnice-integration` (Git LFS). Traga-os de lá.
  - `burnice_base.blend` (Burnice)
  - `natsuki_base.blend` (Natsuki)
  - `burnice_blow.blend` (Burnice + `rig.001` / Caesar — já verificado para a Burnice; verificar agora os outros rigs)
  - `yuri_backshots.blend` (Yuri)
  - `yuri_backshots_alt.blend` (Yuri)
  - `burnice_ceasar.blend` (Caesar)
  - `burnice_lucy.blend` (Lucy)
  - `burnice_burnice.blend` (Burnice — ainda não sondado)
- Os arquivos são grandes e os loads do Blender podem ser lentos e estourar memória — trabalhe numa cópia, use sondas leves, e NÃO salve nada nos `.blend` originais.

## Tarefa

1. **Procure abertura de boca nas outras personagens.**
   - Em cada arquivo, liste os rigs/personagens e as ações de cada um (não só o rig da Burnice). Meça os controles de cara (`jaw`, `jaw_master`, `lip.*`, `tongue`, `chin`, `tweak_tongue`) e a distância dos lábios em cada ação.
   - Procure especificamente por animações de cena `oral` de outras personagens (Yuri, Natsuki, Lucy, Caesar) — liste os nomes das ações e veja se alguma tem a boca aberta.
   - Identifique, para cada ação com a boca aberta: a personagem, o rig, a ação, os quadros em que a boca abre, e a magnitude (ângulo do queixo, distância dos lábios).
   - Se nenhuma outra personagem tiver a boca aberta, diga isso com evidência.
2. **Documente o mecanismo como referência.**
   - Para cada ação com a boca aberta, documente COMO a boca abre: quais controles/ossos movem (queixo, lábios, língua), se é por chaves, driver, constraint ou shape key, e quais os valores ao longo dos quadros.
   - Explique como replicar isso na Burnice no Godot: quais ossos incluir no bake (`DEF-jaw` / `DEF-lip.*` / língua / dentes), ou quais valores usar para autorar o morph de abertura (`opening_morph.gd`), com os pais `DEF-` reparados como em `export_burnice.py`.
3. **O mesh `mouth`.**
   - Confirme o que é o mesh estático chamado `mouth` (33 verts, 108 mm) em `burnice_blow.blend`: a qual personagem/rig pertence, se tem alguma animação ou shape key, e se pode servir como referência de forma (não de movimento).

## Documentação

- Escreva os achados num NOVO arquivo: `AUDIT_OTHER_CHAR_MOUTH_OPEN.md` na raiz do repo.
- **Não remova nem altere a documentação já feita.** Se o achado corrigir ou complementar uma conclusão anterior, registre no NOVO arquivo, sem editar os antigos.
- O relatório deve conter: quais personagens/ações têm a boca aberta (e onde), o mecanismo detalhado de cada uma, e como replicar na Burnice (bake ou morph, com valores medidos).

## Regras permanentes

- **Foque na Burnice como destino.** As outras personagens são só referência de leitura. Não ajuste nenhuma outra personagem nem a BUBUROSTO.
- Linguagem neutra na documentação (termos de pose/código em crases).
- Active Body continua sendo a única autoridade motora do corpo no código atual — esta é uma auditoria, não uma implementação.
- Não rode as suítes de testes. Só verificação básica.
- Commite o relatório (commit pequeno, em inglês, imperativo). Não faça push — o dono decide.
