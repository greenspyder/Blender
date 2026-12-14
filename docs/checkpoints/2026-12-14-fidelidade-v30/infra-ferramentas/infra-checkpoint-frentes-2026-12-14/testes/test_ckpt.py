#!/usr/bin/env python3
"""Testes unitários do checkpoint por frente (stdlib unittest).

Rodar: python3 -m unittest discover -s testes -v   (da raiz da frente)
"""
import fcntl
import hashlib
import json
import os
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from checkpoint_frentes import ckpt  # noqa: E402


def spec_base():
    return {"front_id": "frente-teste", "params": {"k": 1}, "steps": [
        {"name": "01_a", "fn": "faz_a", "version": 1,
         "inputs": ["entrada.txt"], "outputs": ["out/a.txt"]},
        {"name": "02_b", "fn": "faz_b", "version": 1,
         "inputs": ["out/a.txt"], "outputs": ["out/b.txt"]},
        {"name": "03_olhar", "fn": "manual", "version": 1,
         "params": {"instrucao": "olhar"}, "inputs": ["out/b.txt"],
         "outputs": ["out/julgamento.md"]}]}


def registro(contador):
    def faz_a(ctx):
        contador.append("01_a")
        ctx.write("out/a.txt", b"A:" + ctx.path("entrada.txt").read_bytes())
    def faz_b(ctx):
        contador.append("02_b")
        ctx.write("out/b.txt", b"B:" + ctx.path("out/a.txt").read_bytes())
    return {"faz_a": faz_a, "faz_b": faz_b}


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.d = Path(self.tmp.name) / "frente"
        self.d.mkdir()
        (self.d / "entrada.txt").write_bytes(b"base")
        ckpt.create_front(self.d, spec_base())
        self.contador = []
        self.reg = registro(self.contador)

    def tearDown(self):
        self.tmp.cleanup()

    def concluir(self):
        r = ckpt.run_front(self.d, self.reg)
        self.assertEqual(r["status"], "aguardando_manual")
        (self.d / "out/julgamento.md").write_text("ok\n")
        r = ckpt.mark_step(self.d, "03_olhar", "olhei")
        self.assertEqual(r["status"], "concluida")
        return r


class TestFluxo(Base):
    def test_manual_para_e_mark_fecha(self):
        self.concluir()
        self.assertEqual(self.contador, ["01_a", "02_b"])
        self.assertTrue((self.d / "DONE").exists())
        self.assertEqual((self.d / "out/b.txt").read_bytes(), b"B:A:base")
        st = ckpt.plan_front(self.d)
        self.assertEqual(st.status, "concluida")
        self.assertTrue(all(i.action == "skip" for i in st.plan))

    def test_retomada_repetida_noop_de_verdade(self):
        self.concluir()
        ck_antes = (self.d / "checkpoint.json").read_bytes()
        mt_antes = (self.d / "checkpoint.json").stat().st_mtime_ns
        self.contador.clear()
        r = ckpt.run_front(self.d, self.reg)
        self.assertEqual(r["status"], "ja_concluida")
        self.assertEqual(r["executed"], [])
        self.assertEqual(self.contador, [])
        self.assertEqual((self.d / "checkpoint.json").read_bytes(), ck_antes)
        self.assertEqual((self.d / "checkpoint.json").stat().st_mtime_ns, mt_antes)

    def test_sem_tmp_residual(self):
        self.concluir()
        self.assertEqual(list(self.d.rglob(".*.tmp*")), [])


class TestCorrupcao(Base):
    def test_saida_corrompida_apos_done_refaz_so_ela(self):
        """Correção nº 1 sobre o original: DONE não é confiado às cegas."""
        self.concluir()
        (self.d / "out/b.txt").write_bytes(b"XX-corrompido")
        st = ckpt.plan_front(self.d)
        self.assertEqual(st.status, "orfa")
        self.contador.clear()
        r = ckpt.run_front(self.d, self.reg)
        # 02_b refaz e reproduz o mesmo conteúdo; 03 manual volta a conferir
        self.assertEqual(r["executed"], ["02_b"])
        self.assertEqual(r["status"], "concluida")
        self.assertEqual((self.d / "out/b.txt").read_bytes(), b"B:A:base")

    def test_saida_ausente_e_truncada(self):
        self.concluir()
        (self.d / "out/a.txt").unlink()
        (self.d / "out/julgamento.md").write_text("o")  # truncado
        self.contador.clear()
        r = ckpt.run_front(self.d, self.reg)
        self.assertEqual(r["executed"], ["01_a"])  # b idêntico => pula
        self.assertEqual(r["status"], "aguardando_manual")
        self.assertEqual(r["aguardando"], "03_olhar")

    def test_checkpoint_corrompido_quarentena_e_refaz(self):
        self.concluir()
        (self.d / "checkpoint.json").write_text("{quebrado")
        st = ckpt.plan_front(self.d)
        self.assertEqual(st.status, "corrompida")
        self.contador.clear()
        r = ckpt.run_front(self.d, self.reg)
        self.assertEqual(r["executed"], ["01_a", "02_b"])
        self.assertEqual(len(list(self.d.glob("checkpoint.corrompido-*.json"))), 1)

    def test_done_adulterado_ignorado(self):
        self.concluir()
        (self.d / "DONE").write_text("0" * 64 + "\n")
        self.assertEqual(ckpt.plan_front(self.d).status, "orfa")
        r = ckpt.run_front(self.d, self.reg)
        self.assertEqual(r["executed"], [])  # saídas conferem; só refecha
        self.assertEqual(r["status"], "concluida")

    def test_entrada_mudou_refaz_cadeia(self):
        self.concluir()
        (self.d / "entrada.txt").write_bytes(b"outra")
        self.contador.clear()
        r = ckpt.run_front(self.d, self.reg)
        self.assertEqual(r["executed"], ["01_a", "02_b"])
        self.assertEqual(r["aguardando"], "03_olhar")  # julgamento velho não vale
        self.assertEqual((self.d / "out/b.txt").read_bytes(), b"B:A:outra")

    def test_versao_subiu_refaz(self):
        self.concluir()
        spec = json.loads((self.d / "front.json").read_text())
        spec["steps"][1]["version"] = 2
        (self.d / "front.json").write_text(json.dumps(spec))
        self.contador.clear()
        r = ckpt.run_front(self.d, self.reg)
        self.assertEqual(r["executed"], ["02_b"])


class TestConcorrenciaEscan(Base):
    def test_flock_em_uso(self):
        f = open(self.d / ".lock", "a+")
        fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
        try:
            r = ckpt.run_front(self.d, self.reg)
            self.assertEqual(r["status"], "em_uso")
            self.assertEqual(self.contador, [])
            r = ckpt.mark_step(self.d, "03_olhar")
            self.assertEqual(r["status"], "em_uso")
        finally:
            fcntl.flock(f, fcntl.LOCK_UN)
            f.close()

    def test_scan_somente_leitura(self):
        """Correção nº 2: scan não apaga .tmp de frente viva nem escreve."""
        tmp_vivo = self.d / ".checkpoint.json.tmp999"
        tmp_vivo.write_text("escrita em andamento")
        antes = sorted(p.name for p in self.d.iterdir())
        states = ckpt.scan(self.tmp.name)
        self.assertEqual([s.front_id for s in states], ["frente-teste"])
        self.assertTrue(tmp_vivo.exists())
        self.assertEqual(sorted(p.name for p in self.d.iterdir()), antes)

    def test_scan_ordem_deterministica_e_erro_isolado(self):
        for nome in ("zeta", "alfa"):
            d = Path(self.tmp.name) / nome
            d.mkdir()
            s = spec_base(); s["front_id"] = nome
            ckpt.create_front(d, s)
        quebrada = Path(self.tmp.name) / "quebrada"
        quebrada.mkdir()
        (quebrada / "front.json").write_text("{ops")
        states = ckpt.scan(self.tmp.name)
        self.assertEqual([s.front_id for s in states],
                         ["alfa", "frente-teste", "quebrada", "zeta"])
        self.assertEqual(states[2].status, "erro")


class TestCmdEMark(Base):
    def test_cmd_com_placeholders(self):
        d = Path(self.tmp.name) / "cmd"
        d.mkdir()
        (d / "faz.py").write_text(
            "import pathlib,sys\n"
            "pathlib.Path(sys.argv[1],'out.txt').write_text('feito')\n")
        ckpt.create_front(d, {"front_id": "cmd", "params": {}, "steps": [
            {"name": "01", "fn": "cmd", "version": 1,
             "params": {"argv": ["{python}", "faz.py", "{front}"]},
             "inputs": ["faz.py"], "outputs": ["out.txt"]}]})
        r = ckpt.run_front(d)
        self.assertEqual(r["status"], "concluida")
        self.assertEqual((d / "out.txt").read_text(), "feito")

    def test_cmd_falha_checkpoint_aponta_etapa_sem_registro(self):
        d = Path(self.tmp.name) / "falha"
        d.mkdir()
        ckpt.create_front(d, {"front_id": "falha", "params": {}, "steps": [
            {"name": "01", "fn": "cmd", "version": 1,
             "params": {"argv": ["{python}", "-c", "raise SystemExit(7)"]},
             "inputs": [], "outputs": ["out.txt"]}]})
        with self.assertRaises(ckpt.StepError):
            ckpt.run_front(d)
        ck, err = ckpt.load_ckpt(d)
        self.assertIsNone(err)
        self.assertEqual(ck["current_step"], "01")
        self.assertNotIn("01", ck["completed"])
        self.assertFalse((d / "DONE").exists())

    def test_mark_recusa_etapa_automatica_e_sem_saida(self):
        with self.assertRaises(ckpt.SpecError):
            ckpt.mark_step(self.d, "01_a")
        with self.assertRaises(ckpt.StepError):
            ckpt.mark_step(self.d, "03_olhar")  # julgamento.md não existe ainda
        with self.assertRaises(ckpt.SpecError):
            ckpt.mark_step(self.d, "99_nada")


class TestSpec(Base):
    def test_create_repetido_igual_noop_diferente_erro(self):
        ckpt.create_front(self.d, spec_base())  # igual: ok
        s = spec_base(); s["params"] = {"k": 2}
        with self.assertRaises(ckpt.SpecError):
            ckpt.create_front(self.d, s)

    def test_validacoes(self):
        casos = []
        s = spec_base(); s["steps"][0]["outputs"] = ["../fora.txt"]; casos.append(s)
        s = spec_base(); s["steps"][0]["outputs"] = ["/abs.txt"]; casos.append(s)
        s = spec_base(); s["steps"][0]["outputs"] = ["checkpoint.json"]; casos.append(s)
        s = spec_base(); s["steps"][1]["outputs"] = ["out/a.txt"]; casos.append(s)
        s = spec_base(); s["steps"][1]["name"] = "01_a"; casos.append(s)
        s = spec_base(); s["steps"][0]["outputs"] = []; casos.append(s)
        s = spec_base(); s["steps"][0] = {"name": "01_a", "fn": "cmd",
                                          "inputs": [], "outputs": ["x"]}; casos.append(s)
        for s in casos:
            with self.assertRaises(ckpt.SpecError):
                ckpt.validate_spec(s)
        with self.assertRaisesRegex(ckpt.SpecError, "BRIEF"):
            ckpt.validate_spec({"frente": "x", "objetivo": "brief, não spec"})

    def test_fn_fora_do_registro_erro_antes_de_tocar_estado(self):
        with self.assertRaises(ckpt.SpecError):
            ckpt.run_front(self.d, {})
        self.assertFalse((self.d / "checkpoint.json").exists())

    def test_hash_em_blocos_confere(self):
        p = self.d / "grande.bin"
        dados = os.urandom(3 * 1024 * 1024 + 17)
        p.write_bytes(dados)
        self.assertEqual(ckpt.sha256_file(p), hashlib.sha256(dados).hexdigest())
        self.assertIsNone(ckpt.sha256_file(self.d / "nao-existe"))


if __name__ == "__main__":
    unittest.main(verbosity=2)
