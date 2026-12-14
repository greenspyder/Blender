# Passe de ID semântico nos renders reais (Godot) — especificação, NÃO executado aqui

Estado: especificado offline nesta frente (Godot ocupado por outras frentes;
render só em janela livre / um Godot via `/proc`). Antes de o rótulo valer no
jogo, um render real precisa passar nas conferências do fim.

## Contrato de saída (por vista, mesma câmera/resolução do render de cor)

- `<vista>.png` — cor, SEM ROUPA: hide normativo só `dress_001*` + `panties_001*`,
  nunca `body_010*`. DIAG (se existir) em pasta/prefixo separado e rotulado,
  fora da folha normativa.
- `<vista>.id.png` — passe de ID: fundo 0; corpo com rótulo semântico 1..12
  (taxonomia `figure.LABELS`: cabeca, cabelo, peito_E/D, barriga, nadega_E/D,
  coxa_E/D, braco_E/D, outros). E/D anatômicos da personagem — mapear pelo
  osso/grupo, NÃO pelo nome `_l/_r` do jogo (espelhado vs esqueleto).
- Manifesto da folha declara por vista `v30_frame` (V30 lado a lado, mesma
  pose/enquadramento do vídeo) ou `sem_equivalente_declarado` + motivo.

## Como gerar (ordem de preferência)

1. **Cor de vértice autorada/baked por região** na malha (canal R = rótulo):
   região por argmax de peso dos ossos do grupo semântico, suavizado só na
   fronteira (o ID final é duro: argmax). Sobrevive a pose/morph; defeito de
   forma herda o ID da região — que é o ponto (mesma malha).
2. Material override unshaded no segundo passe: shader que emite
   `ALBEDO = vec3(float(rotulo) * 16.0 / 255.0, 0, 0)`, sem luz, sem fog,
   sem tonemap/ajuste de cor no viewport do passe de ID; MSAA desligado
   nesse passe (AA mistura IDs na borda); fundo preto (0).
   Codificar ×16 e decodificar `round(R/16)` absorve a conversão sRGB do PNG;
   nunca gravar o rótulo cru 1..12 esperando leitura exata.
3. Alternativa se cor de vértice não existir: superfícies/meshes separadas por
   região com material flat por região — só vale se a fronteira entre regiões
   for a fronteira semântica, não a de costura do GLB.

Esqueleto do passe (adaptar ao harness de render existente da frente; o hide
normativo é o mesmo do render de cor):

```gdscript
# passe 2, mesma câmera: troca material, renderiza, restaura
for mi in mesh_instances:
    var n := mi.name
    if n.begins_with("dress_001") or n.begins_with("panties_001"):
        mi.visible = false          # normativo; body_010* NUNCA aqui
    else:
        mi.material_override = mat_id  # unshaded, lê COLOR.r como rótulo
# viewport: msaa_3d = OFF, fundo preto, sem tonemap; salvar .id.png
```

## Conferências obrigatórias no primeiro render real (antes de usar o rótulo)

1. Valores únicos do `.id.png` decodificado ⊆ {0..12}; fundo = 0.
2. `body_010*` visível (área de ID > 0 compatível com a silhueta do render de
   cor; alfa do ID vs alfa da cor: IoU alto, divergência só borda AA).
3. Cada região esperada na pose tem área > 0 ou ausência explicada por oclusão
   (ex.: nádega em vista frontal); peito_E/D e coxa_E/D nos lados anatômicos
   certos (conferir com pose assimétrica conhecida).
4. Par idêntico (mesmo render × ele mesmo) = 0 discrepâncias; defeito plantado
   conhecido (ex.: morph dose) lê tipo/região plausíveis, não "sombreamento"
   em tudo — se ler, o ID não está chegando ao comparador.
5. Hashes de imagem+ID entram no veredito/2; mudar qualquer um força revisão
   (`to_review`), aprovado com hash igual é herdado sem reauditar.
