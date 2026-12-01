extends Node

## 临时：法杖新法阵 + 射程放大截图。

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("wand_aura_shot.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""
	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	var player: Node2D = main.get("player")
	player.set("debug_invincible", true)
	main.set("wave", 6)
	main.call("_start_wave")
	main.set("_spawn_cd", 999.0)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.free()
	var mgr: Node = player.get_node("WeaponManager")
	for w in mgr.get_children():
		w.free()
	mgr.call("add_weapon", "net", 2)
	player.apply_stat("range", 0.6)
	for pos in [Vector2(-150.0, 0.0), Vector2(150.0, 0.0), Vector2(0.0, -140.0), Vector2(0.0, 140.0)]:
		main.call("_spawn_enemy", player.global_position + pos)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.set("speed", 0.0)
		e.set("max_hp", 9999)
		e.set("hp", 9999)
	await get_tree().create_timer(1.2, true).timeout
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	var path := ProjectSettings.globalize_path("res://docs/wand_aura.png")
	img.save_png(path)
	print("[wand-aura] ", path)
	get_tree().quit()
