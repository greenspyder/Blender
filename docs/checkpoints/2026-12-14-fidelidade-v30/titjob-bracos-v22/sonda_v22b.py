"""Sonda v22 rodada 2: combos orientacao nas 3 bases AY/AZ/BA
(BE/BF/BG). Rodada 1 (logs/sonda_v22.txt): roll-0,15 palmaAbsz
0,995/0,966 cont202 uniao x157,7; backL0,3 dorsoAbszL0,997
dirL68->56 cont199 uniao y203,8; medial-0,15 dir62,7/47,5 mas
cont189 uniao y219,8; tilt fraco; twist_l-70 max_local
2,937->2,629 sem mudar direcao dedos. Combos um a um."""
from sonda_v22 import show22

COMBOS = [
 ('roll-0,15', {'roll_delta': -0.15}),
 ('back+0,20', {'back_delta': 0.20}),
 ('roll-0,15+back+0,20', {'roll_delta': -0.15, 'back_delta': 0.20}),
 ('roll-0,15+back+0,35', {'roll_delta': -0.15, 'back_delta': 0.35}),
 ('roll-0,075+back+0,20+medial-0,075',
  {'roll_delta': -0.075, 'back_delta': 0.20,
   'medial_delta': -0.075, 'medial_r_delta': -0.075}),
 ('roll-0,15+medial-0,15',
  {'roll_delta': -0.15, 'medial_delta': -0.15, 'medial_r_delta': -0.15}),
 ('roll-0,15+back+0,20+twist_l-70',
  {'roll_delta': -0.15, 'back_delta': 0.20, 'twist_l': -70.0}),
]
if __name__ == '__main__':
    for base, ctrl in [('AY', 'BE'), ('AZ', 'BF'), ('BA', 'BG')]:
        show22(f'{ctrl} controle v21', base=base)
        for label, mod in COMBOS:
            show22(f'{ctrl}+{label}', base=base, mod=mod)
