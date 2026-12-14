# Implementacao 2k
Copia scratch propria da 2j endurecida: identidade canonica de front_id
(^[a-z0-9]+(-[a-z0-9]+)*$, <=128) em roster/ack/dono/excecoes e
fail-closed total — unhashable, janela texto e int gigante quebravam a
2j (TypeError/OverflowError); front_id com espaco/newline/maiuscula/
unicode virava GO. Agora tudo = NO-GO sem excecao, nunca normalizado.
Auditoria mesma classificacao da 2j + deriva_vs_2j. Ensaio deriva
parser/quorum/identidade/rollback. Biblioteca checkpoint unica.
