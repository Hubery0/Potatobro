extends Node

## 临时：疯狂模式第 5 波 BOSS 战截图。

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("crazy_shot.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 1
	Profile.selected_character = 0
	Profile.selected_weapon = "frostbow"
	Profile.crazy_weapons = ["frostbow", "poison", "magnet", "boomerang", "shell", "daggers"]
	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	var player: Node2D = main.get("player")
	player.set("debug_invincible", true)
	main.set("wave", 5)
	main.call("_start_wave")
	await get_tree().create_timer(2.5, true).timeout
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	var path := ProjectSettings.globalize_path("res://docs/crazy.png")
	img.save_png(path)
	print("[crazy-shot] ", path, " boss=", main.get("boss") != null)
	get_tree().quit()
