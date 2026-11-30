extends Node

## 临时：毒池 / 引力场的地面效果截图。

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("ground_fx.cfg")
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

	var pool: Node2D = (load("res://scenes/PoisonPool.tscn") as PackedScene).instantiate() as Node2D
	pool.radius = 72.0
	pool.damage = 0
	pool.duration = 10.0
	main.add_child(pool)
	pool.global_position = Vector2(740.0, 470.0)

	var field: Node2D = (load("res://scenes/MagnetOrb.tscn") as PackedScene).instantiate() as Node2D
	field.radius = 115.0
	field.field_time = 10.0
	field.tick_damage = 0
	main.add_child(field)
	field.global_position = Vector2(930.0, 400.0)
	field.call("_open_field")

	for i in 40:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	img.save_png(OS.get_environment("TEMP").path_join("ground_fx.png"))
	print("[ground-fx] done")
	get_tree().quit()
