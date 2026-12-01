"""Run from the project: python3 tools/validate_gameplay.py. Requires Godot on PATH."""
from pathlib import Path
import argparse
import json
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--output', type=Path, default=Path('validation_player'))
parser.add_argument('--test-timeout', type=int, default=120, help='Host watchdog in seconds per test')
args = parser.parse_args()
LOGS = ROOT / args.output
LOGS.mkdir(exist_ok=True, parents=True)

# Testes parametrizados: chave = stem, valores = tuplas de argumentos após "--".
# Os demais testes são executados uma única vez, sem argumentos, como antes.
PARAMETRIZED = {
    'wardrobe_recovery_touch_test': [('rose', '20'), ('buburosto', '20')],
    'loose_integrity_test': [('rose',), ('buburosto',)],
    'cloth_skin_sweep_test': [('rose',), ('buburosto',)],
}

def run(args, env, timeout=120):
    try:
        proc = subprocess.run(['godot', '--headless', '--path', str(ROOT), *args],
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              text=True, timeout=timeout, env=env)
    except subprocess.TimeoutExpired:
        return False, '(TimeoutExpired após %ds)' % timeout
    return proc.returncode == 0 and 'SCRIPT ERROR' not in proc.stdout and '\nERROR:' not in proc.stdout, proc.stdout

with tempfile.TemporaryDirectory(prefix='rose-validation-') as data_dir:
    env = dict(os.environ, XDG_DATA_HOME=data_dir)
    ok, log = run(['--editor', '--import', '--quit'], env)
    (LOGS / 'import.log').write_text(log)
    if not ok:
        raise SystemExit('Import failed; see import.log')
    syntax = []
    for path in sorted(ROOT.rglob('*.gd')):
        if '.godot' in path.parts:
            continue
        indents = [line[:len(line)-len(line.lstrip())] for line in path.read_text().splitlines() if line.strip()]
        mixed = any('\t' in i for i in indents) and any(' ' in i for i in indents)
        ok, log = run(['--check-only', '--script', str(path)], env)
        syntax.append({'file':str(path.relative_to(ROOT)), 'passed':ok and not mixed,
                       'mixed_indentation':mixed, 'log':log if not ok else ''})
    (LOGS / 'syntax.json').write_text(json.dumps(syntax, indent=2))
    results = []
    for path in sorted((ROOT / 'tests').glob('*.gd')):
        test_env = dict(env, XDG_DATA_HOME=str(Path(data_dir) / path.stem))
        arg_sets = PARAMETRIZED.get(path.stem, [()])
        for extra in arg_sets:
            cmd = ['--fixed-fps', '60', '--script', str(path)]
            if extra:
                cmd += ['--', *list(extra)]
            ok, log = run(cmd, test_env, timeout=args.test_timeout)
            label = path.stem if not extra else '%s(%s)' % (path.stem, ','.join(extra))
            (LOGS / (label + '.log')).write_text(log)
            results.append({'test':label, 'passed':ok})
            print(label, 'PASS' if ok else 'FAIL', flush=True)
    (LOGS / 'results.json').write_text(json.dumps(results, indent=2))
    raise SystemExit(0 if all(r['passed'] for r in results + syntax) else 1)
