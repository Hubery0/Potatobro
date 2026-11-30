extends Node

## 临时：新武器（磁力枪/毒液瓶/哨戒炮/火焰）战斗截图。

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("new_weapons_shot.cfg")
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
	for kind in ["magnet", "poison", "sentry", "flame"]:
		mgr.call("add_weapon", kind, 2)
	for pos in [Vector2(930.0, 390.0), Vector2(1000.0, 440.0), Vector2(940.0, 500.0), Vector2(1010.0, 540.0)]:
		main.call("_spawn_enemy", pos)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.set("speed", 0.0)
		e.set("max_hp", 9999)
		e.set("hp", 9999)

	var guard := 0
	var field_seen := false
	var pool_seen := false
	while guard < 600:
		await get_tree().process_frame
		guard += 1
		if get_tree().get_nodes_in_group("magnet_field").size() > 0:
			field_seen = true
		if get_tree().get_nodes_in_group("poison_pool").size() > 0:
			pool_seen = true
		if field_seen and pool_seen:
			break
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	var path := ProjectSettings.globalize_path("res://docs/weapons_new.png")
	img.save_png(path)
	print("[new-shot] ", path, " field=", field_seen, " pool=", pool_seen)
	get_tree().quit()
