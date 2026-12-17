#!/bin/sh
# Roda os SceneTree que nao instanciam o palco.
# Um teste entra se a primeira declaracao e `extends SceneTree`
# e o fonte nao menciona pose_stage.
# Uso, a partir de DynamicInteraction/game:
#   GODOT=/caminho/Godot tests/run_scenetree_no_stage.sh
#   GODOT=/caminho/Godot tests/run_scenetree_no_stage.sh --list
#   GODOT=/caminho/Godot tests/run_scenetree_no_stage.sh pose_registry_contract_test.gd
set -u
cd "$(dirname "$0")/.."

GODOT="${GODOT:-godot}"
if [ "${1:-}" != "--list" ]; then
	if [ ! -x "$GODOT" ] && ! command -v "$GODOT" >/dev/null 2>&1; then
		echo "GODOT nao encontrado: $GODOT" >&2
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

if [ "$#" -eq 0 ]; then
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
	if [ "$list_mode" -eq 1 ]; then
		echo "LIST $path"
		ran=$((ran + 1))
		continue
	fi
	echo "RUN $path"
	if "$GODOT" --headless --path . --audio-driver Dummy --script "res://tests/$(basename "$path")"; then
		echo "PASS $path"
	else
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
