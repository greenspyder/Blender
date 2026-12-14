import hashlib, os
skip_dirs = {'.godot', '__pycache__'}
lines = []
for root, dirs, files in os.walk('.'):
    dirs[:] = sorted(d for d in dirs if d not in skip_dirs)
    for f in sorted(files):
        p = os.path.join(root, f)[2:]
        if p == 'MANIFESTO.sha256': continue
        lines.append(f"{hashlib.sha256(open(p,'rb').read()).hexdigest()}  {p}")
open('MANIFESTO.sha256', 'w').write('\n'.join(lines) + '\n')
print(len(lines), 'arquivos')
