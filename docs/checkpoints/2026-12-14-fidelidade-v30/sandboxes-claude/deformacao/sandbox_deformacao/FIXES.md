# Correções locais (mínimas, sem alterar matemática/critérios)
- lib/suite.gd:403 `var has_driver :=` → `var has_driver: bool = ... or bool(vd["helper"])` (inferência de tipo recusada)
- lib/extras.gd:103-109 `var x0/y0/r2 :=` → tipados `float` (inferência de Variant recusada)
