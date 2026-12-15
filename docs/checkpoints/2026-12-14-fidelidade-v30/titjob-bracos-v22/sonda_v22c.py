"""Sonda v22 rodada 2c: back sozinho equilibra (cont sobe 3 bases,
uniao y cai, x preserva) mas so gira L (back_r fixo 0,45).
Testa back_r 0,65/0,80, back+0,35, back+roll_off R leve."""
from sonda_v22 import show22
COMBOS=[
 ('back+0,20+back_r0,65',{'back_delta':0.20,'back_r':0.65}),
 ('back_r0,65',{'back_r':0.65}),
 ('back+0,35',{'back_delta':0.35}),
 ('back+0,20+roll_off-0,075',{'back_delta':0.20,'roll_off_delta':-0.075}),
 ('back+0,20+back_r0,65+roll-0,075',{'back_delta':0.20,'back_r':0.65,'roll_delta':-0.075}),
]
if __name__=='__main__':
    for base,ctrl in [('AY','BE'),('AZ','BF'),('BA','BG')]:
        for label,mod in COMBOS:
            show22(f'{ctrl}+{label}',base=base,mod=mod)
