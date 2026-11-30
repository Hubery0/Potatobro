extends Node

## 渲染冒烟：依次截取战斗、商店、升级三个画面。仅用于开发时检查 UI。

var main: Node2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""
	var packed := load("res://scenes/Main.tscn") as PackedScene
	main = packed.instantiate() as Node2D
	add_child(main)
	main.set("wave", 6)
	main.set("materials", 120)
	var player: Node2D = main.get("player")
	player.set("debug_invincible", true)
	var mgr: Node = player.get_node("WeaponManager")
	mgr.call("add_weapon", "can", 2)
	mgr.call("add_weapon", "fork", 2)
	mgr.call("add_weapon", "shell", 1)
	mgr.call("add_weapon", "bottle", 1)
	main.call("_start_wave")
	for p in [Vector2(980.0, 560.0), Vector2(560.0, 330.0), Vector2(1040.0, 620.0)]:
		main.call("_spawn_enemy", p)

	await get_tree().create_timer(1.2, true).timeout
	await _shot("res://docs/prototype.png")

	main.call("_open_shop")
	await get_tree().create_timer(0.4, true).timeout
	await _shot("res://docs/shop.png")

	var before: int = int(main.get("materials"))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(235.0, 300.0)
	get_viewport().push_input(click)
	await get_tree().create_timer(0.2, true).timeout
	print("[shot] click buy materials ", before, " -> ", int(main.get("materials")))

	main.get("hud").call("close_panels")
	get_tree().paused = false
	main.call("_show_levelup", true)
	await get_tree().create_timer(0.4, true).timeout
	await _shot("res://docs/levelup.png")

	main.get("hud").call("close_panels")
	get_tree().paused = false
	main.set("wave", 20)
	main.call("_start_wave")
	await get_tree().create_timer(2.0, true).timeout
	await _shot("res://docs/boss.png")
	get_tree().quit()


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	# 高 DPI 下窗口可能是 2560x1440，统一压回 1280x720 再存
	if img.get_width() != 1280:
		img.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	img.save_png(path)
	print("[shot] ", path, " ", img.get_size())
