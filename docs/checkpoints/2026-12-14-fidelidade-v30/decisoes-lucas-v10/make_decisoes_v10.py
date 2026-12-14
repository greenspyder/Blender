#!/usr/bin/env python3
"""Questionario v10 (adendo Q19-Q22) - scratch, sem render/Godot/commit/push/integracao.
Recortes 1:1 pixel-identicos das folhas do pacote v9 (sem resize/interpolacao),
verificados pixel a pixel folha final x folha-fonte."""
import hashlib, html, json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
HIDE = "Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado quando houver, nunca é validação."
ROOT = Path(__file__).resolve().parent
SCRATCH = ROOT.parent
WORKSPACE = SCRATCH.parent

# fontes: (caminho relativo a ~/workspace, sha256 esperado conferido na leitura dos originais)
SOURCES = {
    "v8_indice": ("scratch/decisoes-lucas-v8-2026-12-14/INDICE.md",
                  "ad593f814318c593860c8b9857cadbf85fe13e2a330bc083f0c3838a4d45b245"),
    "v8_questionario": ("scratch/decisoes-lucas-v8-2026-12-14/questionario.json",
                        "1cdd4ebc3f189b0f56a9e34277f4223bc96b0c0c282b0482721a186dc5cedf48"),
    "v9_indice": ("scratch/decisoes-lucas-v9-2026-12-14/INDICE.md",
                  "7ba2546f4e46984a49568134abf166d94fb0089554922c99555d5cb66dc43a07"),
    "v9_questionario": ("scratch/decisoes-lucas-v9-2026-12-14/questionario.json",
                        "8e92b9f620b4b8cec9b95c3142ce5d5327ae6b8014e414ca5ed8dd07a498d0e2"),
    "pacote_v9_indice": ("scratch/pacote-decisao-v9-2026-12-14/INDICE.md",
                         "03882932462390f97abad9d0916aca214c651115789267f1e4b9f5895946b09f"),
    "folha_v9_01_h16": ("scratch/pacote-decisao-v9-2026-12-14/sheets/folha_decisao_01_H16_topo_vinco_H15_H16_V30.png",
                        "6fcad7806880fc0ecdd3ca9c8deeb822e78097d8e00893bfc9bfae0d34de07d3"),
    "folha_v9_02_barriga": ("scratch/pacote-decisao-v9-2026-12-14/sheets/folha_decisao_02_barriga_v6_wD_xD_wE_xE_DIAG_V30.png",
                            "438d62f70e36be98d75158665064d751acf472ec527b38c267e2b30c24d628fa"),
    "folha_v9_03_maos": ("scratch/pacote-decisao-v9-2026-12-14/sheets/folha_decisao_03_maos_v13_v12_v13BC_o1_V30.png",
                         "9e5486899e343af94e1c6b62efa2609774e99c1719068d85802c3a469128dcb0"),
    "folha_v9_04_boca": ("scratch/pacote-decisao-v9-2026-12-14/sheets/folha_decisao_04_boca_blow_v14_V13D_V14ACE_V30.png",
                         "f95f3154744b65366288dc8cf6bf52f20e2e3d47a9a0d83b3de7412efff4cf89"),
    # 1.4.10 abaixo = produto antigo/Menu V1, so caminho do relatorio H16; versao vigente e 0.0.10
    "relatorio_h16": ("rose-1.4.10/phase-2-2/scratch/reconstrucao-malha/helper-domo-h16-2026-12-14/RELATORIO_H16.md",
                      "a9290223e856b180fbe3d5eb975c1fc224dca7aaf7544f1e1b5ffa2aea44f9da"),
    "relatorio_barriga_v6": ("scratch/barriga-umbigo-v6-2026-12-14/RELATORIO.md",
                             "2591fc017e2087bac11a187ab0910d0b595c4241a19d006537f635ba8227dd0c"),
    "relatorio_maos_v13": ("scratch/maos-v13-2026-12-14/RELATORIO.md",
                           "5ddc50ece5e0607fcfcde352916dd84ce6ae101b0b65f1073f8f54e85af53227"),
    "relatorio_boca_v14": ("scratch/boca-blow-v14-2026-12-14/RELATORIO.md",
                           "92781e39b98b2c7accca1858920666cb3ad9363401df9be2998a2c1522f309e5"),
}

# recortes: (fonte, rotulo, destino_painel_na_folha_v9 [x,y], tamanho_painel [w,h], tipo)
# caixa do recorte = painel + rotulo acima (80 px) + moldura (2 px), sem resize
CROPS = {
    "Q19": [
        ("folha_v9_01_h16", "H16A mod (comparação, não direção final) titjob chesttq", [694, 1132], [640, 720], "norm"),
        ("folha_v9_01_h16", "H16B forte GRANDE titjob chesttq", [2018, 1132], [640, 720], "norm"),
        ("folha_v9_01_h16", "H16B forte GRANDE titjob chestsidewide (perfil, SEM equivalente V30)", [1958, 1984], [580, 720], "norm"),
        ("folha_v9_01_h16", "V30 f_083 integral 1:1 (família frontal titjob; SEM equivalente direto base/perfil)", [1356, 2836], [1280, 720], "v30"),
    ],
    "Q20": [
        ("folha_v9_02_barriga", "xD base_belly médio (normativo)", [654, 280], [600, 720], "norm"),
        ("folha_v9_02_barriga", "xE base_belly forte (normativo)", [1898, 280], [600, 720], "norm"),
        ("folha_v9_02_barriga", "DIAG diag_xD base_bellyside médio (DIAG separado, moldura laranja, não é validação)", [654, 1984], [600, 720], "diag"),
        ("folha_v9_02_barriga", "DIAG diag_xE base_bellyside forte (DIAG separado, moldura laranja, não é validação)", [1898, 1984], [600, 720], "diag"),
        ("folha_v9_02_barriga", "V30 f_083 integral 1:1 (parcial titjob; base SEM equivalente direto)", [625, 2836], [1280, 720], "v30"),
    ],
    "Q21": [
        ("folha_v9_03_maos", "v13 mangaB base palmaL (idle SEM equivalente V30)", [1025, 1132], [640, 720], "norm"),
        ("folha_v9_03_maos", "v13 mangaC base palmaL (idle SEM equivalente V30)", [1687, 1132], [640, 720], "norm"),
        ("folha_v9_03_maos", "v13 o0 original titjob unhaL", [694, 1984], [640, 720], "norm"),
        ("folha_v9_03_maos", "v13 o1 decurl35 titjob unhaL (proposta da frente, não decisão)", [1356, 1984], [640, 720], "norm"),
        ("folha_v9_03_maos", "V30 f_080 integral 1:1 (equivalente PARCIAL manga/mão)", [705, 2836], [1280, 720], "v30"),
    ],
    "Q22": [
        ("folha_v9_04_boca", "ANTES V13D v30roll contato", [32, 280], [720, 720], "norm"),
        ("folha_v9_04_boca", "V14A estabilização v30roll contato", [774, 280], [720, 720], "norm"),
        ("folha_v9_04_boca", "V14C âncora +28 v30roll contato", [1516, 280], [720, 720], "norm"),
        ("folha_v9_04_boca", "V14E âncora +42 v30roll contato (sem presumir)", [2258, 280], [720, 720], "norm"),
        ("folha_v9_04_boca", "V30 t=36,5 integral 1:1 (close; wide SEM equivalente direto)", [865, 2836], [1280, 720], "v30"),
    ],
}

QUESTIONS = [
    {
        "id": "Q19",
        "title": "H16 topo/rampa+vinco titjob (forte GRANDE; mod só comparação) — aceitar, seguir refinando, outra ou adiar?",
        "folha": "folha_v9_01_h16", "relatorio": "relatorio_h16",
        "parts": [{"key": "19", "label": "direção H16", "options": [
            ["A", "aceitar a direção forte grande (H16B) como fundação titjob"],
            ["B", "seguir refinando topo/perfil/vinco (mantendo peito GRANDE; menor só em comprimento/projeção)"],
            ["C", "outra direção (descrever)"],
            ["D", "nenhuma / adiar"]]}],
        "notes": [
            "Não reabre o já julgado: H14/H15 direção aprovada, peito final GRANDE/forte (redução só comprimento/projeção), prioridade de render às outras frentes, continuar melhorando o corpo sem passar ao 0.2. H16 aguarda julgamento; o mod (H16A) é só comparação, não é direção final pequena.",
            "Registrado (RELATORIO_H16): forte torpedo 1,126→1,072, largura260 249,8→258,9 mm, vinco_topo p95 58,61→39,61°, bico protrusão 13,8→15,3 mm, base disp 0,0, driver×manual max_local 0 nas 16 vistas; custo crease p95 25,31→26,87°. Não fechou: perfil ainda lê alongado, faixa de sombra/vinco transversal no meio do topo no 3/4, vinco sob o peito perto do tronco persiste — não lê todo redondo ainda.",
            "V30: SEM equivalente direto de base nem de perfil do peito; f_080/f_083 são frontal baixo (família titjob). Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; `panties_001*` ausente na malha H16 (declarado no relatório; só `dress_001*` escondido).",
            "Nenhuma opção recomendada/presumida/integrada; ordem das letras não é preferência.",
        ],
    },
    {
        "id": "Q20",
        "title": "Barriga/umbigo v6 — qual dose: xD, xE, nenhuma ou adiar? (D2 já está em Q5, não duplicar)",
        "folha": "folha_v9_02_barriga", "relatorio": "relatorio_barriga_v6",
        "parts": [{"key": "20", "label": "dose barriga v6", "options": [
            ["A", "xD médio"],
            ["B", "xE forte"],
            ["C", "nenhuma / reautorar na malha reconstruída"],
            ["D", "adiar"]]}],
        "notes": [
            "D2 (casaco `body_010*` oculto virar validação × normativo seguir oficial × adiar) já é a Q5a do questionário v8 — aqui só a dose, sem duplicar a pergunta. Enquanto D2 não decide: hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo.",
            "Registrado (RELATORIO barriga v6): pontinho claro do forte sumiu no zoom base/titjob (gap corpo−patch máx −0,046 mm, 0 vértices positivos; v5 wE +2,66 mm), fundo do vale 77,2→81,7 mm (xD), domo disp 0,0 mm; max_local w×x belly 0,025/0,050. Não fechou: vale melhorou sem fechar (dobra underbust ainda o ponto mais escavado), no normativo o casaco cobre e o perfil quase não muda (max_local 0,001), círculo fraco residual no close titjob, xE lê maior/mais escuro (herdado).",
            "DIAG bellyside (moldura laranja nos recortes) é DIAG separado/rotulado: `body_010*` oculto só no diagnóstico (10 `body_010*` por pose no probe DIAG), nunca é validação normativa. Normativo: 13–14 ocultos/pose por `dress_001*` + `panties_001*`, 0 `body_010*` oculto. V30: base SEM equivalente direto; titjob f_083 parcial (umbigo não visível no frame).",
            "Nenhuma dose recomendada/presumida/integrada; ordem das letras não é preferência.",
        ],
    },
    {
        "id": "Q21",
        "title": "Mãos v13 — manga B ou C? Orientação titjob o0, o1 decurl35, outra ou adiar?",
        "folha": "folha_v9_03_maos", "relatorio": "relatorio_maos_v13",
        "parts": [
            {"key": "21a", "label": "manga v13", "options": [
                ["A", "manga B"],
                ["B", "manga C (mais curta/justa)"],
                ["C", "nenhuma / adiar"]]},
            {"key": "21b", "label": "orientação titjob", "options": [
                ["A", "o0 original"],
                ["B", "o1 decurl35 (proposta da frente, NÃO decisão)"],
                ["C", "outra orientação (descrever)"],
                ["D", "adiar"]]},
        ],
        "notes": [
            "o1 decurl35 é proposta da frente (escolhida no scratch da frente), não decisão do Lucas — entra rotulada como proposta, ao lado de o0/outra/adiar. Rotação de mão o2/o3/o4 foi registrada pela frente como rejeitada (abre entalhe/buracos no punho); fato registrado, não proibição: outra orientação pode ser descrita na opção C.",
            "Registrado (RELATORIO mãos v13): subdivisão auditada por aresta (1340 splits, 249 podas), normais p90 35,7→29,6°, diedral p90 40,5→29,0°, max_local 8/8 ≤1,7 (titjob o1 1,556; o0 1,509); unhas pálidas leem em 3–4 dedos no zoom, garra virou mão relaxada no o1. Custo: blow p99 1,373→1,445, arestas >1,5 12→58 (nenhuma >1,7). Não fechou: entalhe base palma/polegar mais suave mas presente (seam >110° + aresta crítica 22,78 mm), dedos distais finos/osseos, mãos dela nas laterais na titjob × enroladas em contato no V30 (pose/contato, outra frente).",
            "V30 f_080 = equivalente PARCIAL (manga/mão na haste); idle sem roupa SEM equivalente direto. Hide somente `dress_001*` + `panties_001*` (11 nós no probe), nunca `body_010*` normativo.",
            "Nenhuma opção recomendada/presumida/integrada; ordem das letras não é preferência. 21a e 21b podem ser respondidas separadas.",
        ],
    },
    {
        "id": "Q22",
        "title": "Boca/blow v14 — qual variante (V13D/V14A/V14C/V14E/nenhuma) e qual próximo passo?",
        "folha": "folha_v9_04_boca", "relatorio": "relatorio_boca_v14",
        "parts": [
            {"key": "22a", "label": "variante boca/blow", "options": [
                ["A", "V13D (antes)"],
                ["B", "V14A (estabilização + shares, sem rebirth/âncora)"],
                ["C", "V14C (âncora +28)"],
                ["D", "V14E (âncora +42; sem presumir)"],
                ["E", "nenhuma / adiar"]]},
            {"key": "22b", "label": "próximo passo", "options": [
                ["A", "selo nos lábios da malha (não só anel autorado)"],
                ["B", "drift-comp sem perseguir y na antecipação"],
                ["C", "câmera (wide/close refeita para a pose estabilizada)"],
                ["D", "outro passo (descrever)"],
                ["E", "adiar"]]},
        ],
        "notes": [
            "V14E não é presumida: 22a e 22b são independentes e podem ser respondidas separadas (inclusive só o próximo passo, ou só adiar). Dose de k/extensão e D2 seguem sem decidir (D2 é a Q5a do v8).",
            "Registrado (RELATORIO boca v14): V14E âncora y 344–437→493–541 mm, mismatch colo contato −93,5→−11,3 mm, servo retirada 80 saturado→34,6, max_local limite 74,1/61,7→39,5/30,5, contato preservado (perp 1,0, centerline 5,5, sucção 1,0, bloqueio fora sem saturar); V14C +28 encosta, V14E +42 funde anel/boca no v30roll. Não fechou: boca visual pequena/deslocada à direita da ponta (selo lê pelo anel autorado, não pelos lábios), haste fina/escura × clara/grossa V30, roll ~20°, wide fixo perfil com haste quase ocluída, retirada sem a boca acompanhar visualmente, mismatch antecipação −71,2 mm e max_local antecipação 51,8/44,2.",
            "V30 t36,5 close = quadro comparável do v30roll; wide SEM equivalente direto (V30 é close cabeça+torso). Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; `panties_001*` inexistente nesta malha (0 achados no probe, declarado), `dress_001*` oculto, `body_010*` visível no normativo (casaco residual D2); nenhum DIAG `body_010*` foi feito nesta frente.",
            "Nenhuma variante/passo recomendado/presumido/integrado; ordem das letras não é preferência.",
        ],
    },
]

def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
    src = {}
    for k, (rel, exp) in SOURCES.items():
        p = WORKSPACE / rel
        assert p.exists(), rel
        h = sha(p)
        assert h == exp, (k, h, exp)
        src[k] = {"path": rel, "sha256": h}
    before = {k: v["sha256"] for k, v in src.items()}

    data = {
        "pacote": "decisoes-lucas-v10-2026-12-14",
        "versao": "0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2; 1.4.10 é produto antigo/Menu V1 e só aparece como caminho do relatório H16)",
        "clausula": CLAUSE,
        "hide_normativo": HIDE,
        "adendo_de": "decisoes-lucas-v8-2026-12-14 (Q1–Q15) + decisoes-lucas-v9-2026-12-14 (Q16–Q18), preservados sem reabrir nem presumir resposta",
        "como_responder": "19_ 20_ 21a_ 21b_ 22a_ 22b_ (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)",
        "fontes": src,
        "perguntas": QUESTIONS,
        "recortes": "preenchido no manifesto.json (caixa na folha v9, destino na folha v10, sha256 dos pixels, verificação pixel a pixel)",
        "sem": ["recomendação", "presunção de dose/caminho/variante", "render", "Godot", "commit", "push", "integração"],
    }
    (ROOT / "questionario.json").write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    lines = [
        "# Questionário decisão Lucas v10 (adendo Q19–Q22) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)",
        "", CLAUSE, "",
        f"> {HIDE} Scratch novo `decisoes-lucas-v10-2026-12-14/`: adendo ao v8 (Q1–Q15) e ao v9 (Q16–Q18), preservados sem reabrir nem presumir resposta; "
        "4 perguntas novas sobre as folhas do pacote v9 (Q19 H16 · Q20 barriga v6 · Q21 mãos v13 · Q22 boca/blow v14), 1 folha legível com recortes 1:1 pixel-idênticos das folhas v9 "
        "(`sheets/folha_decisao_v10_adendo_Q19_Q22_1pagina.png` + `index.html`), **nenhuma opção recomendada/presumida/integrada** — “nenhuma/adiar” sempre válido, ordem das opções não é preferência. "
        "Sem render, sem Godot, sem commit, sem push, sem integração. Versão vigente 0.0.10; 1.4.10 é produto antigo/Menu V1 e só aparece como caminho do relatório H16. "
        "0.1 só fecha com prints sem roupa lado a lado com o V30 bem fiéis julgados pelo Lucas + S25; não passar ao 0.2 — continuar melhorando o corpo.",
        "",
        "**Como responder:** `19_ 20_ 21a_ 21b_ 22a_ 22b_` — pode responder parcial, fora de ordem, ou “adiar” em qualquer uma. (Q1–Q18 seguem nos formatos do v8/v9.)",
        "",
    ]
    for q in QUESTIONS:
        lines.append(f"## {q['id']}. {q['title']}")
        lines.append(f"Folha v9: `{src[q['folha']]['path']}` · sha256 `{src[q['folha']]['sha256']}`")
        lines.append(f"Relatório: `{src[q['relatorio']]['path']}` · sha256 `{src[q['relatorio']]['sha256']}`")
        for part in q["parts"]:
            opts = " · ".join(f"**[{l}]** {t}" for l, t in part["options"])
            lines.append(f"- **{part['key']}) {part['label']}:** {opts}")
        for n in q["notes"]:
            lines.append(f"- nota: {n}")
        lines.append("")
    lines += [
        "## Aprendizado / limites",
        "- Adendo não reabre Q1–Q18 nem o já julgado (H14/H15 direção aprovada, peito final grande/forte, prioridade de render às outras frentes): Q19–Q22 só pedem o julgamento que falta sobre H16/barriga v6/mãos v13/boca v14, com nenhuma/adiar sempre válido e sem recomendação — linguagem de escolha da frente (o1 decurl35, V14E âncora +42) entra rotulada como proposta/registro, não como decisão.",
        "- D2 não foi duplicada: ela já é a Q5a do v8 e atravessa Q20/Q22; aqui Q20 pergunta só a dose xD/xE e Q22 só variante/próximo passo. DIAG (barriga bellyside, moldura laranja) vai separado/rotulado nos recortes e nunca vira validação; `panties_001*` ausente (H16) / inexistente (boca v14) declarado conforme a fonte, sem presumir o hide.",
        "- Recortes 1:1 das folhas v9 sem resize/interpolação, verificados pixel a pixel (detalhe em `manifesto.json`); equivalência V30 parcial/sem equivalente declarada por pergunta, com o frame V30 integral ao lado em cada linha de recortes.",
        "",
        "## Checkpoint",
        "Scratch commitável aguardando respostas do Lucas (parciais valem) / decisão do pai; nenhum git/render/Godot/integração executado nesta frente. "
        "Gerador: `make_decisoes_v10.py` (regenera folha+`questionario.json`+`INDICE.md`+`index.html`+`manifesto.json`+`MANIFESTO_V10.sha256`, reverifica hashes das fontes antes=depois e os recortes pixel a pixel). "
        "0.1 só fecha no print julgado pelo Lucas + S25, 0.2 só depois.",
        "",
    ]
    (ROOT / "INDICE.md").write_text("\n".join(lines), encoding="utf-8")

    body = ["<h1>Questionário v10 — adendo Q19–Q22 · Hibana 0.0.10 (não 0.1, não 0.2)</h1>",
            f"<p><strong>{html.escape(CLAUSE)}</strong></p>",
            f"<p>{html.escape(HIDE)} Responder: <code>19_ 20_ 21a_ 21b_ 22a_ 22b_</code> — parcial/fora de ordem/adiar valem; "
            "nenhuma opção recomendada; ordem das opções não é preferência. Q1–Q18 preservadas nos v8/v9, sem reabrir. "
            "1.4.10 é produto antigo/Menu V1 e só aparece como caminho do relatório H16.</p>",
            "<p><img src=\"sheets/folha_decisao_v10_adendo_Q19_Q22_1pagina.png\" style=\"max-width:100%\" "
            "alt=\"Folha v10 Q19–Q22 com recortes 1:1 das folhas v9\"></p>"]
    for q in QUESTIONS:
        body.append(f"<h2>{q['id']}. {html.escape(q['title'])}</h2>")
        body.append(f"<p>Folha v9: <code>{html.escape(src[q['folha']]['path'])}</code> · sha256 <code>{src[q['folha']]['sha256']}</code><br>"
                    f"Relatório: <code>{html.escape(src[q['relatorio']]['path'])}</code> · sha256 <code>{src[q['relatorio']]['sha256']}</code></p>")
        for part in q["parts"]:
            opts = " · ".join(f"<strong>[{l}]</strong> {html.escape(t)}" for l, t in part["options"])
            body.append(f"<p><strong>{part['key']}) {html.escape(part['label'])}:</strong> {opts}</p>")
        for n in q["notes"]:
            body.append(f"<p>nota: {html.escape(n)}</p>")
    (ROOT / "index.html").write_text(
        "<!DOCTYPE html><html lang=\"pt-BR\"><meta charset=\"utf-8\">"
        "<title>Decisões Lucas v10 — Q19–Q22</title>"
        "<style>body{font-family:sans-serif;max-width:1100px;margin:2em auto;padding:0 1em;line-height:1.45}</style>"
        + "\n".join(body) + "</html>\n", encoding="utf-8")

    # --- folha 1 pagina com recortes 1:1 ---
    W = 4320
    F = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
    B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
    ft, fh, fb, fs = (ImageFont.truetype(B, 76), ImageFont.truetype(B, 56),
                      ImageFont.truetype(F, 44), ImageFont.truetype(F, 38))
    probe = ImageDraw.Draw(Image.new("RGB", (10, 10)))
    def wrap(text, font, maxw=W - 140):
        words, out, cur = text.split(), [], ""
        for w in words:
            t = (cur + " " + w).strip()
            if probe.textlength(t, font=font) <= maxw or not cur:
                cur = t
            else:
                out.append(cur); cur = w
        if cur: out.append(cur)
        return out
    # monta blocos (texto ou linha de recortes) medindo a altura
    blocks = []  # ("text", linhas, font, cor, dy) | ("crops", qid)
    blocks.append(("text", wrap("DECISÃO LUCAS v10 — ADENDO Q19–Q22", ft), ft, (255, 210, 90), 92))
    blocks.append(("text", wrap("Hibana 0.0.10 (não 0.1, não 0.2) · Q1–Q18 nos v8/v9 preservados, sem reabrir · recortes 1:1 das folhas do pacote v9, sem resize", fb), fb, (200, 200, 210), 58))
    blocks.append(("text", wrap("Responder: 19_ 20_ 21a_ 21b_ 22a_ 22b_  (parcial/fora de ordem/adiar valem; nenhuma opção recomendada; ordem não é preferência)", fb), fb, (160, 230, 180), 58))
    blocks.append(("text", wrap(HIDE.replace("`", ""), fs), fs, (200, 200, 210), 50))
    for q in QUESTIONS:
        blocks.append(("text", wrap(f"{q['id']}. {q['title']}", fh), fh, (255, 210, 90), 68))
        blocks.append(("text", wrap(f"folha v9: {src[q['folha']]['path'].split('/')[-1]} · sha256 {src[q['folha']]['sha256']}", fs), fs, (170, 190, 230), 50))
        for part in q["parts"]:
            blocks.append(("text", wrap(f"{part['key']}) {part['label']}: " + "  ·  ".join(f"[{l}] {t}" for l, t in part["options"]), fb), fb, (240, 240, 240), 58))
        for n in q["notes"]:
            blocks.append(("text", wrap("nota: " + n.replace("`", ""), fs), fs, (205, 205, 205), 50))
        blocks.append(("crops", q["id"]))
    CROP_H = 720 + 80 + 4  # painel + rotulo + moldura
    H = 70 + sum(len(b[1]) * b[4] + 14 if b[0] == "text" else CROP_H + 36 for b in blocks) + 130
    img = Image.new("RGB", (W, H), (18, 18, 22)); d = ImageDraw.Draw(img)
    sheets = {k: Image.open(WORKSPACE / SOURCES[k][0]).convert("RGB")
              for k in {c[0] for v in CROPS.values() for c in v}}
    recortes, y = [], 70
    for b in blocks:
        if b[0] == "text":
            _, linhas, font, cor, dy = b
            for ln in linhas:
                d.text((70, y), ln, font=font, fill=cor); y += dy
            y += 14
        else:
            qid = b[1]; x = 32
            for fonte, rotulo, (px, py), (pw, ph), tipo in CROPS[qid]:
                box = [px - 2, py - 80, px + pw + 2, py + ph + 2]
                crop = sheets[fonte].crop(tuple(box))
                assert x + crop.width <= W - 16, (qid, rotulo, x, crop.width)
                img.paste(crop, (x, y))  # paste 1:1, sem resize/interpolacao
                recortes.append({"pergunta": qid, "fonte": SOURCES[fonte][0], "fonte_sha256": src[fonte]["sha256"],
                                 "rotulo": rotulo, "tipo": tipo, "box_na_folha_v9": box,
                                 "destino_na_folha_v10": [x, y], "tamanho": [crop.width, crop.height],
                                 "sha256_pixels": hashlib.sha256(crop.tobytes()).hexdigest()})
                x += crop.width + 16
            y += CROP_H + 36
    # clausula literal em linha unica no rodape
    fc = ImageFont.truetype(F, 44)
    while d.textlength(CLAUSE, font=fc) > W - 80:
        fc = ImageFont.truetype(F, fc.size - 1)
    d.text((40, H - 100), CLAUSE, font=fc, fill=(255, 210, 90))
    sheet = ROOT / "sheets" / "folha_decisao_v10_adendo_Q19_Q22_1pagina.png"
    img.save(sheet)

    # verificacao pixel a pixel: regiao da folha final x recorte da folha-fonte v9
    final = Image.open(sheet).convert("RGB")
    ok = 0
    for r in recortes:
        fonte_img = Image.open(WORKSPACE / r["fonte"]).convert("RGB")
        esperado = fonte_img.crop(tuple(r["box_na_folha_v9"]))
        x, yy = r["destino_na_folha_v10"]; w, h = r["tamanho"]
        obtido = final.crop((x, yy, x + w, yy + h))
        assert obtido.tobytes() == esperado.tobytes(), r["rotulo"]
        assert hashlib.sha256(obtido.tobytes()).hexdigest() == r["sha256_pixels"]
        ok += 1
    assert ok == len(recortes) == 19, ok

    after = {k: sha(WORKSPACE / rel) for k, (rel, _) in SOURCES.items()}
    assert after == before, "fonte alterada!"
    outputs = ["INDICE.md", "index.html", "questionario.json", "make_decisoes_v10.py",
               "sheets/folha_decisao_v10_adendo_Q19_Q22_1pagina.png"]
    manifesto = {
        "pacote": "decisoes-lucas-v10-2026-12-14", "versao": "0.0.10", "nao_e_0_1": True, "nao_e_0_2": True,
        "clausula": CLAUSE, "hide_normativo": HIDE,
        "classificacao_1_4_10": "produto antigo/Menu V1, só caminho do relatório H16; versão vigente 0.0.10",
        "metodo": "recortes 1:1 direto das folhas do pacote v9 (painel+rotulo+moldura), paste sem resize/interpolacao/recoloracao; verificacao pixel a pixel folha v10 x folha v9",
        "verificacao_recortes": f"{ok}/{len(recortes)} identicos",
        "fontes": src,
        "fontes_preservadas_antes_depois": {"antes": before, "depois": after, "igual": True},
        "perguntas": ["Q19", "Q20", "Q21a", "Q21b", "Q22a", "Q22b"],
        "formato_resposta": "19_ 20_ 21a_ 21b_ 22a_ 22b_",
        "sem_render": True, "sem_godot": True, "sem_commit": True, "sem_push": True,
        "sem_integracao": True, "sem_recomendacao": True, "sem_presuncao": True,
        "folha_px": [W, H], "recortes": recortes,
        "saidas": {o: sha(ROOT / o) for o in outputs},
    }
    (ROOT / "manifesto.json").write_text(json.dumps(manifesto, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    allf = outputs + ["manifesto.json"]
    (ROOT / "MANIFESTO_V10.sha256").write_text("".join(f"{sha(ROOT / o)}  {o}\n" for o in allf), encoding="utf-8")
    print("OK", sheet, img.size, "recortes", f"{ok}/{len(recortes)}", "clause_font", fc.size)
    for o in allf + ["MANIFESTO_V10.sha256"]:
        print(sha(ROOT / o), o)

if __name__ == "__main__":
    main()
