from make_sheets import sheet
sheet([
 [('V30 f080 parcial','v30_f080.png'),('F f080 sem roupa','renders_F_ref/F_f080close.png'),
  ('G11b f080 sem roupa','renders_G_ref/G11b_f080close.png'),
  ('H7b f080 sem roupa','renders/H7b_f080close.png')],
 [('H7b rosto','renders/H7b_face.png'),('F virilha','renders_F_ref/F_groin.png'),
  ('G11b virilha','renders_G_ref/G11b_groin.png'),('H7b virilha','renders/H7b_groin.png')],
],'folha_v30_F_G_H.png')
sheet([
 [(f'{t} frontal',p) for t,p in [('F','renders_F_ref/F_front.png'),
   ('G11b','renders_G_ref/G11b_front.png'),('H7b','renders/H7b_front.png')]],
 [(f'{t} quarter',p) for t,p in [('F','renders_F_ref/F_quarter.png'),
   ('G11b','renders_G_ref/G11b_quarter.png'),('H7b','renders/H7b_quarter.png')]],
 [(f'{t} perfil',p) for t,p in [('F','renders_F_ref/F_profile.png'),
   ('G11b','renders_G_ref/G11b_profile.png'),('H7b','renders/H7b_profile.png')]],
 [(f'{t} close grip',p) for t,p in [('F','renders_F_ref/F_gripclose.png'),
   ('G11b','renders_G_ref/G11b_gripclose.png'),('H7b','renders/H7b_gripclose.png')]],
],'folha_F_G_H_vistas.png')
sheet([
 [('H variante a vol1.0','renders/H7a_f080close.png'),('H variante b vol1.45','renders/H7b_f080close.png'),
  ('H variante b2 vol~1.68','renders/H7b2_f080close.png'),('H variante c vol1.9','renders/H7c_f080close.png')],
 [('H a grip','renders/H7a_gripclose.png'),('H b grip','renders/H7b_gripclose.png'),
  ('H b2 grip','renders/H7b2_gripclose.png'),('H c grip','renders/H7c_gripclose.png')],
],'folha_variantes_volume_H.png')
