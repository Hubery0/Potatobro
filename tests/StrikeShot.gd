extends Node

## 临时：拳套/匕首交替攻击截图。

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("strike_shot.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""
	await _shoot("gauntlet", 60.0, "gauntlet.png")
	await _shoot("daggers", 80.0, "daggers.png")
	get_tree().quit()


func _shoot(kind: String, dist: float, file: String) -> void:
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
	mgr.call("add_weapon", kind, 2)
	main.call("_spawn_enemy", player.global_position + Vector2(dist, 0.0))
	var enemy: Node2D = get_tree().get_nodes_in_group("enemies").back()
	enemy.set("speed", 0.0)
	enemy.set("max_hp", 9999)
	enemy.set("hp", 9999)

	var guard := 0
	while guard < 240:
		await get_tree().process_frame
		guard += 1
		var strikes := get_tree().get_nodes_in_group("melee_strike")
		if strikes.size() > 0 and float(strikes[0].get("_time")) > 0.04:
			break
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	img.save_png(OS.get_environment("TEMP").path_join(file))
	print("[strike-shot] ", file)
	main.free()
	await get_tree().process_frame
