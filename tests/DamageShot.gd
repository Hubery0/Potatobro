extends Node

## 战斗飘字截图：普通伤害（白）/ 暴击（红）/ 拾取金币（黄），输出 docs/damage.png。
##
##   godot --path . res://tests/DamageShot.tscn
##   godot --path . res://tests/DamageShot.tscn -- --out "D:/shots"

var out_dir: String = "res://docs"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_parse_args()
	Profile.save_path = OS.get_environment("TEMP").path_join("damage_shot.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""

	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	var player: Node2D = main.get("player")
	player.set("debug_invincible", true)
	main.set("wave", 3)
	main.call("_start_wave")
	main.get_node("Decorations").visible = false

	var enemy: Node2D = (load("res://scenes/Enemy.tscn") as PackedScene).instantiate() as Node2D
	enemy.max_hp = 9999
	enemy.hp = 9999
	main.add_child(enemy)
	enemy.global_position = Vector2(930.0, 420.0)

	for i in 12:
		await get_tree().process_frame
	enemy.take_damage(12)
	await get_tree().process_frame
	enemy.take_damage(37, true)
	await get_tree().process_frame

	var pickup: Node2D = (load("res://scenes/Pickup.tscn") as PackedScene).instantiate() as Node2D
	pickup.kind = "material"
	pickup.value = 3
	main.add_child(pickup)
	pickup.global_position = player.global_position

	for i in 6:
		await get_tree().process_frame
	await _shot("damage.png")
	print("[damage] materials=", main.get("materials"),
		" items=", get_tree().get_first_node_in_group("damage_popup").get("_items").size())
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
	print("[damage] ", path, " ", img.get_size(), " err=", err)
