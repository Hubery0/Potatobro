extends Node

## 刷怪预警 + 远程光球截图：输出 docs/spawn.png。
##
##   godot --path . res://tests/SpawnShot.tscn
##   godot --path . res://tests/SpawnShot.tscn -- --out "D:/shots"

var out_dir: String = "res://docs"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_parse_args()
	Profile.save_path = OS.get_environment("TEMP").path_join("spawn_shot.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""

	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	main.get("player").set("debug_invincible", true)
	main.set("wave", 8)
	main.call("_start_wave")

	# 三个 × 预警（拉长一点，方便截图时还在闪）
	for pos in [Vector2(470.0, 300.0), Vector2(1100.0, 250.0), Vector2(470.0, 690.0)]:
		main.call("_queue_spawn", pos)
	for mark in get_tree().get_nodes_in_group("spawn_mark"):
		mark.set("delay", 1.4)

	# 一只正在蓄力的远程怪（眼魔）
	var enemy: Node2D = (load("res://scenes/Enemy.tscn") as PackedScene).instantiate() as Node2D
	enemy.max_hp = 999
	enemy.hp = 999
	enemy.speed = 30.0
	enemy.contact_damage = 5
	enemy.shot_enabled = true
	enemy.shot_damage = 10
	enemy.shot_cooldown = 2.5
	enemy.shot_range = 520.0
	enemy.shot_speed = 245.0
	enemy.shot_windup = 0.5
	enemy.prefer_distance = 250.0
	enemy.anim_hop = 4.0
	enemy.anim_float = 3.0
	main.add_child(enemy)
	enemy.global_position = Vector2(1060.0, 400.0)
	var sprite := enemy.get_node("Sprite") as Sprite2D
	sprite.texture = load("res://assets/game/sprites/Enemies/Enemy_9.png")
	sprite.scale = Vector2(0.6, 0.6)
	enemy.set("_shot_cd", 0.0)

	# 一颗已经在飞的红球
	var orb: Node2D = (load("res://scenes/EnemyOrb.tscn") as PackedScene).instantiate() as Node2D
	orb.set("speed", 150.0)
	orb.set("direction", Vector2(-1.0, 0.0))
	orb.set("lifetime", 10.0)
	main.add_child(orb)
	orb.global_position = Vector2(960.0, 330.0)

	for i in 26:
		await get_tree().process_frame
	await _shot("spawn.png")
	print("[spawnshot] enemies=", get_tree().get_nodes_in_group("enemies").size(),
		" orbs=", get_tree().get_nodes_in_group("enemy_orb").size())
	get_tree().quit()


func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	var i: int = 0
	while i < args.size():
		if String(args[i]) == "--out" and i + 1 < args.size():
			out_dir = String(args[i + 1])
			i += 2
			continue
		i += 1


func _shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path := out_dir.path_join(file)
	if out_dir.begins_with("res://"):
		path = ProjectSettings.globalize_path(path)
	var err := img.save_png(path)
	if err != OK:
		push_warning("截图写入失败：%s（错误码 %d）" % [path, err])
	print("[spawnshot] ", path, " ", img.get_size(), " err=", err)
