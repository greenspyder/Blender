extends Control
## Linha de limite das affordances, em espaço de tela. Não é um objeto 3D:
## um segmento na cena atravessaria o corpo.
var a:=Vector2.ZERO
var b:=Vector2.ZERO
var shown:=false

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw()->void:
	if not shown:return
	draw_line(a,b,Color(0,0,0,.55),4.,true)
	draw_line(a,b,Color(1,1,1,.95),2.,true)
