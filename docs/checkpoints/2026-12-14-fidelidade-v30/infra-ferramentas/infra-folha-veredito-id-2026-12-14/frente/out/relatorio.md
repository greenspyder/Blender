# Pacote infra3-demo-sintetica

sem equivalente direto no V30 (declarado): demonstra folha/veredito/ID; uso real exige V30 lado a lado na mesma pose/enquadramento

Olhe primeiro onde o comparador apontou (severidade). Rótulo só vale com passe de ID.

| # | par | disc. | tipo | região | severidade | peak max_local | bbox |
|---|-----|-------|------|--------|------------|----------------|------|
| 1 | antes/frente | D1 | massa_maior | coxa_D | alta (0.461) | 0.461 | [73, 293, 92, 387] |
| 2 | antes/frente | D2 | massa_maior | coxa_D | media (0.134) | 0.134 | [105, 298, 123, 385] |
| 3 | depois/frente | D1 | vinco | coxa_D | baixa (0.041) | 0.041 | [115, 360, 116, 363] |

**Sem equivalente direto na referência (não comparados):** antes/costas, depois/costas

## Avanço/regressão entre variantes
- frente: {"novas_em_depois": [], "resolvidas_desde_antes": ["D1"], "max_local_antes": 0.46080886795214243, "max_local_depois": 0.041363650453476834}
