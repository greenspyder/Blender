## xorshift32 determinístico (mesma sequência em tools/reference_sim.py).
extends RefCounted

var s: int = 2463534242


func _init(seed_value: int = 2463534242) -> void:
	s = seed_value & 0xFFFFFFFF


func next_u32() -> int:
	s = s ^ ((s << 13) & 0xFFFFFFFF)
	s = s ^ (s >> 17)
	s = s ^ ((s << 5) & 0xFFFFFFFF)
	return s


func next_f() -> float:
	return float(next_u32()) / 4294967296.0


func range_f(a: float, b: float) -> float:
	return a + (b - a) * next_f()
