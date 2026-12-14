class_name GraspWorld
extends RefCounted
## Mundo: pares mão/massa independentes (cada mão só toca a sua massa), chão em y = 0.
## Laço XPBD "small steps" (Macklin et al. 2019): N subpassos, 1 iteração por subpasso.

var hands: Array[ProcHand] = []
var masses: Array[SoftMass] = []
var substeps: int = 4
var gravity := Vector3(0.0, -9.81, 0.0)
var mu_s: float = 0.9
var mu_k: float = 0.7
var cand_margin: float = 0.012

func add_pair(hand: ProcHand, mass: SoftMass) -> void:
	hands.append(hand)
	masses.append(mass)

func step(dt: float) -> void:
	var h := dt / float(substeps)
	var inv_sub := 1.0 / float(substeps)
	for k in range(hands.size()):
		var hand := hands[k]
		var m := masses[k]
		hand.begin_frame()
		# candidatos pela pose-alvo, com margem que cobre o deslocamento do frame
		var saved := hand.xform
		hand.xform = hand.xform_target
		hand.compute_capsules()
		var travel := (hand.xform_target.origin - hand.xform_frame_start.origin).length()
		m.gather_candidates(hand, cand_margin + travel)
		hand.xform = saved
		hand.compute_capsules()
		m.update_shape_match()
	for s in range(substeps):
		var alpha := float(s + 1) * inv_sub
		for k in range(hands.size()):
			var hand := hands[k]
			var m := masses[k]
			hand.begin_substep(alpha)
			m.predict(h, gravity)
			m.solve_edges(h)
			m.solve_volume(h)
			m.solve_ground(h)
			m.collide_hand(hand, h, mu_s, mu_k)
			m.end_substep(h)
			hand.control(h, inv_sub)
