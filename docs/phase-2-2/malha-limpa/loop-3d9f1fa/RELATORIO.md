# Loop 3d9f1fa — boca natural, veias em relevo, blush/saliva visiveis

Base: 3d9f1fa. Referencia: d9988248 (boca selada, bochecha cheia,
blush, saliva, lingua por baixo).

## Causa raiz blush/saliva invisiveis
O quad de lineart le SCREEN_TEXTURE e desenhava por ultimo no passe
transparente, sobrescrevendo blush/saliva/fluido com a copia opaca.
Correcao: lineart render_priority=-10; blush/saliva render_priority=10.
Os tamanhos antigos estavam inflados porque nunca apareciam;
recalibrados apos a correcao.

## Boca (prioridade Lucas: feia, circulo estranho)
Malha redesenhada, nao toro: caminho assimetrico (arco superior
baixo, inferior mais fundo), tubo fino em cima e nas comissuras,
cheio embaixo, secao achatada contra o rosto, gradiente de cor por
vertice pele (borda externa) -> rosa (contato interno), labio
superior mais palido. Raio menor e recolhido; projecao so na
retirada (sucção), -4 mm fase rasa, +5 mm mergulho.

## Veias (Lucas: nao da ver; relevo mais forte, sem cor)
Albedo continua branco puro (sem cor de veia). Normal XY amplificado
2,4x nos PNGs, normal_scale 0,85->1,70 haste / 0,45->0,80 glande.
Novo mapa de roughness derivado do relevo (veia mais lisa),
roughness 0,62 com textura, metallic_specular 1,0. Relevo le no
palco e no zoom pela quebra do specular.

## Glande/blush/saliva/bochecha/camera
Glande marrom quente (escala 0,46/0,36/0,18), sem mauve nem oliva.
Blush shader radial macio ancorado no meio cheek.T/B, na bochecha.
Saliva fio+gota+ponte+brilho recalibrados, seguindo vaivem/lub.
Bochecha cheia so por osso. Camera recuada: cabeca e peitos no
quadro; pernas dele ainda dominam a esquerda (residual).

## Medidas
Anel 53,0-57,6 mm, haste 58,1-62,8 mm. Canal garganta profundidade
17,8-23,6 mm, lateral 7,3-20,9 mm nas fases, sem regressao.

## Testes
blow_grossa_xray, v4_contact_limit, internal_anatomy,
teste_controles_02, male_body_toggle: PASS.
erection_model_test: 2 falhas pre-existentes (blow dura do quadro),
nao afrouxadas.

## Residuais honestos
Pernas dele dominam a esquerda; labio superior atras da glande;
brilho de saliva ainda lamina pequena; blush discreto vs referencia;
sem prova no S25; 0.1 aberto.
