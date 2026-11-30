extends Node

## 临时：哨戒炮——旋转炮口、落地阴影、玩家在炮台之上。

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("sentry_shot.cfg")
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
	mgr.call("add_weapon", "sentry", 2)
	main.call("_spawn_enemy", player.global_position + Vector2(170.0, 0.0))
	var enemy: Node2D = get_tree().get_nodes_in_group("enemies").back()
	enemy.set("speed", 0.0)
	enemy.set("max_hp", 9999)
	enemy.set("hp", 9999)

	for i in 90:
		await get_tree().process_frame
	var turrets := get_tree().get_nodes_in_group("sentry")
	if turrets.size() > 0:
		player.global_position = (turrets[0] as Node2D).global_position
	for i in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	img.save_png(OS.get_environment("TEMP").path_join("sentry.png"))
	print("[sentry-shot] turrets=", turrets.size())
	get_tree().quit()
