class_name JiggleLimits
extends RefCounted
## Limites rígidos da ponta, aplicados no espaço local da âncora após cada sub-passo.
##
## Ordem: (1) esfera de deslocamento máximo em volta da ponta de repouso,
## (2) cone de ângulo máximo em volta do eixo do osso — impede inversão,
## (3) faixa de comprimento — impede a massa de "afundar" no tronco ou esticar.
##
## Ao projetar a posição, remove-se só a componente da velocidade relativa que
## continua saindo do limite (restituição 0). Projetar a posição sem mexer na
## velocidade faz a ponta "grudar" e depois disparar (energia injetada).


static func apply(sp: SpringPoint, anchor: Transform3D, target_velocity: Vector3, params: JiggleParams) -> void:
	var p_local := anchor.affine_inverse() * sp.position
	var clamped := clamp_local(p_local, sp.rest_length, params)
	var delta := p_local - clamped
	sp.limit_hit = false
	if delta.length_squared() <= 1e-18:
		return
	sp.limit_hit = true
	sp.position = anchor * clamped
	var n := (anchor.basis * delta).normalized()
	var vrel := sp.velocity - target_velocity
	var vn := vrel.dot(n)
	if vn > 0.0:
		sp.velocity -= n * vn


static func clamp_local(p_local: Vector3, rest_length: float, params: JiggleParams) -> Vector3:
	var tip_rest := Vector3(0.0, 0.0, rest_length)
	var p := p_local
	var d := p - tip_rest
	var dn := d.length()
	if dn > params.max_displacement and dn > 1e-12:
		p = tip_rest + d / dn * params.max_displacement
	var length := p.length()
	if length < 1e-9:
		return tip_rest
	var dir := p / length
	var cone := deg_to_rad(params.cone_degrees)
	var cos_max := cos(cone)
	if dir.z < cos_max:
		var lat := Vector3(dir.x, dir.y, 0.0)
		var lat_len := lat.length()
		lat = lat / lat_len if lat_len > 1e-9 else Vector3.RIGHT
		dir = lat * sin(cone) + Vector3(0.0, 0.0, cos_max)
	length = clampf(length, params.length_min * rest_length, params.length_max * rest_length)
	return dir * length
