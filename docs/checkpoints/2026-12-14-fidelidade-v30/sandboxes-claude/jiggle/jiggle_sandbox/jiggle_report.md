# Relatório do sandbox de jiggle
Godot 4.7.2-stable (official) | física 3D: GodotPhysics3D | 60 Hz | sub-passos jiggle: 240 Hz

Parâmetros: {"axial_multiplier":3.0,"cloth_thickness_m":0.003,"cone_deg":32.0,"damping_ratio":0.18,"fn_hz":1.74998079292021,"gravity_scale":1.0,"length_range":[0.85,1.15],"mass_kg":0.5,"max_displacement_m":0.035,"stiffness_N_m":60.45,"swing_rotation":0.4}

== Impulso (+0,35 m/s p/ cima) ==
  chest.L: f=1.728 Hz  zeta~0.181  pico=18.5 mm  assenta(1mm)=1.52 s
  chest.R: f=1.728 Hz  zeta~0.181  pico=18.5 mm  assenta(1mm)=1.52 s
  pelvis.L: f=1.728 Hz  zeta~0.204  pico=19.9 mm  assenta(1mm)=1.35 s
  pelvis.R: f=1.728 Hz  zeta~0.181  pico=21.3 mm  assenta(1mm)=1.55 s
  inversões=0  limites={ "chest.L": 1, "chest.R": 1, "pelvis.L": 2, "pelvis.R": 1 }
  clipping (soma em 360 quadros): { "cloth_in_mass": 0, "mass_out_cloth": 0, "band_in_torso": 0, "frill_in_mass": 0, "frill_in_torso": 0, "mass_in_torso": 0, "pair_overlap_proxy": 0 }
  folga mín. roupa=2.77 mm  franja=14.29 mm
  CPU solver+franja: média 0.411 ms  p95 0.591 ms  máx 3.165 ms

== Parada brusca lateral (0,25 m/s) ==
  chest.L: lag=7.9 mm/6.7°  overshoot=16.0 mm/13.3°
  chest.R: lag=7.9 mm/6.7°  overshoot=16.0 mm/13.3°
  pelvis.L: lag=7.9 mm/7.2°  overshoot=16.0 mm/14.3°
  pelvis.R: lag=7.9 mm/7.2°  overshoot=16.0 mm/14.3°
  inversões=0  limites={ "chest.L": 0, "chest.R": 0, "pelvis.L": 0, "pelvis.R": 0 }
  clipping (soma em 288 quadros): { "cloth_in_mass": 0, "mass_out_cloth": 0, "band_in_torso": 0, "frill_in_mass": 0, "frill_in_torso": 0, "mass_in_torso": 0, "pair_overlap_proxy": 0 }
  folga mín. roupa=2.82 mm  franja=13.59 mm
  CPU solver+franja: média 0.523 ms  p95 0.599 ms  máx 39.953 ms

== Parada brusca frontal (0,25 m/s) ==
  chest.L: lag=4.6 mm/0.0°  overshoot=10.1 mm/0.0°
  chest.R: lag=4.6 mm/0.0°  overshoot=10.1 mm/0.0°
  pelvis.L: lag=4.6 mm/0.0°  overshoot=9.4 mm/0.0°
  pelvis.R: lag=4.6 mm/0.0°  overshoot=9.4 mm/0.0°
  inversões=0  limites={ "chest.L": 0, "chest.R": 0, "pelvis.L": 1, "pelvis.R": 1 }
  clipping (soma em 288 quadros): { "cloth_in_mass": 0, "mass_out_cloth": 0, "band_in_torso": 0, "frill_in_mass": 0, "frill_in_torso": 0, "mass_in_torso": 0, "pair_overlap_proxy": 0 }
  folga mín. roupa=2.75 mm  franja=14.25 mm
  CPU solver+franja: média 0.516 ms  p95 0.532 ms  máx 42.34 ms

== Giro + parada (1,5 rad/s) ==
  chest.L: lag=9.5 mm/7.9°  overshoot=15.5 mm/13.2°
  chest.R: lag=10.5 mm/8.9°  overshoot=14.9 mm/11.9°
  pelvis.L: lag=10.9 mm/9.9°  overshoot=15.4 mm/13.1°
  pelvis.R: lag=9.8 mm/8.8°  overshoot=16.1 mm/14.9°
  inversões=0  limites={ "chest.L": 0, "chest.R": 0, "pelvis.L": 0, "pelvis.R": 0 }
  clipping (soma em 288 quadros): { "cloth_in_mass": 0, "mass_out_cloth": 0, "band_in_torso": 0, "frill_in_mass": 0, "frill_in_torso": 0, "mass_in_torso": 0, "pair_overlap_proxy": 0 }
  folga mín. roupa=2.75 mm  franja=13.9 mm
  CPU solver+franja: média 0.38 ms  p95 0.542 ms  máx 2.438 ms

== Pulos (6 cm, 2,2 Hz) ==
  chest.L: lag=0.0 mm/0.0°  overshoot=35.0 mm/27.4°
  chest.R: lag=0.0 mm/0.0°  overshoot=35.0 mm/27.4°
  pelvis.L: lag=0.0 mm/0.0°  overshoot=35.0 mm/29.2°
  pelvis.R: lag=0.0 mm/0.0°  overshoot=35.0 mm/29.2°
  inversões=0  limites={ "chest.L": 9, "chest.R": 9, "pelvis.L": 10, "pelvis.R": 7 }
  clipping (soma em 270 quadros): { "cloth_in_mass": 0, "mass_out_cloth": 0, "band_in_torso": 0, "frill_in_mass": 0, "frill_in_torso": 0, "mass_in_torso": 0, "pair_overlap_proxy": 0 }
  folga mín. roupa=2.31 mm  franja=9.4 mm
  CPU solver+franja: média 0.501 ms  p95 0.534 ms  máx 35.371 ms

== Chacoalhar na ressonância (3 cm, 1,75 Hz) ==
  chest.L: lag=0.0 mm/0.0°  overshoot=35.0 mm/27.4°
  chest.R: lag=0.0 mm/0.0°  overshoot=35.0 mm/27.4°
  pelvis.L: lag=0.0 mm/0.0°  overshoot=35.0 mm/30.7°
  pelvis.R: lag=0.0 mm/0.0°  overshoot=35.0 mm/29.2°
  inversões=0  limites={ "chest.L": 23, "chest.R": 23, "pelvis.L": 21, "pelvis.R": 11 }
  clipping (soma em 360 quadros): { "cloth_in_mass": 0, "mass_out_cloth": 0, "band_in_torso": 0, "frill_in_mass": 0, "frill_in_torso": 0, "mass_in_torso": 0, "pair_overlap_proxy": 0 }
  folga mín. roupa=2.31 mm  franja=8.78 mm
  CPU solver+franja: média 0.391 ms  p95 0.538 ms  máx 0.684 ms

== Parada lateral FORTE (1,5 m/s) ==
  chest.L: lag=34.9 mm/27.4°  overshoot=34.8 mm/27.3°
  chest.R: lag=34.9 mm/27.4°  overshoot=34.6 mm/27.1°
  pelvis.L: lag=34.9 mm/29.2°  overshoot=35.0 mm/29.2°
  pelvis.R: lag=34.7 mm/29.1°  overshoot=35.0 mm/29.2°
  inversões=0  limites={ "chest.L": 3, "chest.R": 2, "pelvis.L": 5, "pelvis.R": 5 }
  clipping (soma em 288 quadros): { "cloth_in_mass": 0, "mass_out_cloth": 0, "band_in_torso": 0, "frill_in_mass": 0, "frill_in_torso": 0, "mass_in_torso": 0, "pair_overlap_proxy": 0 }
  folga mín. roupa=2.3 mm  franja=2.18 mm
  CPU solver+franja: média 0.574 ms  p95 0.608 ms  máx 45.631 ms

== Giro FORTE (4 rad/s) ==
  chest.L: lag=31.7 mm/25.3°  overshoot=35.0 mm/29.0°
  chest.R: lag=34.6 mm/29.6°  overshoot=24.1 mm/17.9°
  pelvis.L: lag=34.9 mm/32.0°  overshoot=34.7 mm/30.1°
  pelvis.R: lag=28.1 mm/22.8°  overshoot=35.0 mm/30.0°
  inversões=0  limites={ "chest.L": 13, "chest.R": 6, "pelvis.L": 10, "pelvis.R": 18 }
  clipping (soma em 276 quadros): { "cloth_in_mass": 0, "mass_out_cloth": 0, "band_in_torso": 0, "frill_in_mass": 0, "frill_in_torso": 0, "mass_in_torso": 0, "pair_overlap_proxy": 0 }
  folga mín. roupa=1.86 mm  franja=5.98 mm
  CPU solver+franja: média 0.397 ms  p95 0.567 ms  máx 0.719 ms
