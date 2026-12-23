#!/bin/sh
# Roda os SceneTree que nao instanciam o palco.
# Um teste entra se a primeira declaracao e `extends SceneTree`
# e o fonte nao menciona pose_stage.
# Diagnostico (*_capture.gd, *_diag.gd) nao e teste: fora do glob
# padrao (capture sem pasta de saida e FAIL garantido, diag sem
# assert e PASS vazio). Passado como argumento, roda igual.
# Uso, a partir de DynamicInteraction/game:
#   GODOT=/caminho/Godot tests/run_scenetree_no_stage.sh
#   GODOT=/caminho/Godot tests/run_scenetree_no_stage.sh --list
#   TIMEOUT_SECS=180 GODOT=/caminho/Godot tests/run_scenetree_no_stage.sh
set -u
cd "$(dirname "$0")/.."

GODOT="${GODOT:-godot}"
TIMEOUT_SECS="${TIMEOUT_SECS:-180}"
if [ "${1:-}" != "--list" ]; then
	if [ ! -x "$GODOT" ] && ! command -v "$GODOT" >/dev/null 2>&1; then
		echo "GODOT nao encontrado: $GODOT" >&2
		exit 2
	fi
	if ! command -v timeout >/dev/null 2>&1; then
		echo "timeout nao encontrado" >&2
		exit 2
	fi
fi

qualifies() {
	grep -q '^extends SceneTree' "$1" || return 1
	grep -q 'pose_stage' "$1" && return 1
	return 0
}

list_mode=0
if [ "${1:-}" = "--list" ]; then
	list_mode=1
	shift
fi

default_glob=0
if [ "$#" -eq 0 ]; then
	default_glob=1
	set -- tests/*.gd
fi

ran=0
failed=0
for arg in "$@"; do
	path="$arg"
	if [ ! -f "$path" ] && [ -f "tests/$arg" ]; then
		path="tests/$arg"
	fi
	if [ ! -f "$path" ]; then
		echo "SKIP ausente $arg"
		continue
	fi
	if ! qualifies "$path"; then
		echo "SKIP $path"
		continue
	fi
	if [ "$default_glob" -eq 1 ]; then
		case "$(basename "$path")" in
		*_capture.gd|*_diag.gd)
			echo "SKIP diagnostico $path"
			continue
			;;
		esac
	fi
	if [ "$list_mode" -eq 1 ]; then
		echo "LIST $path"
		ran=$((ran + 1))
		continue
	fi
	echo "RUN $path"
	# Sem prazo, um SceneTree que erra e nao chama quit() trava a lista.
	runner="timeout"
	if command -v stdbuf >/dev/null 2>&1; then
		runner="stdbuf -oL -eL timeout"
	fi
	# shellcheck disable=SC2086
	if $runner "$TIMEOUT_SECS" "$GODOT" --headless --path . --audio-driver Dummy --script "res://tests/$(basename "$path")"; then
		echo "PASS $path"
	else
		code=$?
		if [ "$code" -eq 124 ]; then
			echo "TIMEOUT $path ${TIMEOUT_SECS}s"
		fi
		echo "FAIL $path"
		failed=$((failed + 1))
	fi
	ran=$((ran + 1))
done

echo "RUNNER ran $ran failed $failed"
if [ "$ran" -eq 0 ]; then
	exit 2
fi
exit "$failed"
