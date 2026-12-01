extends RefCounted
## Traduz ponteiro de tela ou mouse para um contrato comum.
## Não lê pressão física do touchscreen.

func translate(event:InputEvent)->Dictionary:
	if event==null:return {}
	if event is InputEventScreenTouch:
		var touch:InputEventScreenTouch=event
		return {"id":touch.index,"pixel":touch.position,"device":"touch","phase":"begin" if touch.pressed and not touch.canceled else "end","canceled":touch.canceled,"camera":false}
	if event is InputEventScreenDrag:
		var drag:InputEventScreenDrag=event
		return {"id":drag.index,"pixel":drag.position,"device":"touch","phase":"move","canceled":false,"camera":false}
	if event is InputEventMouseButton:
		var button:InputEventMouseButton=event
		if button.button_index not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:return {}
		var id:=-4 if button.button_index==MOUSE_BUTTON_RIGHT else -1
		var phase:="move"
		if button.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:phase="wheel"
		elif button.pressed:phase="begin"
		else:phase="end"
		return {"id":id,"pixel":button.position,"device":"mouse","phase":phase,"canceled":false,"camera":button.button_index==MOUSE_BUTTON_RIGHT,"wheel":-1. if button.button_index==MOUSE_BUTTON_WHEEL_UP else (1. if button.button_index==MOUSE_BUTTON_WHEEL_DOWN else 0.)}
	if event is InputEventMouseMotion:
		var motion:InputEventMouseMotion=event
		return {"id":-1,"pixel":motion.position,"device":"mouse","phase":"move","canceled":false,"camera":false}
	return {}
