extends RefCounted
## Separa câmera, pinça, toque curto e arraste sem depender do corpo.

const CAMERA:="camera"
const PINCH:="pinch"
const PRESS:="press"
const DRAG:="drag"

func classify(on_body:bool,pointer_count:int,travel:float)->String:
	if not on_body and pointer_count>=2:return PINCH
	if not on_body:return CAMERA
	if travel<12.:return PRESS
	return DRAG
