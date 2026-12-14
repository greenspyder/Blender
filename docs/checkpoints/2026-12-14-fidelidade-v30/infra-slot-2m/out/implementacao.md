# Implementacao 2m
Copia scratch propria da 2l (base fechada nao editada; hashes conferidos
na etapa 01_fontes). Achados provados na copia 2l antes do patch:
dono_id=None (default) virava GO com todos sem-render (fail-open por
omissao); eco cru de dono_id/janela_s quebrava o registro JSON da
decisao (object nao serializa, int gigante estoura limite de digitos);
front_id desconhecido gigante ecoado inteiro e roster/acks/excecoes
sem teto (flood 200000 rejeitados); chaves extras/capaz_render errado
ignorados (parser differential); excecao p/ frente fora do roster
ignorada. Correcoes em ack_gate.py: dono obrigatorio no roster com
ack-gate (None = dono_nao_nomeado NO-GO); retorno JSON-seguro e
limitado (eco so canonico/validado, placeholder p/ desconhecido
nao-canonico); tetos roster<=512 acks<=4096 excecoes<=512; schema
fechado ack={front_id,texto,t_s}, roster subset {front_id,capaz_render}
capaz bool exato/None; excecao fora do roster = NO-GO.
auditoria_capacidade.py e ensaio_ack.py identicos a 2l (comparavel);
auditoria com deriva_vs_2l. testes_ack.py +6 (70), ensaio_deriva.py
+8 casos quorum (74 total), estresse invariante dono_ok obrigatorio +
json.dumps da decisao. Biblioteca checkpoint unica via PYTHONPATH.
Prioridades Lucas registradas (nao executadas aqui): perna/bracos/maos/
rosto, circulo preto identificado; H16 perfeito estacionado, bico
novo rejeitado (voltar ao anterior), commits pequenos/frequentes
verificados sem commit feio — esta frente nao commita.
