class_name PanelOpening
extends RefCounted
## Peça justa dividida em dois painéis por uma costura frontal (zíper).
##
## Escolha central: o tecido NÃO tem posição própria. Cada vértice do painel guarda
## uma coordenada (u, linha) e, a cada frame, é colocado em
##     S_deformada(theta'(u, g), y_linha) + n * offset
## onde theta' é a coordenada remapeada pela abertura. Como cada linha do tecido usa
## uma linha da grade do corpo, o ponto cai exatamente numa aresta da malha do corpo
## (interpolação linear 1D) — a borda desliza sobre o domo deformado sem clipping e
## sem estado (logo, sem prender nem saltar, e reversível por construção).
##
## Remapeamento (painel esquerdo; o direito é espelhado):
##     theta'(u) = -PI + u*PI - g * u^k,   u in [0,1], 0 = costura traseira, 1 = borda
## dtheta'/du = PI - g*k*u^(k-1) > 0 enquanto g < PI/k  -> monotônico (sem dobra).
## k > 1 concentra o franzido perto da borda; as costas quase não se mexem.

const SurfaceScript := preload("res://scripts/core/torso_surface.gd")

var gap_max := 1.25         ## meia-abertura máxima (rad); precisa passar da borda externa dos domos
var gather_k := 1.5         ## viés do franzido (>1 concentra na borda)
var zip_softness := 0.6     ## comprimento do "V" do zíper, em fração da altura
var offset := 0.003         ## folga tecido->pele (m)
var panel_cols := 96
var top_down := true

var rows_c := 0
var cols := 0
var cloth_pos := PackedVector3Array()
var cloth_nrm := PackedVector3Array()
var cloth_theta := PackedFloat32Array()
var cloth_colors := PackedColorArray()
var cloth_uv := PackedVector2Array()
var indices := PackedInt32Array()

var _height := 0.5


func build(s: SurfaceScript) -> void:
	assert(gap_max * gather_k < PI, "gap_max * gather_k precisa ser < PI para o remapeamento ser monotônico")
	_height = s.height
	rows_c = s.n_rows - 2
	cols = panel_cols + 1
	var count := 2 * rows_c * cols
	cloth_pos.resize(count)
	cloth_nrm.resize(count)
	cloth_theta.resize(count)
	cloth_colors.resize(count)
	cloth_uv.resize(count)
	for panel: int in 2:
		for r: int in rows_c:
			for c: int in cols:
				var id := vid(panel, r, c)
				var u := float(c) / float(panel_cols)
				cloth_uv[id] = Vector2(u, float(r) / float(rows_c - 1))
				# listras a cada 6 colunas para enxergar o franzido; bainha escura na borda
				var base := Color(0.13, 0.42, 0.47) if panel == 0 else Color(0.11, 0.38, 0.45)
				var shade := 0.82 if (c / 6) % 2 == 1 else 1.0
				if c >= cols - 2:
					shade = 0.55
				var col := base * shade
				col.a = 1.0
				cloth_colors[id] = col
	indices = PackedInt32Array()
	for panel: int in 2:
		for r: int in rows_c - 1:
			for c: int in cols - 1:
				var a := vid(panel, r, c)
				var b := vid(panel, r, c + 1)
				var cc := vid(panel, r + 1, c + 1)
				var d := vid(panel, r + 1, c)
				if panel == 0:
					indices.append_array(PackedInt32Array([a, cc, b, a, d, cc]))
				else:
					indices.append_array(PackedInt32Array([a, b, cc, a, cc, d]))


func vid(panel: int, r: int, c: int) -> int:
	return panel * rows_c * cols + r * cols + c


## o(y) em [0,1]: quanto a linha y já abriu, para progresso 0..1.
func profile(y: float, progress: float) -> float:
	var t := (_height - y) / _height if top_down else y / _height
	var zf := progress * (1.0 + zip_softness)
	return smoothstep(0.0, 1.0, (zf - t) / zip_softness)


func gap_at(y: float, progress: float) -> float:
	return gap_max * profile(y, progress)


func panel_theta(u: float, g: float, left: bool) -> float:
	var th := -PI + u * PI - g * pow(u, gather_k)
	return th if left else -th


## Altura (y local) onde está o cursor do zíper (início do "V").
func slider_y(progress: float) -> float:
	var zf := clampf(progress * (1.0 + zip_softness), 0.0, 1.0)
	return _height - zf * _height if top_down else zf * _height


func update(s: SurfaceScript, progress: float) -> void:
	for r: int in rows_c:
		var j := r + 1
		var g := gap_at(s.row_y[j], progress)
		for panel: int in 2:
			var base := vid(panel, r, 0)
			for c: int in cols:
				var th := panel_theta(float(c) / float(panel_cols), g, panel == 0)
				var f := (th + PI) / s.d_theta
				var i0 := floori(f)
				var fr := f - float(i0)
				var a := s.idx(j, i0)
				var b := s.idx(j, i0 + 1)
				var n := s.nrm[a].lerp(s.nrm[b], fr).normalized()
				cloth_pos[base + c] = s.pos[a].lerp(s.pos[b], fr) + n * offset
				cloth_nrm[base + c] = n
				cloth_theta[base + c] = th
