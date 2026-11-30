extends Node

## 临时：冰霜弩战斗截图（冻结 + 冰箭）。

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("frost_shot.cfg")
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
	mgr.call("add_weapon", "frostbow", 4)
	main.call("_spawn_enemy", player.global_position + Vector2(220.0, 0.0))
	var enemy: Node2D = get_tree().get_nodes_in_group("enemies").back()
	enemy.set("speed", 0.0)
	enemy.set("max_hp", 9999)
	enemy.set("hp", 9999)

	var guard := 0
	var frozen := false
	while guard < 600:
		await get_tree().process_frame
		guard += 1
		if float(enemy.get("_freeze_left")) > 0.0:
			frozen = true
			break
	for i in 20:
		await get_tree().process_frame
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	var path := ProjectSettings.globalize_path("res://docs/frostbow.png")
	img.save_png(path)
	print("[frost-shot] ", path, " frozen=", frozen)
	get_tree().quit()
