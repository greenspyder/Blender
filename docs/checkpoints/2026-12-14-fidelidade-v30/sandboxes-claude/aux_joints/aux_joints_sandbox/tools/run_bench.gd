extends SceneTree
## Benchmark headless: custo de CPU por frame do solver com N ossos auxiliares e do skinning CPU.
##   godot --headless --path . --script res://tools/run_bench.gd
## Rode também num build de release/export no aparelho-alvo: o editor/debug é mais lento.

const SweepRunner = preload("res://scripts/sweep_runner.gd")


func _initialize() -> void:
	var sr = SweepRunner.new()
	var rows: Array = sr.bench([1, 4, 16, 64], 2000)
	SweepRunner.write_csv("res://results/godot_bench.csv", rows, ["what", "aux_bones", "ms_per_frame"])
	for r in rows:
		print("%-22s N=%-3d %.4f ms" % [r["what"], r["aux_bones"], r["ms_per_frame"]])
	sr.dispose()
	quit(0)
