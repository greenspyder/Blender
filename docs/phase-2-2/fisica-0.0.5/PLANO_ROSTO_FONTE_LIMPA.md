# Plano — rosto na fonte Blender limpa (depois da prova do Claude)

Contexto 0.0.5bk: boca flutuante espera a prova generica do
Claude (boca grudada cabeca/mandibula + olho assentado).
Enquanto espera, nao mexer na boca. Achados ja provados por
sonda que o plano precisa respeitar:

- Risco preto sobre o olho = buraco da sobrancelha na pele
  do rosto (skin.face.003) mostrando cabelo atras. Sondas:
  sem cilio/cabelo/lineart/camada da franja persistiu; sem
  pele sumiu. Fill maior fechou (bk). Na fonte limpa: pele
  do rosto SEM buraco de sobrancelha/olho — parede fechada
  atras do olho e da sobrancelha, nunca bege na frente.
- Olho: superficie curva com o rosto, assentado (Z/SZ
  menores), castanho semicerrado visivel, sem oval/asa.
- Franja: folha baixa/chata com camada traseira cobrindo
  escalpo; baixar sem camada abre escalpo (sonda bk).
- Blush: largo/macio na bochecha, sem disco fora da
  mandibula.

## Passos quando a prova chegar

1. Ler README/prova; portar manualmente a tecnica (nunca o
   produto): massa labial superior/inferior ancorada em
   cabeca/mandibula, separada pela haste, dirigida pelo
   canal fisico mouth_open/cheek (contato, nao fase).
2. Fonte limpa: reconstruir rosto no .blend fonte (bind
   limpo), bake como script reproduzivel (defaults = GLB
   por md5), sem remendo procedural novo de forma.
3. Variantes renderizadas/lidas no Godot real, folha
   referencia/base/atual com zoom boca+olhos funda/rasa e
   frontal; variante feia/ovo rejeitada e revertida.
4. Medidas sem regressao: funda 142,0 / rasa 63,5 mm,
   lateral 0,0, dobra 6; testes minimos da area.
5. Commit pequeno, rebase sobre a ponta real, push so com
   ganho visual claro, render pos-push conferido.
