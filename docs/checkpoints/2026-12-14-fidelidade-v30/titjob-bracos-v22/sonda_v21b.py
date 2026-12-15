"""Sonda v21 rodada 2: rodada 1 (logs/sonda_v21.txt) palma1
preserva contato/alarga palma-so ~15mm sem cobrar max_local;
junta0,02 sobe contato e encolhe uniao y; zL/xAlign derrubam
contato; zR-0,01 sobe contato mas dentro sobe. Combos finais:
palma0,5/1 x junta0,02, palma1+junta0,015/0,02+zR-0,005."""
from sonda_v21 import show

if __name__ == '__main__':
    for b, bb in [('AY', 'BB'), ('AZ', 'BC'), ('BA', 'BD')]:
        show(f'{bb}+palma0,5+junta0,02', b, palma=0.5, junta=0.02)
        show(f'{bb}+palma1+junta0,02', b, palma=1.0, junta=0.02)
        show(f'{bb}+palma1+junta0,015+zR-0,005', b, palma=1.0, junta=0.015, dzr=-0.005)
        show(f'{bb}+palma1+junta0,02+zR-0,005', b, palma=1.0, junta=0.02, dzr=-0.005)
