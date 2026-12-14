# Implementacao 2l
Copia scratch propria da 2k (base fechada nao editada). Achados provados
na copia 2k antes do patch: janela_s=1e15 com ack em t=99999 virava GO
(teto 120s so no texto); subclasse de str (__hash__/__len__ que levantam)
e de dict (get que levanta) quebravam avaliador/parser (isinstance aceita
subclasse). Correcoes em ack_gate.py: janela valida so 0<janela<=120;
tipos exatos na fronteira (type(x) is str/dict/list/tuple/int/float),
subclasse = NO-GO/invalido sem excecao. auditoria_capacidade.py e
ensaio_ack.py identicos a 2k (comparavel). testes_ack.py +6 (64),
ensaio_deriva.py +6 casos quorum (66 total), estresse com janela
1e15/120.1 no sorteio. Biblioteca checkpoint unica via PYTHONPATH.
