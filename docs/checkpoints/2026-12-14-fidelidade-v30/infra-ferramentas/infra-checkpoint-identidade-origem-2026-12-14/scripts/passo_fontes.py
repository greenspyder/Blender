#!/usr/bin/env python3
"""Etapa 01: confere originais fechados 1f/1b/1e por sha256 integral.
Hash nao confere = parar (exit != 0), nao seguir com fonte divergente.
Somente leitura fora desta frente; nenhuma frente viva tocada."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
R = BASE.parent
F = R / "infra-checkpoint-kit-v2-adocao-2026-12-14"      # 1f
B = R / "infra-checkpoint-integracao-2026-12-14"          # 1b pacote
E = R / "infra-checkpoint-brief-schema-2026-12-14"        # 1e gerador v2
BIB = R / "infra-checkpoint-frentes-2026-12-14"           # biblioteca-origem
ESPERADO = {
 "1f/RELATORIO.md": (F/"RELATORIO.md",
  "2259a4af7274c0bdc4294e901ef8d0147ca06da2216e681f6c17975dee25d5ba"),
 "1f/BRIEF_DECISAO_DESTINO_ATUALIZADO.md": (F/"BRIEF_DECISAO_DESTINO_ATUALIZADO.md",
  "00c5d243c2bc1d48e701d6b40b214b1808a0d96f46571ff2d6566ed1c678722f"),
 "1f/RECEITA_ADOCAO_KIT_V2.md": (F/"RECEITA_ADOCAO_KIT_V2.md",
  "b803980949cca3a0d5d2d52ecf04a0053f0c2e61b1a3d6df7e40d1d2eadda0b3"),
 "1f/resultados/ensaio_origem.json": (F/"resultados/ensaio_origem.json",
  "0f49eef45d90eeb022dca646bb634e2574d79af736bcbf26b104adf44648e177"),
 "1e/scripts/gerar_frente.py": (E/"scripts/gerar_frente.py",
  "d69fd9ac061ff39bee8d8fc80c73264dbf339414f859ed83753ed25ef00084cf"),
 "biblioteca/checkpoint_frentes/ckpt.py": (BIB/"checkpoint_frentes/ckpt.py",
  "6b59a953b8b4ab4acb5661ee4f550223ab7d2860c530fcd29e21687833b51726"),
 "biblioteca/front.json": (BIB/"front.json",
  "58723edc33068db668cedac3d5e824cbe64ed88a69602d0da64d93c2ea8cc4dd"),
 "1b/pacote/tools/checkpoint_frentes/ckpt.py":
  (B/"pacote/tools/checkpoint_frentes/ckpt.py",
  "6b59a953b8b4ab4acb5661ee4f550223ab7d2860c530fcd29e21687833b51726"),
}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def manifesto(base, rotulo, fontes, erros, prefixo=None):
    man = json.loads((base/"MANIFESTO.json").read_text())["arquivos"]
    itens = {k: v for k, v in man.items()
             if prefixo is None or k.startswith(prefixo)}
    conf = {rel: sha(base/rel) == h for rel, h in sorted(itens.items())}
    fontes[rotulo] = {"arquivos": len(itens), "conferem": sum(conf.values()),
                      "divergentes": [k for k, v in conf.items() if not v]}
    if fontes[rotulo]["divergentes"]: erros.append(rotulo)
def main():
    fontes, erros = {}, []
    for nome, (p, esp) in ESPERADO.items():
        h = sha(p); fontes[nome] = {"sha256": h, "esperado": esp, "confere": h == esp}
        if h != esp: erros.append(nome)
    manifesto(F, "1f/MANIFESTO.json", fontes, erros)                 # 15/15
    manifesto(B, "1b/MANIFESTO.json:pacote/", fontes, erros, "pacote/")
    pacote = sorted(p for p in (B/"pacote/tools").rglob("*") if p.is_file())
    fontes["1b/pacote/tools"] = {
        "arquivos": len(pacote),
        "bytes": sum(p.stat().st_size for p in pacote),
        "tem_BRIEF_ou_front_em_tools": any(
            (B/"pacote/tools"/n).exists() for n in ("BRIEF.json", "front.json")),
        "tem_ORIGEM_no_pacote": (B/"pacote/tools/checkpoint_frentes/ORIGEM.json").exists()}
    fontes["BRIEF.json"] = {"sha256": sha(BASE/"BRIEF.json")}
    (BASE/"out").mkdir(exist_ok=True)
    (BASE/"out/fontes.json").write_text(json.dumps(
        {"fontes": fontes, "ok": not erros}, indent=1, ensure_ascii=False) + "\n")
    print("fontes ok" if not erros else f"DIVERGEM {erros}",
          f"manifesto1f {fontes['1f/MANIFESTO.json']['conferem']}/"
          f"{fontes['1f/MANIFESTO.json']['arquivos']}",
          f"pacote1b {fontes['1b/MANIFESTO.json:pacote/']['conferem']}/"
          f"{fontes['1b/MANIFESTO.json:pacote/']['arquivos']}",
          f"tools {fontes['1b/pacote/tools']['arquivos']} arquivos/"
          f"{fontes['1b/pacote/tools']['bytes']} B")
    return 1 if erros else 0
if __name__ == "__main__":
    raise SystemExit(main())
