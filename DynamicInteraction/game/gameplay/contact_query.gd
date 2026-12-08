extends RefCounted
## Shared analytic contact query (D3, option (c)).
## Point/segment vs capsule/ellipsoid, with per-character data.
## Pure geometry: it never moves a body and never applies a force.
## The caller (the piece) decides what to do with the result.
##
## What is shared: the math (capsule/ellipsoid test, swept substeps,
## broadphase, portal/cavity carve). What is per character: the volumes,
## the portals and the margins. BUBUROSTO regions were measured from the
## skin mesh (R5-3, r5-logs/R5_PROBE_RESULTS.md §6); Rose has no authored
## regions and falls back to the zone-defined portal (legacy).
##
## Why a portal is needed: the envelope capsules and the physical hulls
## are convex and fill the cavities (R5-1/R5-2: the shaft centerline is
## inside a collider in 60/60 ticks in every position, in intended
## contact). A blocking test against them alone would forbid the contact
## itself. The portal is the disc the piece must cross to enter a cavity;
## the cavity is the tube the piece may occupy. Everything else blocks.
## Units: region centers/radii are in leg units (like ANCHORS); the
## builder multiplies by core.leg. Cavity depths are meters.

const BodyEnvelope = preload("res://cloth/body_envelope.gd")

# Piece radii (adult_interaction.gd: glande r=0.037, haste r=0.031).
const TIP_RADIUS := 0.037
const SHAFT_RADIUS := 0.031
# Swept substep (d): smaller than the glande radius, so no tunneling.
const SWEEP_STEP := 0.010
# Per-tick displacement budget for continuous motion (R5-1: max 22.5 mm).
const STEP_BUDGET := 0.025
# How far the cavity tube sticks out of the portal plane, along the
# approach: the corridor must span the whole approach path, because the
# pelvis envelope is fat and covers the air on it (R5-9: the approach
# line in chair is inside the pelvis envelope from -160 to -60 mm, and
# the station tip rests ~120-180 mm out). The corridor's radius is the
# side wall; its length only follows the intended path.
const CAVITY_MOUTH := 0.25
const CLEAR_RADIUS := 0.050

# Region volumes, BUBUROSTO, bone-local, leg units (R5-3, perna 0.846 m):
# seio: centroide (±62, 18, 106) mm, raios do AABB (54, 50, 35) mm.
# ndega: centro do AABB (±86, 121, 118) mm, raios do AABB (55, 66, 24) mm
# com +10% de margem (amostra fina, n=72 — o resto da ndega pesa nas coxas).
const BUBUROSTO_REGIONS := {
	"breast_l": {"role": "chest", "center": Vector3(-0.046, 0.017, 0.102), "radii": Vector3(0.064, 0.053, 0.039)},
	"breast_r": {"role": "chest", "center": Vector3(0.046, 0.017, 0.102), "radii": Vector3(0.064, 0.053, 0.039)},
	"glute_l": {"role": "pelvis", "center": Vector3(-0.100, 0.142, 0.139), "radii": Vector3(0.071, 0.085, 0.031)},
	"glute_r": {"role": "pelvis", "center": Vector3(0.100, 0.142, 0.139), "radii": Vector3(0.071, 0.085, 0.031)},
}
# Portals, BUBUROSTO (R5-3): boca, anel labial p50 15.8 mm, cavidade 49.4 mm
# de pele visivel; vagina, abertura p10 9.7 / p50 23.3 mm, pele visivel ate
# 25.1 mm para dentro. A profundidade da cavidade vaginal e VAGINAL_DEPTH_MAX
# (o maximo pretendido do jogo); a oral cobre a profundidade observada (~70 mm).
const BUBUROSTO_PORTALS := {
	"oral": {"role": "head", "radius": 0.018, "depth": 0.080},
	"vaginal": {"role": "pelvis", "radius": 0.016, "depth": 0.140},
}
# Fallback (Rose, sem volumes autorados): o portal e definido pela zona.
const FALLBACK_PORTALS := {
	"oral": {"role": "head", "radius": 0.018, "depth": 0.100},
	"vaginal": {"role": "pelvis", "radius": 0.016, "depth": 0.140},
}
# Envelope volumes that block the piece. The torso chain only: the hands
# and feet are excluded on purpose — the presentation hands sit on the
# piece path (prone: hands on the glutes) and clipping through a hand is
# a visual issue for R6/N5, not piece-body contact. Thigh/shin volumes
# are excluded for the vaginal target: the portal path runs between the
# thighs and the fat thigh capsules fill that gap (R5-1).
const TORSO_ROLES := ["pelvis", "lumbar", "chest", "head"]
const LEG_ROLES := ["thigh_l", "thigh_r", "shin_l", "shin_r"]

static func _is_buburosto(adult) -> bool:
	return adult.profile != null and str(adult.profile.character_id) == "buburosto"

static func _is_burnice(adult) -> bool:
	return adult.profile != null and str(adult.profile.character_id) == "burnice"

static func _portal(adult, kind: String) -> Dictionary:
	if _is_burnice(adult):
		var authored = adult.get("authored_contact")
		if typeof(authored) == TYPE_DICTIONARY:
			var portals: Dictionary = authored.get("portals", {})
			if portals.has(kind):
				return portals[kind]
		return {}
	if _is_buburosto(adult):
		return BUBUROSTO_PORTALS.get(kind, {})
	return FALLBACK_PORTALS.get(kind, {})

## World-space shapes for this tick.
## Returns {"blocking": Array, "cavity": Dictionary, "portal": Dictionary,
## "target": String}. Blocking entries are {"kind": "envelope", "c": dict}
## (the envelope dict itself) or {"kind": "ellipsoid", "name": String,
## "center": Vector3, "basis": Basis, "radii": Vector3}. The cavity is
## {"a": Vector3, "b": Vector3} (a capsule segment, world) or {}.
## The portal is {"center": Vector3, "normal": Vector3, "radius": float}.
## The cavity follows `axis` — the direction the piece actually travels.
## Pass Vector3.ZERO for the anatomical cavity (zone inward); the piece
## resolver passes the piece axis (-pivot.z) in station, where it equals
## the station approach (_place_attached aligns the piece to it), because
## the settled vaginal approach is 42-56 deg off the inward axis (R5-6)
## and the inward tube would block the intended entry itself (tip 19-65 mm
## off-axis). A held piece must NOT carve its own corridor: outside the
## station the axis is the anatomical inward, so a loose piece pointed at
## the hip from the side is blocked by the envelope.
static func build(adult, axis: Vector3 = Vector3.ZERO) -> Dictionary:
	var target := ""
	if adult.zone_mode in ["oral", "vaginal"]:
		target = adult.zone_mode
	elif adult.zone_mode == "chest":
		target = "chest"
	var blocking: Array = []
	var leg: float = adult.core.leg
	var regions: Dictionary = {}
	if _is_buburosto(adult):
		regions = BUBUROSTO_REGIONS
	elif _is_burnice(adult):
		var authored = adult.get("authored_contact")
		if typeof(authored) == TYPE_DICTIONARY:
			regions = authored.get("regions", {})
	for rname in regions:
		var reg: Dictionary = regions[rname]
		var frame: Transform3D = adult._bone_frame(String(reg["role"]))
		var basis: Basis = frame.basis.orthonormalized()
		blocking.append({
			"kind": "ellipsoid", "name": rname,
			"center": frame.origin + basis * (Vector3(reg["center"]) * leg),
			"basis": basis, "radii": Vector3(reg["radii"]) * leg,
		})
	var volumes: Array = adult.game.cloth.envelope.volumes if adult.game != null and adult.game.get("cloth") != null else []
	var want_legs := target != "vaginal"
	for c in volumes:
		var role := String(c["role"])
		if role in TORSO_ROLES or (want_legs and role in LEG_ROLES):
			blocking.append({"kind": "envelope", "c": c})
	var cavity := {}
	var portal := {}
	if target in ["oral", "vaginal"]:
		var spec: Dictionary = _portal(adult, target)
		if not spec.is_empty():
			var zone: Dictionary = adult._zone(target)
			if not zone.is_empty():
				var anchor: Vector3 = zone["point"]
				var inward: Vector3 = zone["forward"]
				# Burnice: the free tube follows the anatomical channel. The
				# others keep the piece axis, and fall back to inward when
				# the piece points out of the body.
				var dir: Vector3 = inward
				var burnice := _is_burnice(adult)
				if not burnice and axis.length_squared() > 1e-6:
					dir = axis.normalized()
					# The cavity always opens INTO the body: if the piece
					# points out (withdrawn), keep the inward axis.
					if dir.dot(inward) < 0.0:
						dir = inward
				var depth: float = float(spec["depth"])
				if burnice and adult.has_method("_channel_depth"):
					depth = maxf(depth, float(adult._channel_depth(target)))
				var clear: float = 0.0
				if burnice:
					clear = CLEAR_RADIUS
					var authored = adult.get("authored_contact")
					if typeof(authored) == TYPE_DICTIONARY:
						clear = float(authored.get("clear_radius", CLEAR_RADIUS))
				cavity = {
					"a": anchor - dir * CAVITY_MOUTH,
					"b": anchor + dir * depth,
				}
				if clear > 0.0:
					cavity["radius"] = clear
				portal = {"center": anchor, "normal": inward, "radius": float(spec["radius"])}
	return {"blocking": blocking, "cavity": cavity, "portal": portal, "target": target}

static func _closest_on_segment(point: Vector3, a: Vector3, b: Vector3) -> Vector3:
	var ab: Vector3 = b - a
	var denom: float = ab.length_squared()
	if denom < 1e-12:
		return a
	return a + ab * clampf((point - a).dot(ab) / denom, 0.0, 1.0)

static func _inside_cavity(p: Vector3, radius: float, cavity: Dictionary) -> bool:
	if cavity.is_empty():
		return false
	var closest: Vector3 = _closest_on_segment(p, cavity["a"], cavity["b"])
	var tube: float = float(cavity.get("radius", 0.0))
	if tube <= 0.0:
		return p.distance_to(closest) < radius + 0.002
	# A esfera da amostra tem de caber no canal aberto, não só o centro.
	return p.distance_to(closest) + radius <= tube + 0.001

static func _envelope_pen(p: Vector3, radius: float, c: Dictionary) -> Dictionary:
	var q: Vector3 = BodyEnvelope.contact(p, p, c, radius, false)
	var pen: float = p.distance_to(q)
	if pen <= 0.0:
		return {}
	return {"penetration": pen, "normal": (q - p).normalized(), "point": q, "region": String(c["role"])}

static func _ellipsoid_pen(p: Vector3, radius: float, shape: Dictionary) -> Dictionary:
	var basis: Basis = shape["basis"]
	var local: Vector3 = basis.transposed() * (p - Vector3(shape["center"]))
	var radii: Vector3 = shape["radii"]
	var u: Vector3 = local / radii
	var l: float = u.length()
	if l >= 1.0:
		return {}
	var dir: Vector3 = u.normalized() if l > 1e-6 else Vector3(0, 0, 1)
	var surface_local: Vector3 = dir * radii
	var pen: float = radius + (1.0 - l) * surface_local.length()
	var normal: Vector3 = (basis * (dir / radii)).normalized()
	var point: Vector3 = Vector3(shape["center"]) + basis * surface_local
	return {"penetration": pen, "normal": normal, "point": point, "region": String(shape["name"])}

## Deepest blocking penetration of a sphere (center p, radius) at this tick.
## Returns {} when free (inside the cavity counts as free).
## {penetration, normal (push-out direction), point (surface), region}.
static func query_point(p: Vector3, radius: float, shapes: Dictionary) -> Dictionary:
	if _inside_cavity(p, radius, shapes.get("cavity", {})):
		return {}
	var best := {}
	for shape in shapes["blocking"]:
		var hit := {}
		if String(shape["kind"]) == "ellipsoid":
			# Broadphase: bounding sphere.
			var radii: Vector3 = shape["radii"]
			var reach: float = radii[radii.max_axis_index()] + radius
			if p.distance_to(Vector3(shape["center"])) > reach:
				continue
			hit = _ellipsoid_pen(p, radius, shape)
		else:
			var c: Dictionary = shape["c"]
			var reach2: float = float(c["radius"]) + radius
			if p.distance_to(Vector3(c["center"])) > reach2:
				continue
			hit = _envelope_pen(p, radius, c)
		if hit.is_empty():
			continue
		if best.is_empty() or float(hit["penetration"]) > float(best["penetration"]):
			best = hit
	return best

## Axial depth of point p inside the cavity (m, from the portal plane,
## >0), or -1 when outside the tube. The dent driver uses it: the portal
## stretch grows with the piece in.
static func cavity_depth(p: Vector3, radius: float, shapes: Dictionary) -> float:
	var cavity: Dictionary = shapes.get("cavity", {})
	var portal: Dictionary = shapes.get("portal", {})
	if cavity.is_empty() or portal.is_empty():
		return -1.0
	var a: Vector3 = cavity["a"]
	var b: Vector3 = cavity["b"]
	var ab: Vector3 = b - a
	var denom: float = ab.length_squared()
	if denom < 1e-12:
		return -1.0
	var dir: Vector3 = ab / sqrt(denom)
	var closest: Vector3 = _closest_on_segment(p, a, b)
	var tube: float = float(cavity.get("radius", 0.0))
	var limit: float = tube - radius + 0.001 if tube > 0.0 else radius + 0.002
	if p.distance_to(closest) > limit:
		return -1.0
	var axial: float = (p - Vector3(portal["center"])).dot(dir)
	var max_axial: float = ab.length() - CAVITY_MOUTH
	if axial < 0.0 or axial > max_axial:
		return -1.0
	return axial

## Swept segment a->b (radius), in substeps <= SWEEP_STEP.
## Returns {"blocked": bool, "t": float, "point": Vector3 (last free point),
## "hit": Dictionary}. t=0 means a itself is already blocked.
static func sweep_segment(a: Vector3, b: Vector3, radius: float, shapes: Dictionary) -> Dictionary:
	var dist: float = a.distance_to(b)
	var n: int = maxi(1, int(ceil(dist / SWEEP_STEP)))
	var prev: Vector3 = a
	var first: Dictionary = query_point(a, radius, shapes)
	if not first.is_empty():
		return {"blocked": true, "t": 0.0, "point": a, "hit": first}
	for i in range(1, n + 1):
		var p: Vector3 = a.lerp(b, float(i) / float(n))
		var hit: Dictionary = query_point(p, radius, shapes)
		if hit.is_empty():
			prev = p
			continue
		return {"blocked": true, "t": float(i - 1) / float(n), "point": prev, "hit": hit}
	return {"blocked": false, "t": 1.0, "point": b, "hit": {}}
