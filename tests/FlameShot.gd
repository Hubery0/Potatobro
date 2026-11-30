extends Node

## 临时：火焰喷射器战斗截图。

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("flame_shot.cfg")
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
	mgr.call("add_weapon", "flame", 3)
	for pos in [Vector2(900.0, 420.0), Vector2(940.0, 470.0), Vector2(890.0, 510.0)]:
		main.call("_spawn_enemy", pos)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.set("speed", 0.0)
		e.set("max_hp", 9999)
		e.set("hp", 9999)

	var guard := 0
	while get_tree().get_nodes_in_group("flame_fx").size() == 0 and guard < 400:
		await get_tree().process_frame
		guard += 1
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	img.save_png(OS.get_environment("TEMP").path_join("flame.png"))
	print("[flame-shot] frames=", guard)
	get_tree().quit()
