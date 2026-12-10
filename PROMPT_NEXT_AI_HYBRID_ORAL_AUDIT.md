# Prompt — Auditoria da animação `oral` (`burnice_blow.blend`) e integração híbrida

## Contexto

- Projeto ROSE 1.4.10, Godot 4.7.2, repositório `greenspyder/Blender`.
- Branch: `rose/buburosto-phase-2-2-refinement`. HEAD atual: `4e9eee4`.
- Personagem: Burnice (a personagem padrão). **Foque só na Burnice.** Não ajuste a BUBUROSTO.
- A arquitetura atual é simulação (Active Body como única autoridade motora do corpo). A direção em avaliação é o híbrido: a animação fornece o movimento base (intenção e estilo) e a simulação reage por cima (interação). Esta tarefa é uma AUDITORIA e uma PROPOSTA de integração — não implemente o híbrido ainda.
- A pose correspondente no jogo é `oral` / `low_front` (documentada no spec e no `SIMILARITY.md`).

## O que já foi medido (não refaça do zero)

Uma auditoria parcial (interrompida pelo dono em 2026-12-08 12:56) mediu os arquivos de cena e deixou `AUDIT_ANIMATION_PARCIAL.md`. Os achados principais para este arquivo:

- `burnice_blow.blend` (445 MB, 24 fps): 11 armatures, 129 ações, 576 drivers, faixa da cena 540–845.
- Ação `kat.001` (`rig.002`): quadros 0–594 (24,75 s), 1730 fcurves DEF (2930 keypoints) + 2248 fcurves de controle (69745 keypoints).
- Achado central: o movimento vive nos ossos de controle do Rigify, não nos ossos DEF. Nenhuma ação anima ossos DEF diretamente na sonda principal. Os ossos DEF são movidos por constraints e drivers (432–576 por arquivo).
- `kat.001` NÃO é loop (primeiro vs último quadro: max_trans 2,07 m, max_rot 179,85°). Nenhum quadro de retorno limpo.
- **Não respondido: exportabilidade para GLB/Godot.** Nenhum GLB foi produzido; o teste de exportação ainda rodava quando a auditoria foi interrompida.

## Arquivo-fonte

- `blender-models/burnice_blow.blend`, na branch `rose/burnice-integration` (Git LFS). Traga-o de lá (worktree ou LFS pull).
- Os arquivos são grandes (445 MB) e os loads do Blender podem ser lentos e estourar memória — trabalhe numa cópia, use sondas leves, e NÃO salve nada no `.blend` original.

## Tarefa

1. **Audite a animação `oral`** (`burnice_blow.blend`, ação `kat.001`, `rig.002`):
   - O que a animação contém (quais ossos se movem, o que acontece na cabeça/boca/corpo, os momentos principais).
   - Confirme e estenda os achados da auditoria parcial para esta ação específica (DEF vs controle, shape keys, NLA).
2. **Responda a pergunta central: a animação pode ir para o Godot?**
   - Faça o bake do movimento dos controles para os ossos DEF (ou para o esqueleto visual) e teste a exportação para GLB.
   - Produza um GLB de teste (só para verificar; não commite o GLB no repo) e confirme se as ações sobrevivem à exportação e como chegam no Godot.
   - Se o bake/export falhar, documente exatamente o que falhou e por quê (com evidência).
3. **Trate o loop:** `kat.001` não é loop. Determine como usar a animação como movimento base: como one-shot, extraindo um ciclo (qual trecho fecha melhor?), ou outro arranjo. Meça e documente.
4. **Proponha a integração híbrida:**
   - Quais partes da animação viram o movimento base (ciclo da cabeça, boca, corpo) e quais partes ficam com a simulação (a peça, o contato, as mãos, a resposta ao usuário).
   - Como a autoridade motora se divide: a animação fornece a pose base e o Active Body reage por cima (interação). Proponha quais sistemas/arquivos seriam envolvidos e como a transição entre animação e simulação funcionaria (blend, peso, quem vence onde).
   - Não implemente o híbrido — só proponha e documente. A implementação é uma decisão posterior do dono.

## Documentação

- Escreva o relatório da auditoria num NOVO arquivo: `AUDIT_HYBRID_ORAL.md` na raiz do repo.
- **Não remova nem altere a documentação já feita** (`SIMILARITY.md`, `CONTROL_INTERFACE_DESIGN.md`, `AFFORDANCES.md`, etc.) — só se for muito necessário, e nesse caso explique o porquê no relatório.
- O relatório deve conter: o que a animação contém, o resultado do bake/export (com evidência), o tratamento do loop, e a proposta de integração híbrida (arquitetura, sistemas/arquivos, divisão da autoridade motora).

## Regras permanentes

- **Foque só na Burnice.** Não ajuste a BUBUROSTO.
- Linguagem neutra na documentação (termos de pose/código em crases).
- Active Body continua sendo a única autoridade motora do corpo no código atual — esta auditoria só propõe como o híbrido funcionaria; não altere a autoridade motora no código.
- Não rode as suítes de testes. Só verificação básica (o relatório e, se houver, a abertura da cena principal).
- Commite o relatório (commit pequeno, em inglês, imperativo). Não faça push — o dono decide.
