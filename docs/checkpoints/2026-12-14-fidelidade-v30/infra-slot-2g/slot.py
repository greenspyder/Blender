#!/usr/bin/env python3
"""Slot exclusivo coordenado (infra 2d) — lease + TTL + heartbeat + fencing.

Núcleo puro e determinístico: relógio injetado (`now`, segundos monotônicos),
sem I/O, sem matar processo algum. O mesmo núcleo roda na simulação
(simulacao.py/testes) e, via SlotStore (flock + escrita atômica), no uso real
pelo coordenador. Auditoria /proc é somente leitura.

Estados: livre -> reservado -> drenando -> exclusivo -> livre
                              \\-> expirado -> livre   (TTL/heartbeat/dono morto)
Preempção segura SÓ antes de `exclusivo` (antes de iniciar a medição).
Critério de entrada em exclusivo INTACTO: 0 Godot estrangeiro E load1 < 2
em 2 checagens consecutivas. Sem isso, nunca exclusivo — aborta por timeout
de drenagem e libera o cordão; ninguém é morto, corpo não para indefinidamente.
"""
from __future__ import annotations
import copy, fcntl, json, os, tempfile
from dataclasses import dataclass, field, asdict
from pathlib import Path

# Prioridades-base (Lucas): humano > corpo > infra-medição.
PRIO = {"humano": 100, "corpo": 80, "infra": 60}
CFG = dict(
    lease_ttl_s=20.0,        # LeaseDuration: sem heartbeat por isto => expirado
    renew_deadline_s=12.0,   # dono se auto-fenceia se não renovar até aqui
    heartbeat_s=5.0,         # RetryPeriod-ish: heartbeat a cada 5 s (< TTL/3≈6,7)
    drain_max_s=180.0,       # drenagem cooperativa máxima; depois aborta slot
    wait_max_s=600.0,        # espera máxima na fila; depois desiste (sem travar)
    slot_max_s=300.0,        # teto duro do exclusivo (medição curta)
    aging_per_s=1/60.0,      # +1 de prioridade efetiva por 60 s de espera
    aging_cap=30.0,          # infra 60+30=90 < humano 100: nunca passa Lucas
    load_max=2.0,            # critério intacto: load1 < 2 ...
    load_checks=2,           # ... em 2 checagens consecutivas
    load_check_gap_s=10.0,   # checagens espaçadas (não 2 leituras do mesmo instante)
)
assert CFG["heartbeat_s"] < CFG["renew_deadline_s"] < CFG["lease_ttl_s"]

@dataclass
class Pedido:
    front_id: str; classe: str; proposito: str; enfileirado_em: float
    duracao_est_s: float = 180.0; boost: float = 0.0
    def prio_efetiva(self, now, cfg=CFG):
        base = PRIO[self.classe]
        if self.classe == "humano":
            return float(base)
        envelhecido = min(cfg["aging_cap"], (now - self.enfileirado_em) * cfg["aging_per_s"])
        return min(95.0, base + envelhecido + self.boost)  # teto 95 < humano

@dataclass
class Slot:
    estado: str = "livre"            # livre|reservado|drenando|exclusivo|expirado
    dono: str | None = None
    classe: str | None = None
    proposito: str | None = None
    token: int = 0                   # fencing token monotônico, nunca reusado
    maior_token_visto: int = 0       # recurso protegido rejeita token < este
    concedido_em: float | None = None
    ultimo_heartbeat: float | None = None
    drenando_desde: float | None = None
    exclusivo_desde: float | None = None
    dono_pid: int | None = None
    dono_pid_starttime: int | None = None
    godot_do_dono: list = field(default_factory=list)   # [[pid,starttime],...]
    load_ok_consecutivos: int = 0
    ultimo_load_ok_em: float | None = None
    fila: list = field(default_factory=list)            # list[Pedido]
    eventos: list = field(default_factory=list)         # auditoria (dicts, teto 200)
    eventos_total: int = 0
    cfg: dict = field(default_factory=lambda: dict(CFG))

    # ---------- util ----------
    def _ev(self, now, tipo, **kw):
        self.eventos.append({"t": now, "tipo": tipo, "estado": self.estado,
                             "dono": self.dono, "token": self.token, **kw})
        self.eventos_total += 1
        if len(self.eventos) > 200: del self.eventos[:-200]  # rotacao: estado nao incha
    def _ordenar_fila(self, now):
        self.fila.sort(key=lambda p: (-p.prio_efetiva(now, self.cfg), p.enfileirado_em, p.front_id))

    # ---------- pedidos / concessão ----------
    def pedir(self, now, front_id, classe, proposito, duracao_est_s=180.0):
        if classe not in PRIO: raise ValueError(f"classe invalida {classe}")
        if duracao_est_s > self.cfg["slot_max_s"]:
            return {"ok": False, "motivo": "duracao_acima_do_teto_do_slot",
                    "teto_s": self.cfg["slot_max_s"]}
        if self.dono == front_id and self.estado in ("reservado","drenando","exclusivo"):
            return {"ok": True, "estado": self.estado, "token": self.token, "ja_dono": True}
        if any(p.front_id == front_id for p in self.fila):
            return {"ok": True, "estado": "fila", "ja_na_fila": True}
        p = Pedido(front_id, classe, proposito, now, duracao_est_s)
        # Preempção segura: só antes de iniciar (reservado/drenando, não exclusivo)
        # e só por prioridade efetiva estritamente maior (humano/corpo > infra).
        if self.estado in ("reservado", "drenando") and self.dono != front_id:
            dono_prio = PRIO[self.classe]
            if p.prio_efetiva(now, self.cfg) > dono_prio:
                vitima = Pedido(self.dono, self.classe, self.proposito, now,
                                boost=5.0)  # compensação: volta à frente da fila
                self._ev(now, "preempcao_antes_de_iniciar", vitima=self.dono,
                         por=front_id)
                self._limpar_dono()
                self.fila.append(vitima)
                self.fila.append(p)
                self._conceder_proximo(now)
                return {"ok": True, "estado": self.estado, "dono": self.dono,
                        "token": self.token, "preemptou": vitima.front_id}
        self.fila.append(p)
        if self.estado == "livre":
            self._conceder_proximo(now)
        self._ordenar_fila(now)
        if self.dono == front_id:
            return {"ok": True, "estado": self.estado, "token": self.token}
        pos = [q.front_id for q in self.fila].index(front_id) + 1
        return {"ok": True, "estado": "fila", "posicao": pos,
                "prio_efetiva": p.prio_efetiva(now, self.cfg)}

    def _conceder_proximo(self, now):
        if self.estado != "livre" or not self.fila: return False
        self._ordenar_fila(now)
        p = self.fila.pop(0)
        self.token += 1                       # fencing: sempre cresce
        self.maior_token_visto = max(self.maior_token_visto, self.token)
        self.estado, self.dono, self.classe, self.proposito = \
            "reservado", p.front_id, p.classe, p.proposito
        self.concedido_em = self.ultimo_heartbeat = now
        self.drenando_desde = self.exclusivo_desde = None
        self.load_ok_consecutivos = 0; self.ultimo_load_ok_em = None
        self.godot_do_dono = []
        self._ev(now, "concedido", espera_s=now - p.enfileirado_em)
        return True

    def _limpar_dono(self):
        self.estado = "livre"; self.dono = self.classe = self.proposito = None
        self.concedido_em = self.ultimo_heartbeat = None
        self.drenando_desde = self.exclusivo_desde = None
        self.dono_pid = self.dono_pid_starttime = None
        self.godot_do_dono = []; self.load_ok_consecutivos = 0
        self.ultimo_load_ok_em = None

    def _token_valido(self, front_id, token):
        return (self.dono == front_id and token == self.token
                and token >= self.maior_token_visto
                and self.estado in ("reservado", "drenando", "exclusivo"))

    # ---------- ciclo de vida do dono ----------
    def heartbeat(self, now, front_id, token, pid=None, pid_starttime=None):
        if not self._token_valido(front_id, token):
            self._ev(now, "heartbeat_rejeitado_token_velho", front_id=front_id, token_dado=token)
            return {"ok": False, "motivo": "token_velho_ou_nao_dono"}
        if now - self.ultimo_heartbeat > self.cfg["lease_ttl_s"]:
            self._expirar(now, "heartbeat_apos_ttl"); return {"ok": False, "motivo": "expirado"}
        self.ultimo_heartbeat = now
        if pid is not None: self.dono_pid, self.dono_pid_starttime = pid, pid_starttime
        return {"ok": True, "estado": self.estado,
                "renovar_ate": now + self.cfg["renew_deadline_s"]}

    def iniciar_drenagem(self, now, front_id, token):
        """reservado -> drenando: cordão ligado. Frentes cooperativas terminam
        o render atual e NÃO iniciam Godot novo (ver pode_iniciar_godot)."""
        if not self._token_valido(front_id, token) or self.estado != "reservado":
            return {"ok": False, "motivo": "token_velho_ou_estado"}
        self.estado = "drenando"; self.drenando_desde = now
        self._ev(now, "drenagem_iniciada_cordao_ligado",
                 drain_max_s=self.cfg["drain_max_s"])
        return {"ok": True, "estado": self.estado,
                "drenar_ate": now + self.cfg["drain_max_s"]}

    def pode_iniciar_godot(self, now, front_id):
        """Gate cooperativo consultado ANTES de spawnar Godot (yield point)."""
        if self.estado in ("drenando", "exclusivo") and front_id != self.dono:
            return {"pode": False, "motivo": f"slot_{self.estado}_de_{self.dono}",
                    "token": self.token}
        return {"pode": True}

    def registrar_godot_do_dono(self, now, front_id, token, pid, starttime):
        if not self._token_valido(front_id, token) or self.estado != "exclusivo":
            return {"ok": False, "motivo": "so_dono_em_exclusivo_registra"}
        self.godot_do_dono.append([pid, starttime]); return {"ok": True}

    def tentar_exclusivo(self, now, front_id, token, godot_estrangeiros, load1):
        """drenando -> exclusivo só com critério integral. Auditoria vem de
        /proc (auditar_proc) no uso real; na simulação, do cenário."""
        if not self._token_valido(front_id, token) or self.estado != "drenando":
            return {"ok": False, "motivo": "token_velho_ou_estado"}
        if godot_estrangeiros > 0:
            self.load_ok_consecutivos = 0
            self._ev(now, "exclusivo_negado_estrangeiro", n=godot_estrangeiros)
            return {"ok": False, "motivo": "godot_estrangeiro", "n": godot_estrangeiros}
        if load1 >= self.cfg["load_max"]:
            self.load_ok_consecutivos = 0; self.ultimo_load_ok_em = None
            self._ev(now, "exclusivo_negado_load", load1=load1)
            return {"ok": False, "motivo": "load_alto", "load1": load1}
        if (self.ultimo_load_ok_em is not None
                and now - self.ultimo_load_ok_em < self.cfg["load_check_gap_s"]):
            return {"ok": False, "motivo": "aguardar_gap_entre_checagens",
                    "faltam_s": self.cfg["load_check_gap_s"] - (now - self.ultimo_load_ok_em)}
        self.load_ok_consecutivos += 1; self.ultimo_load_ok_em = now
        if self.load_ok_consecutivos < self.cfg["load_checks"]:
            return {"ok": False, "motivo": "falta_segunda_checagem",
                    "ok_consecutivos": self.load_ok_consecutivos}
        self.estado = "exclusivo"; self.exclusivo_desde = now
        self._ev(now, "exclusivo_concedido", load1=load1,
                 drenagem_s=now - self.drenando_desde)
        return {"ok": True, "estado": "exclusivo", "token": self.token,
                "liberar_ate": now + self.cfg["slot_max_s"]}

    def autorizar_medicao(self, now, front_id, token):
        """Fencing no recurso: medir_partida só roda com token corrente.
        Dono pausado que acorda com token velho é rejeitado aqui."""
        ok = (self._token_valido(front_id, token) and self.estado == "exclusivo"
              and now - self.exclusivo_desde <= self.cfg["slot_max_s"])
        if not ok: self._ev(now, "medicao_rejeitada_fencing", front_id=front_id,
                            token_dado=token)
        return {"ok": ok, "motivo": None if ok else "fencing_ou_nao_exclusivo"}

    def liberar(self, now, front_id, token, motivo="concluido"):
        if not self._token_valido(front_id, token):
            return {"ok": False, "motivo": "token_velho_ou_nao_dono"}
        self._ev(now, "liberado", motivo=motivo,
                 exclusivo_s=(now - self.exclusivo_desde) if self.exclusivo_desde else None)
        self._limpar_dono(); self._conceder_proximo(now)
        return {"ok": True, "estado": self.estado, "dono": self.dono}

    def cancelar(self, now, front_id):
        antes = len(self.fila)
        self.fila = [p for p in self.fila if p.front_id != front_id]
        if self.dono == front_id and self.estado in ("reservado", "drenando"):
            self._ev(now, "cancelado_antes_de_iniciar"); self._limpar_dono()
            self._conceder_proximo(now); return {"ok": True, "era_dono": True}
        return {"ok": len(self.fila) < antes, "era_dono": False}

    # ---------- expiração / tick ----------
    def _expirar(self, now, motivo):
        self.estado = "expirado"; self._ev(now, "expirado", motivo=motivo)
        self._limpar_dono(); self._conceder_proximo(now)

    def tick(self, now, dono_vivo=True):
        """Avança timeouts. dono_vivo vem de /proc (pid+starttime) no uso real."""
        acoes = []
        # fila: espera máxima — desiste em vez de travar o corpo p/ sempre
        for p in list(self.fila):
            if now - p.enfileirado_em > self.cfg["wait_max_s"]:
                self.fila.remove(p); acoes.append(f"desistiu_espera:{p.front_id}")
                self._ev(now, "desistiu_espera_maxima", front_id=p.front_id)
        if self.dono is not None:
            sem_hb = now - (self.ultimo_heartbeat if self.ultimo_heartbeat is not None else now)
            if not dono_vivo:
                self._expirar(now, "dono_morto"); acoes.append("expirado:dono_morto")
            elif sem_hb > self.cfg["lease_ttl_s"]:
                self._expirar(now, "heartbeat_perdido_ttl"); acoes.append("expirado:ttl")
            elif self.estado == "drenando" and now - self.drenando_desde > self.cfg["drain_max_s"]:
                # Drenagem não fechou (estrangeiro persistente/ignorou cordão):
                # aborta o slot, libera cordão, NINGUÉM é morto.
                self._ev(now, "drenagem_timeout_aborta_slot")
                self._limpar_dono(); self._conceder_proximo(now)
                acoes.append("abortado:drenagem_timeout")
            elif self.estado == "exclusivo" and now - self.exclusivo_desde > self.cfg["slot_max_s"]:
                self._expirar(now, "slot_max_excedido"); acoes.append("expirado:slot_max")
            elif sem_hb > self.cfg["renew_deadline_s"]:
                acoes.append("dono_deve_se_auto_fencear")  # aviso; TTL decide
        elif self.estado == "livre":
            self._conceder_proximo(now)
        return {"estado": self.estado, "dono": self.dono, "token": self.token,
                "acoes": acoes}

    # ---------- persistência / restart ----------
    def para_dict(self):
        d = {k: (list(v) if isinstance(v, list) else dict(v) if isinstance(v, dict) else v)
             for k, v in vars(self).items()}
        d["fila"] = [dict(vars(p)) for p in self.fila]
        d["eventos"] = [dict(e) for e in self.eventos]
        d["godot_do_dono"] = [list(x) for x in self.godot_do_dono]
        return d
    @classmethod
    def de_dict(cls, d):
        d = copy.deepcopy(d); fila = [Pedido(**p) for p in d.pop("fila", [])]
        s = cls(**d); s.fila = fila; return s
    def recuperar_pos_restart(self, now, dono_vivo):
        """Token nunca regride. Lease vencida ou dono morto => expirado->livre.
        Lease viva => retoma estado, exigindo heartbeat imediato (grace=TTL)."""
        self.maior_token_visto = max(self.maior_token_visto, self.token)
        if self.dono is None:
            self.estado = "livre"; self._conceder_proximo(now)
            return {"recuperado": "livre"}
        if not dono_vivo or now - (self.ultimo_heartbeat if self.ultimo_heartbeat is not None else now) > self.cfg["lease_ttl_s"]:
            self._expirar(now, "restart_lease_vencida_ou_dono_morto")
            return {"recuperado": "expirado_para_livre", "token": self.token}
        self._ev(now, "restart_retomado_exige_heartbeat")
        return {"recuperado": self.estado, "token": self.token,
                "heartbeat_ate": self.ultimo_heartbeat + self.cfg["lease_ttl_s"]}

# ---------- uso real: store com flock + escrita atômica ----------
class SlotStore:
    """Arquivo de estado compartilhado. flock(2) é advisory: coordena quem
    coopera; quem ignora não é barrado pelo lock — por isso a auditoria /proc
    + critério 0-estrangeiro é a rede de segurança, não o lock."""
    def __init__(self, diretorio):
        self.dir = Path(diretorio); self.dir.mkdir(parents=True, exist_ok=True)
        self.estado_path = self.dir / "slot_estado.json"
        self.lock_path = self.dir / "slot.lock"
    def transacao(self, fn):
        with open(self.lock_path, "a+") as lf:
            fcntl.flock(lf, fcntl.LOCK_EX)
            slot = (Slot.de_dict(json.loads(self.estado_path.read_text()))
                    if self.estado_path.exists() else Slot())
            resultado = fn(slot)
            fd, tmp = tempfile.mkstemp(dir=self.dir, suffix=".tmp")
            with os.fdopen(fd, "w") as f:
                json.dump(slot.para_dict(), f, ensure_ascii=False, indent=1)
                f.flush(); os.fsync(f.fileno())
            os.replace(tmp, self.estado_path)
            return resultado

# ---------- auditoria /proc (somente leitura, nunca mata) ----------
def auditar_proc(godot_do_dono=(), proc="/proc"):
    """Godot estrangeiro = processo Godot cujo (pid,starttime) não é do dono."""
    dono = {tuple(x) for x in godot_do_dono}; estrangeiros = []
    for entrada in Path(proc).iterdir():
        if not entrada.name.isdigit(): continue
        try:
            cmd = (entrada / "cmdline").read_bytes().split(b"\0")
            stat = (entrada / "stat").read_text().rsplit(") ", 1)[1].split()
            starttime = int(stat[19])  # campo 22 do stat
        except (OSError, IndexError, ValueError):
            continue
        argv0 = cmd[0].decode(errors="replace") if cmd else ""
        if "godot" not in os.path.basename(argv0).lower(): continue
        pid = int(entrada.name)
        if (pid, starttime) not in dono:
            estrangeiros.append({"pid": pid, "starttime": starttime,
                                 "argv0": argv0})
    try: load1 = float(Path(proc, "loadavg").read_text().split()[0])
    except (OSError, IndexError, ValueError): load1 = float("inf")
    return {"godot_estrangeiros": estrangeiros,
            "n_estrangeiros": len(estrangeiros), "load1": load1}

def pid_vivo(pid, starttime, proc="/proc"):
    if pid is None: return False
    try:
        stat = Path(proc, str(pid), "stat").read_text().rsplit(") ", 1)[1].split()
        return int(stat[19]) == starttime
    except (OSError, IndexError, ValueError):
        return False
