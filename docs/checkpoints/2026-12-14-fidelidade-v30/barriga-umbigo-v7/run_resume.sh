#!/bin/bash
# Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
# Retomada pos-OOM: jobs em blocos, probe mesclado apos cada bloco. Import ja feito (morto por OOM apos importar texturas; render provou).
cd "$(dirname "$0")"
GODOT=$HOME/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
for jobs in "1" "2,3" "4" "5"; do
  for p in /proc/[0-9]*/cwd; do t=$(readlink "$p" 2>/dev/null); if [ "$t" = "$PWD/proj" ]; then echo "JA HA GODOT NESTE PROJETO $p"; exit 3; fi; done
  echo "=== jobs=$jobs $(date -u)"
  timeout 1200 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --script res://render.gd -- jobs=$jobs >> logs/render_resume.log 2>&1
  echo "jobs=$jobs exit=$?"
  python3 - <<'PY'
import json, pathlib
H=pathlib.Path('.')
new=json.loads((H/'probe_godot.json').read_text()) if (H/'probe_godot.json').exists() else {}
acc=json.loads((H/'probe_acc.json').read_text()) if (H/'probe_acc.json').exists() else {}
for k,v in new.items(): acc.setdefault(k,{}).update(v)
(H/'probe_acc.json').write_text(json.dumps(acc,indent=1))
print('probe variants', {k:sorted(v) for k,v in acc.items()})
PY
done
cp probe_acc.json probe_godot.json
grep -c '^\[render\]' logs/render_resume.log; grep -c 'SCRIPT ERROR' logs/render_resume.log; ls renders/y*.png renders/diag_y*.png | wc -l
