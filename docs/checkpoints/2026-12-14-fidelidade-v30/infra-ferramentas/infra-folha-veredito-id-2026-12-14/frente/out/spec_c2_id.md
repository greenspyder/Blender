# Spec folha/veredito + passe de ID (C2 redefinido ANTES de recalibrar)

Decisão: Lucas 2026-12-14 12:51, ROSE/Hibana 0.0.10, frente infraestrutura 3
Fonte: RELATORIO_VERIFICACAO.md sha256 a5bd2c0345902c472313355b16b3781805aea81fa08a2a317053556a2305d70b

## C2 redefinido por pegada visível

- **criterio_antigo**: REPROVADO como escrito: tamanho = diâmetro NOMINAL da esfera injetada (d_min borda 12px, pele 16px; meta ≤6px). Defeito quase todo oculto/enterrado contava como falha de detecção.
- **tamanho**: pegada VISÍVEL na vista: foot_px = pixels do defeito no passe de ID do candidato (antes do remapeamento semântico); d_vis = 2*sqrt(foot_px/pi) (diâmetro equivalente do disco visível).
- **categoria**: borda = pegada encosta no fundo (altera silhueta); pele = pegada inteira sobre o corpo. Definida pelo passe de ID, não pela intenção.
- **entregue_c3**: discrepância VISÍVEL (peak max_local > tau 0,04) sobrepondo a pegada (±2px), top-5 do par, com recorte na folha.
- **confiavel**: taxa entregue ≥95% com n≥20 por faixa de d_vis × categoria. A calibração desta frente é PROPORCIONAL (n menor, sem travar render do corpo): relata taxa+IC por faixa e NÃO fecha o C2 — fechamento exige n≥20/faixa em janela exclusiva.
- **faixas_d_vis**: [[0, 4], [4, 6], [6, 8], [8, 10], [10, 13], [13, 999]]
- **meta**: d_vis ≤6px na borda (herdada, agora sobre pegada visível)

## Passe de ID

- **taxonomia**: figure.LABELS 0..12 (fundo,cabeca,cabelo,peito_E,peito_D,barriga,nadega_E,nadega_D,coxa_E,coxa_D,braco_E,braco_D,outros); E/D anatômicos da personagem — atenção: nomeação _l/_r do jogo é espelhada vs esqueleto ('l' do jogo = mão anatômica direita), mapear pelo osso, não pelo nome.
- **regra_defeito**: defeito/calombo herda o ID da região hospedeira (mesma malha). ID próprio do defeito invalida a evidência de rótulo.
- **sem_id**: rótulo NÃO vale: tudo lê 'sombreamento' (medido: 6px borda peak 0,091 e pele 0,070, ambos 'sombreamento'). Modo degradado declarado passe_id=false; veredito não aprova sem ID nem declaração.
- **godot**: ver codigo/PASSE_ID_GODOT.md (não executado nesta frente: Godot ocupado, offline primeiro)

## Normativo

- **sem_roupa**: True
- **hide**: ['dress_001*', 'panties_001*']
- **nunca_ocultar**: ['body_010*']
- **diag**: separado/rotulado, fora da folha normativa (build recusa diag=True)
- **v30**: lado a lado com o jogo na mesma pose/enquadramento do vídeo, ou sem_equivalente_declarado+motivo por vista; print isolado recusado no manifesto
- **gate**: max_local (ew 5x5) tau_vis=0,04 por par; Lucas/PC/S25 portão final
- **render**: só janela livre / um Godot via /proc; calibração não trava render do corpo (nice, 1 processo)

## Fricções corrigidas no embrulho v2

- colisão módulo compare -> importlib nome único (figure no sys.path, declarado)
- volume_delta_pct ausente -> global completo sempre presente
- centroid ausente p/ recortes -> emitido; bbox fim-exclusivo declarado
