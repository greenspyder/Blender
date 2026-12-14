"""Registro de veredito estruturado (docs/FORMATS.md §5). Só stdlib."""
from __future__ import annotations

import json, os, time
from pathlib import Path

SCHEMA = "veredito/1"
STATUS = {"aprovado", "reprovado", "pendente"}


def draft(report: dict) -> dict:
    """Rascunho a partir do relatório do pacote: tudo 'pendente' + sugestão automática."""
    views = {}
    for key, e in report["pares"].items():
        variant, view = e["variante"], e["vista"]
        vis = [d for d in e.get("discrepancies", []) if d["visibilidade"] == "visivel"]
        sug = ("sem_referencia" if e.get("sem_referencia")
               else "reprovar" if any(d["severidade_rotulo"] in ("alta", "media") for d in vis)
               else "revisar" if vis else "aprovar")
        views.setdefault(view, {})[variant] = {
            "status": "pendente", "sugestao_auto": sug,
            "discrepancias": [d["nome"] for d in vis], "imagem_sha256": e["imagem_sha256"],
            "referencia_sha256": e.get("referencia_sha256"), "notas": ""}
    return {"schema": SCHEMA, "package_id": report["package_id"], "criado_em": time.time(),
            "autor": "pendente", "comparador": report["comparador"], "vistas": views, "proxima_acao": ""}


def validate(v: dict) -> None:
    assert v.get("schema") == SCHEMA, "schema"
    for k in ("package_id", "vistas", "proxima_acao", "autor", "comparador"):
        assert k in v, f"falta {k}"
    for view, per in v["vistas"].items():
        for variant, e in per.items():
            assert e["status"] in STATUS, f"{view}/{variant}: status inválido {e['status']}"
            assert isinstance(e["discrepancias"], list)
            assert len(e["imagem_sha256"]) == 64
            if e["status"] == "reprovado":
                assert e["discrepancias"] or e["notas"], f"{view}/{variant}: reprovado sem motivo"
    if any(e["status"] == "reprovado" for per in v["vistas"].values() for e in per.values()):
        assert v["proxima_acao"], "reprovação exige próxima ação"


def save(path, v: dict) -> None:
    validate(v)
    path = Path(path); tmp = path.with_name(f".{path.name}.tmp{os.getpid()}")
    tmp.write_text(json.dumps(v, indent=1, ensure_ascii=False)); os.replace(tmp, path)


def load(path) -> dict:
    v = json.loads(Path(path).read_text()); validate(v); return v


def to_review(prev: dict | None, report: dict) -> list[tuple[str, str, str]]:
    """O que a próxima frente precisa olhar: (variante, vista, motivo). Vista aprovada cujas
    imagem e referência têm o mesmo hash é herdada sem reauditar."""
    out = []
    for e in report["pares"].values():
        variant, view = e["variante"], e["vista"]
        old = (prev or {}).get("vistas", {}).get(view, {}).get(variant)
        if old is None:
            out.append((variant, view, "sem veredito anterior"))
        elif old["imagem_sha256"] != e["imagem_sha256"] or old.get("referencia_sha256") != e.get("referencia_sha256"):
            out.append((variant, view, "imagem mudou desde o veredito"))
        elif old["status"] != "aprovado":
            out.append((variant, view, f"veredito anterior: {old['status']}"))
    return out
