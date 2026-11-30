extends Node

## 暂停菜单截图：输出 docs/pause.png。
##
##   godot --path . res://tests/PauseShot.tscn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("pause_shot.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""
	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	for i in 40:
		await get_tree().process_frame
	main.get("hud").call("pause_game")
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	var path := ProjectSettings.globalize_path("res://docs/pause.png")
	img.save_png(path)
	print("[pause-shot] ", path, " ", img.get_size())
	get_tree().quit()
