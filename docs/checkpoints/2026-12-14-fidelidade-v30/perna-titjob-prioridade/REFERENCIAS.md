# Referências externas — titjob W (anti-anéis, 2026-12-14)
Pesquisa antes de construir (fontes citadas; aplicação declarada):
- Quebra de repetição/anel perfeito: variação de 5–10% e breakup por
  ruído distorcendo bandas/ondas evita leitura de alvo concêntrico;
  procedural precisa bakear antes de exportar p/ engine.
  https://roo.beehiiv.com/p/blender-procedural-textures
- Hand-painted estilizado: valores pintados no albedo, transições
  suaves, geometria apoia a pintura (não microdetalhe); evitar ruído
  fotográfico colado — daí modulação angular determinística suave
  (sin 3/5θ) em vez de noise fotográfico.
  https://mdskill.dev/arjun988/blender-skills/hand-painted-style
- Contorno desenhado em textura some em mip se fino demais (mín.
  ~4–6 px em 1K); texel density manda na leitura do detalhe pintado
  — manter contorno/ponta/highlight com largura do t10 e 2048.
  https://novasolutions.technology/games-development/services/texturing/creating-hand-painted-textures-for-game-graphics.html
- glTF/Godot: procedural não viaja; bakear em imagem no baseColor
  (Principled) antes do GLB (regra dura do projeto cumprida: imagem
  2048 dentro do GLB).
  https://app.cinevva.com/guides/blender-to-godot-export-checklist
  https://bitsoulhosting.com/marketplace/blog/blender-5-gltf-export-what-breaks-unity-godot-ue5
Aplicação no W: ponto intermediário t06→t10 (contraste 0,78) +
sulco/rim mais fracos/largos e modulados angularmente + borda
ondulada ±2%; contorno do bico/ponta/highlight preservados.
