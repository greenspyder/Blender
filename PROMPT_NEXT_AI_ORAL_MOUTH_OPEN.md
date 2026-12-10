# Prompt — Achar a animação com a boca aberta em `burnice_blow.blend` e configurar o bake/export no Blender

## Contexto

- Projeto ROSE 1.4.10, Godot 4.7.2, repositório `greenspyder/Blender`.
- Branch: `rose/buburosto-phase-2-2-refinement`. HEAD atual: `8bb73ed` (auditoria híbrida da animação `oral`).
- Personagem: Burnice. **Foque só na Burnice.** Não ajuste a BUBUROSTO.
- A auditoria anterior (`AUDIT_HYBRID_ORAL.md`, commit `8bb73ed`) concluiu que a boca não abre na ação `kat.001` (controles de cara com variação 0, `DEF-jaw` a 0,16°). **O dono viu a boca aberta no arquivo** (`burnice_blow.blend`). Esta tarefa resolve essa divergência.

## Arquivo-fonte

- `blender-models/burnice_blow.blend`, na branch `rose/burnice-integration` (Git LFS, 445 MB). Traga-o de lá.
- Os arquivos são grandes e os loads do Blender podem ser lentos e estourar memória — trabalhe numa cópia, use sondas leves, e NÃO salve nada no `.blend` original.

## Tarefa

1. **Ache a animação com a boca aberta.**
   - O arquivo tem 129 ações. A auditoria anterior só mediu `kat.001` (a ação ativa do `rig.002`). Procure em TODAS as ações qual (ou quais) tem a boca aberta: meça os controles de cara (`jaw`, `jaw_master`, `lip.*`, `tongue`, `chin`, `tweak_tongue`) e o `DEF-jaw` / distância dos lábios em cada ação.
   - Identifique a ação, os quadros em que a boca abre, e a magnitude (ângulo do queixo, distância dos lábios).
   - Se nenhuma ação tiver a boca aberta, diga isso com evidência (e verifique também as outras malhas/ossos que poderiam abrir a boca).
2. **Ela foi incluída no render/export da auditoria anterior?**
   - A auditoria anterior exportou `kat.001` (a ação ativa). A ação com a boca aberta foi incluída? Se não, por quê (não era a ação ativa, não estava no NLA, era um stash mudo, etc.)?
   - Determine como incluí-la (ativar a ação, colocar no NLA, etc.).
3. **Como as ações e as configurações do arquivo ajudam a configurar no Blender.**
   - Documente o que o arquivo já tem e como usar: a lista de ações, o NLA (faixas ativas vs stashes), os drivers/constraints que movem a boca, e as configurações de bake/export.
   - Explique, passo a passo, como configurar no Blender para o bake/export incluir a animação com a boca aberta (qual ação ativar, como configurar o NLA, quais ossos incluir no bake, quais configurações de export usar).
   - Se a boca abre por um mecanismo específico (driver, constraint, shape key, controle), documente qual é e como reproduzi-lo no export para o Godot (bake dos ossos da boca, ou morph).
4. **Teste o bake/export da ação com a boca aberta** (se encontrada): faça o bake e o export de teste (GLB fora do repo, como antes) e confirme se a boca aberta sobrevive ao export e chega no Godot (no `AnimationPlayer`).

## Documentação

- Escreva os achados num NOVO arquivo: `AUDIT_ORAL_MOUTH_OPEN.md` na raiz do repo.
- **Não remova nem altere a documentação já feita** — se o achado corrigir a conclusão da auditoria anterior ("a boca não abre"), registre a correção no NOVO arquivo (diga que ele corrige/supersede aquele ponto do `AUDIT_HYBRID_ORAL.md`), sem editar o arquivo antigo.
- O relatório deve conter: qual ação tem a boca aberta (e onde), se ela foi incluída no export anterior (e por quê não, se não foi), como configurar no Blender para incluí-la (passo a passo), e o resultado do teste de bake/export (se feito).

## Regras permanentes

- **Foque só na Burnice.** Não ajuste a BUBUROSTO.
- Linguagem neutra na documentação (termos de pose/código em crases).
- Active Body continua sendo a única autoridade motora do corpo no código atual — esta é uma auditoria, não uma implementação.
- Não rode as suítes de testes. Só verificação básica.
- Commite o relatório (commit pequeno, em inglês, imperativo). Não faça push — o dono decide.
