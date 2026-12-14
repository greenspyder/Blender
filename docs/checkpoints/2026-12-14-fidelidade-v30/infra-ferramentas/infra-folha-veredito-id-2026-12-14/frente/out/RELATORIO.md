# Relatório — infra 3: folha/veredito sobre comparador real com passe de ID

Scratch, sem commit/push/integração. Offline (Godot ocupado por outras frentes; nenhum render do corpo foi travado nem executado). Demo sintética ≠ print do jogo; Lucas/PC/S25 segue portão final.

## O que foi padronizado

- `codigo/comparador_id.py`: embrulho v2 do refcompare-r4 com passe de ID semântico (fricções `compare`/`volume_delta_pct`/`centroid` corrigidas; sem ID o rótulo é declarado inválido).
- `codigo/folha_veredito.py`: folha REF|ANTES|DEPOIS com discrepância ao lado do avanço (rodapé + recortes mesma janela, peak antes→depois), veredito/2, manifesto normativo validado (sem roupa, hide só dress_001*+panties_001*, nunca body_010*, DIAG fora, V30 ou sem-equivalente declarado, gate max_local).
- `codigo/PASSE_ID_GODOT.md`: como gerar o passe de ID nos renders reais (não executado).
- Checkpoint por frente desde o nascimento (`frente/front.json` + `checkpoint.json`); calibração retomável por tentativa.

## C2 redefinido (antes de recalibrar)

Tamanho = pegada visível (d_vis do passe de ID), categoria pelo ID, entregue = C3. Critério antigo segue REPROVADO como escrito; o novo não é afrouxamento retroativo, é a redefinição registrada pelo autor/verificação.

## Calibração proporcional (medida aqui)

- Desenho: proporcional sob contenção: figura procedural refcompare (ID verdadeiro), massa sx 1.03-1.16 em coxa_D/peito_D/barriga/braco_D x frente/costas com ID (32) + sem ID sx1.10 frente (4) + C1 idênticos (2); 1 processo nice; NÃO fecha C2 (exige n>=20/faixa, janela exclusiva)
- Tentativas: 36 (inválidas 4), duração da última execução 75.0s (retomada por tentativa; 1ª passagem ~896s sob contenção, nice).
- C1 idênticos: 2 pares, 0 discrepâncias.
- Rótulos com ID: {'vinco': 3, 'sombreamento': 4, 'massa_maior': 36, 'massa_menor': 2}
- Rótulos sem ID (subconjunto): {'massa_maior': 4, 'sombreamento': 2}
- Região correta com ID: 17/17

| categoria | faixa d_vis | n | entregue | taxa | IC95 | peak mediano |
|---|---|---|---|---|---|---|
| borda | 0-4 | 0 | 0 | None | [None, None] | None |
| borda | 4-6 | 0 | 0 | None | [None, None] | None |
| borda | 6-8 | 0 | 0 | None | [None, None] | None |
| borda | 8-10 | 4 | 0 | 0.0 | [0.0, 0.49] | 0.0 |
| borda | 10-13 | 2 | 0 | 0.0 | [0.0, 0.658] | 0.0 |
| borda | 13-inf | 18 | 15 | 0.833 | [0.608, 0.942] | 0.2073 |
| pele | 0-4 | 0 | 0 | None | [None, None] | None |
| pele | 4-6 | 0 | 0 | None | [None, None] | None |
| pele | 6-8 | 1 | 0 | 0.0 | [0.0, 0.793] | 0.0 |
| pele | 8-10 | 1 | 0 | 0.0 | [0.0, 0.793] | 0.0 |
| pele | 10-13 | 1 | 1 | 1.0 | [0.207, 1.0] | 0.1129 |
| pele | 13-inf | 1 | 1 | 1.0 | [0.207, 1.0] | 0.1754 |

## Folha demo + validação

- Sem referência declaradas: ['antes/costas', 'depois/costas']; escala células [1]; regressões/avanço: {"frente": {"novas_em_depois": [], "resolvidas_desde_antes": ["D1"], "max_local_antes": 0.46080886795214243, "max_local_depois": 0.041363650453476834}}
- Checks: {"C1_identicos_zero": true, "C4_sem_referencia_declaradas": true, "C5_escala_unica": true, "folha_existe": true, "veredito_valida": true, "veredito_nasce_pendente": true, "C6_herda_aprovado_hash_igual": true, "C6_hash_mudado_revisa": true, "hide_body_010_recusado": true, "hide_fora_normativo_recusado": true, "com_roupa_recusado": true, "diag_na_normativa_recusado": true, "sem_v30_nem_declaracao_recusado": true, "max_local_presente_todos_pares": true, "rotulo_vale_com_id": true}
- Todos passam: True

## Limites honestos

- Achado da calibração: d_vis sozinho mistura fita fina comprida com disco — as falhas concentram em sx=1,03 (pegada ~1px de largura, d_vis 6-13) e no braço fino; entrega sobe com a LARGURA da pegada, não só com a área. Próxima calibração deve estratificar também por largura visível (2×EDTmax da pegada) antes de declarar d_min.
- Sem ID: região sempre 'outros' e pele-sobre-pele lê 'sombreamento'; com ID a região acertou em todas as tentativas entregues e o tipo dominante é massa_maior.
- Calibração proporcional NÃO fecha o C2 (n/faixa < 20; IC largo). Fechar exige janela exclusiva, n≥20 por faixa×categoria, sem travar render do corpo.
- Figura sintética: defeito herda ID do hospedeiro por construção; na Hibana o ID vem da malha real (PASSE_ID_GODOT.md) e precisa de um render real conferido (valores únicos 0..12, body_010 visível) antes de o rótulo valer no jogo.
- Sem frame V30 nesta demo (declarado na folha); comparação real é V30 lado a lado na mesma pose/enquadramento ou declaração de sem-equivalente por vista.
- Tempos sob contenção não são comparáveis; nenhum número de tempo é critério aqui.
- Nada integrado: adoção = frentes passarem manifesto a folha_veredito.build + renders com .id.png; orquestrador continua fora.

