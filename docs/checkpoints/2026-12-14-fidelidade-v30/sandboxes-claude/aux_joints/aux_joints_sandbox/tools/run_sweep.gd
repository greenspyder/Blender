extends SceneTree
## Teste headless: roda as varreduras no Godot, grava results/godot_*.csv e compara com a referência
## numpy (results/reference_*.csv). Sai com código 1 se divergir.
##   godot --headless --path . --script res://tools/run_sweep.gd

const SweepRunner = preload("res://scripts/sweep_runner.gd")


func _initialize() -> void:
	var sr = SweepRunner.new()
	var tw: Array = sr.run_twist()
	var bd: Array = sr.run_bend()
	SweepRunner.write_csv("res://results/godot_twist.csv", tw, SweepRunner.COLS)
	SweepRunner.write_csv("res://results/godot_bend.csv", bd, SweepRunner.COLS)
	var c1: Dictionary = SweepRunner.compare_with_reference(tw, "res://results/reference_twist.csv")
	var c2: Dictionary = SweepRunner.compare_with_reference(bd, "res://results/reference_bend.csv")
	print("torção vs referência: ", c1)
	print("dobra  vs referência: ", c2)
	sr.dispose()
	quit(0 if (c1["ok"] and c2["ok"]) else 1)
