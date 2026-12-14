# Exemplo mínimo (Godot 4.x, não executado neste ambiente) para gerar frames comparáveis.
# Para sequências, prefira o Movie Maker:  godot --path <proj> --write-movie out/frame.png --fixed-fps 30
# Para silhueta por alfa, o fundo transparente do viewport faz o PNG sair RGBA.
# Desligue TAA/FSR/ruído temporal nas capturas de teste: eles mudam pixels a cada execução.
extends Node

@export var out_dir := "user://captures"
@export var frames := 100

func _ready() -> void:
	get_viewport().transparent_bg = true
	DirAccess.make_dir_recursive_absolute(out_dir)
	for i in frames:
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("%s/frame_%04d.png" % [out_dir, i])
	get_tree().quit()
