#!/usr/bin/env python3
"""Kit adocao 2e + PATCH 2g rollback/fencing do dono (prototipo offline) — gate cliente para frentes (offline, sem Godot aqui).

Contrato para TODA frente que spawna Godot, apos anuncio do coordenador:
 1. Antes de CADA spawn: consultar pode_iniciar_godot(). Negado => NAO spawnar;
    terminar render atual (yield point), seguir trabalho sem Godot, re-tentar
    com backoff limitado (esperar_gate) ou abortar a etapa de render.
 2. Dono do slot: heartbeat a cada 5s; se nao renovar ate renew_deadline (12s)
    AUTO-FENCEIA (nao inicia medicao/render exclusivo); token velho = parar.
 3. Fencing no efeito: autorizar_medicao() imediatamente antes do efeito
    protegido, dentro da mesma transacao do store quando possivel — checar
    local e pausar depois nao basta (dono pausado/zumbi).
 4. Timeout/abort seguro: toda espera tem teto finito; abortar = cancelar
    (antes de exclusivo) ou liberar (em exclusivo), nunca matar processo
    alheio, nunca segurar cordao alem de drain<=180s + slot<=300s.
 5. Store ilegivel/corrompido: FAIL-CLOSED para spawn novo (pode=False,
    motivo store_ilegivel) com teto de espera; trabalho sem Godot continua.
    Fail-open furaria o cordao justamente quando o estado e desconhecido.
    Excecao documentada: se o coordenador anunciar rollback (arquivo
    ROLLBACK no store dir), gate abre — rollback e decisao explicita, nao erro.
 6. PATCH 2g (achado 2f): ROLLBACK tambem FENCEIA O DONO. autorizar_medicao
    e todo caminho de efeito do dono (pedir/iniciar_drenagem/heartbeat/
    tentar_exclusivo/registrar_godot) consultam ROLLBACK DENTRO da transacao
    do store (flock): presente => auto-fence local permanente p/ este token,
    geracao no store avanca (maior_token_visto=token+1), dono/fila limpos,
    efeito negado. Remover ROLLBACK depois NAO ressuscita token velho
    (fencing monotonico); proximo ciclo concede token maior, nunca reusa.
    liberar/abortar_seguro seguem permitidos (limpeza idempotente).
    Assimetria deliberada: ROLLBACK abre gate dos nao-donos (voltar ao
    comportamento anterior) e fecha o dono (nenhum efeito exclusivo novo).
    Coordenador: acionar_rollback() cria ROLLBACK sob o mesmo flock e avanca
    a geracao na mesma transacao; arquivo cru tambem fenceia na 1a consulta
    do dono, mas so o helper fecha a janela arquivo-sem-geracao.
    Residual TOCTOU: autorizar imediatamente antes do efeito, nunca cachear;
    pausa entre autorizar e o efeito so fecha com efeito dentro da transacao.

Reusa slot.py da 2d SEM copiar/forkar: SLOT_DIR env ou irmao conhecido.
Uso real (frente):  from gate_cliente import GateCliente
  g=GateCliente(store_dir, front_id="minha-frente")
  if not g.pode_iniciar_godot()["pode"]: ... # nao spawna
Dono: g.pedir(...); g.iniciar_drenagem(); loop g.heartbeat(); ...
Relogio injetavel (now_fn) p/ simulacao deterministica; padrao time.monotonic.
"""
from __future__ import annotations
import os, sys, time
from pathlib import Path
_SLOT_DIR=os.environ.get("SLOT_DIR") or str(Path(__file__).resolve().parent)  # copia 2g: slot.py pristine ao lado
if _SLOT_DIR not in sys.path: sys.path.insert(0,_SLOT_DIR)
from slot import SlotStore, CFG  # noqa: E402  (nucleo 2d, biblioteca unica)

def _fencear_slot_por_rollback(slot, now, front_id=None):
    """Dentro da transacao (flock): avanca geracao e limpa dono/fila.
    Token do dono atual fica < maior_token_visto p/ sempre."""
    token_velho = slot.token
    slot.maior_token_visto = max(slot.maior_token_visto, token_velho + 1)
    dono_velho, estado_velho = slot.dono, slot.estado
    slot._ev(now, "rollback_fenceia_dono", dono_velho=dono_velho,
             estado_velho=estado_velho, por=front_id)
    slot.fila = []
    slot._limpar_dono()
    return {"token_velho": token_velho, "dono_velho": dono_velho,
            "estado_velho": estado_velho,
            "maior_token_visto": slot.maior_token_visto}

def acionar_rollback(store_dir, now_fn=time.monotonic):
    """Coordenador: ROLLBACK + avanco de geracao atomicos sob o flock do
    store. Gate dos nao-donos abre; dono (mesmo zumbi) fenceado no store
    antes de qualquer consulta dele. Idempotente."""
    store = SlotStore(store_dir); d = Path(store_dir)
    def fn(s):
        (d / "ROLLBACK").write_text("rollback coordenador\n")
        return _fencear_slot_por_rollback(s, now_fn(), front_id="coordenador")
    try:
        return {"ok": True, **store.transacao(fn)}
    except Exception as e:  # store corrompido: arquivo cru ainda abre gate
        (d / "ROLLBACK").write_text("rollback coordenador (store ilegivel)\n")
        return {"ok": False, "motivo": "store_ilegivel_rollback_cru",
                "erro": type(e).__name__}

class GateCliente:
    def __init__(self, store_dir, front_id, now_fn=time.monotonic, classe="corpo"):
        self.store=SlotStore(store_dir); self.dir=Path(store_dir)
        self.front_id=front_id; self.now=now_fn; self.classe=classe
        self.token=None; self.ultimo_hb_ok=None; self.auto_fenceado=False
        self.fenceado_por_rollback=False
    # ---- PATCH 2g: rollback fenceia o dono ----
    def _rollback_ativo(self):
        return (self.dir/"ROLLBACK").exists()
    def _negar_por_rollback(self, onde):
        self.auto_fenceado=True; self.fenceado_por_rollback=True
        return {"ok":False,"motivo":"rollback_fenceia_dono","onde":onde,
                "auto_fenceado":True}
    def _transacao_dono(self, onde, fn):
        """Consulta ROLLBACK dentro do flock, na mesma transacao do efeito
        no store. Presente => fenceia geracao no store e nega, sem chamar fn."""
        def embrulho(s):
            if self._rollback_ativo():
                info=_fencear_slot_por_rollback(s, self.now(), self.front_id)
                return {"ok":False,"motivo":"rollback_fenceia_dono","onde":onde,**info}
            return fn(s)
        try:
            r=self.store.transacao(embrulho)
        except Exception as e:  # dono fail-closed tambem com store ilegivel
            self.auto_fenceado=True
            return {"ok":False,"motivo":"store_ilegivel_fail_closed",
                    "onde":onde,"erro":type(e).__name__,"auto_fenceado":True}
        if r.get("motivo")=="rollback_fenceia_dono":
            self.auto_fenceado=True; self.fenceado_por_rollback=True
            r={**r,"auto_fenceado":True}
        return r
    # ---- frente comum (nao-dona) ----
    def pode_iniciar_godot(self):
        if (self.dir/"ROLLBACK").exists():
            return {"pode":True,"motivo":"rollback_anunciado_pelo_coordenador"}
        try:
            return self.store.transacao(lambda s: s.pode_iniciar_godot(self.now(), self.front_id))
        except Exception as e:  # corrompido/ilegivel: fail-closed, nao furar cordao
            return {"pode":False,"motivo":"store_ilegivel_fail_closed","erro":type(e).__name__}
    def esperar_gate(self, max_s=600.0, passo_s=5.0, dormir=time.sleep):
        """Espera limitada c/ backoff. Retorna pode/abort; NUNCA espera infinita.
        Em simulacao, dormir avanca o relogio falso."""
        inicio=self.now(); tentativas=0
        while True:
            r=self.pode_iniciar_godot(); tentativas+=1
            if r["pode"]: return {**r,"esperou_s":self.now()-inicio,"tentativas":tentativas}
            if self.now()-inicio>=max_s:
                return {"pode":False,"motivo":"timeout_gate_abort_seguro","esperou_s":self.now()-inicio,
                        "tentativas":tentativas,"ultimo":r}  # aborta render, segue sem Godot
            dormir(min(passo_s, max_s-(self.now()-inicio)))
    # ---- dono do slot ----
    def pedir(self, proposito, duracao_est_s=180.0):
        r=self._transacao_dono("pedir", lambda s: s.pedir(self.now(),self.front_id,self.classe,proposito,duracao_est_s))
        if not r.get("ok"): return r
        if r.get("token") is not None and r.get("estado") in ("reservado","drenando","exclusivo"):
            self.token=r["token"]; self.ultimo_hb_ok=self.now(); self.auto_fenceado=False; self.fenceado_por_rollback=False
        return r
    def iniciar_drenagem(self):
        if self.auto_fenceado or self.token is None: return {"ok":False,"motivo":"auto_fenceado_ou_sem_token"}
        return self._transacao_dono("iniciar_drenagem", lambda s: s.iniciar_drenagem(self.now(),self.front_id,self.token))
    def heartbeat(self, pid=None, pid_starttime=None):
        if self.token is None: return {"ok":False,"motivo":"sem_token"}
        # auto-fence local: passou do renew deadline sem renovar => nao age mais
        if self.ultimo_hb_ok is not None and self.now()-self.ultimo_hb_ok>CFG["renew_deadline_s"]:
            self.auto_fenceado=True
        r=self._transacao_dono("heartbeat", lambda s: s.heartbeat(self.now(),self.front_id,self.token,pid,pid_starttime))
        if r.get("ok") and not self.auto_fenceado: self.ultimo_hb_ok=self.now()
        if not r.get("ok"): self.auto_fenceado=True  # token velho/expirado: parar
        return {**r,"auto_fenceado":self.auto_fenceado}
    def tentar_exclusivo(self, godot_estrangeiros, load1):
        if self.auto_fenceado: return {"ok":False,"motivo":"auto_fenceado"}
        return self._transacao_dono("tentar_exclusivo", lambda s: s.tentar_exclusivo(self.now(),self.front_id,self.token,godot_estrangeiros,load1))
    def autorizar_medicao(self):
        """Fencing no efeito: chamar imediatamente antes, nunca cachear."""
        if self.auto_fenceado or self.token is None: return {"ok":False,"motivo":"auto_fenceado_ou_sem_token"}
        return self._transacao_dono("autorizar_medicao", lambda s: s.autorizar_medicao(self.now(),self.front_id,self.token))
    def registrar_godot(self,pid,starttime):
        return self._transacao_dono("registrar_godot", lambda s: s.registrar_godot_do_dono(self.now(),self.front_id,self.token,pid,starttime))
    def abortar_seguro(self, motivo="abort_cliente"):
        """Idempotente: antes de exclusivo cancela; em exclusivo libera.
        Nunca mata processo; cordao cai e proximo da fila assume."""
        try:
            r=self.store.transacao(lambda s: s.liberar(self.now(),self.front_id,self.token,motivo)
                                   if s.dono==self.front_id and s.estado=="exclusivo"
                                   else s.cancelar(self.now(),self.front_id))
        except Exception as e:
            return {"ok":False,"motivo":"store_ilegivel","erro":type(e).__name__}
        self.token=None; self.auto_fenceado=True
        return {"ok":True,"abort":r}
    def liberar(self, motivo="concluido"):
        r=self.store.transacao(lambda s: s.liberar(self.now(),self.front_id,self.token,motivo))
        if r.get("ok"): self.token=None
        return r
