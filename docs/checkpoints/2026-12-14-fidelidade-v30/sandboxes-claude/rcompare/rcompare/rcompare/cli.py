"""CLI: python -m rcompare {pair,seq} ...  — exit 0 = PASS, 1 = FAIL, 2 = erro de uso/entrada."""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

from .core import load_config, compare_pair, compare_sequence
from .report import write_pair_report, write_sequence_report


def _regions_from_args(rects, masks):
    out = {}
    for r in rects or []:
        name, _, vals = r.partition("=")
        out[name] = {"rect": [float(v) for v in vals.split(",")]}
    for m in masks or []:
        name, _, path = m.partition("=")
        out[name] = {"mask": str(Path(path).resolve())}
    return out


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="rcompare", description="Comparação perceptual de renders por região")
    sub = ap.add_subparsers(dest="cmd", required=True)
    for name, hlp in (("pair", "compara duas imagens"), ("seq", "compara duas pastas de frames pareados por nome")):
        p = sub.add_parser(name, help=hlp)
        p.add_argument("--ref", required=True, help="imagem/pasta de referência")
        p.add_argument("--cur", required=True, help="imagem/pasta atual")
        p.add_argument("--config", help="arquivo .json ou .toml com regiões e limiares")
        p.add_argument("--out", default="rcompare_out", help="pasta de saída")
        p.add_argument("--region", action="append", metavar="NOME=x,y,w,h", help="retângulo em px (repetível)")
        p.add_argument("--mask", action="append", metavar="NOME=arquivo.png", help="máscara (branco = dentro)")
        if name == "seq":
            p.add_argument("--jobs", type=int, default=0, help="processos (0 = nº de CPUs)")
    a = ap.parse_args(argv)
    try:
        cfg, digest, base = load_config(a.config, _regions_from_args(a.region, a.mask))
        out = Path(a.out)
        if a.cmd == "pair":
            res = compare_pair(a.ref, a.cur, cfg, base, keep_maps=True)
            write_pair_report(res, out, cfg, digest)
        else:
            res = compare_sequence(a.ref, a.cur, cfg, base, a.jobs)
            write_sequence_report(res, out, cfg, digest, base)
    except (FileNotFoundError, ValueError, KeyError) as e:
        print(f"rcompare: erro: {e}", file=sys.stderr)
        return 2
    except Exception as e:  # falha interna nunca pode parecer FAIL (1) nem PASS (0)
        import traceback
        traceback.print_exc()
        print(f"rcompare: erro interno: {e}", file=sys.stderr)
        return 2
    verdict = "PASS" if res["pass"] else "FAIL"
    bad = [n for n, r in res["regions"].items() if not r["pass"]]
    if not res["silhouette"]["pass"]:
        bad.append("silhueta")
    print(f"rcompare: {verdict}" + (f" (reprovado: {', '.join(bad)})" if bad else "") + f" — relatório em {out / 'report.md'}")
    return 0 if res["pass"] else 1


if __name__ == "__main__":
    sys.exit(main())
