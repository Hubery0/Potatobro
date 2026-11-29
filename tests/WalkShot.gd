extends Node

## 走路动画抓帧：主角原地保持“移动中”速度，连续截图后由外部拼成 GIF。

var main: Node2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var packed := load("res://scenes/Main.tscn") as PackedScene
	main = packed.instantiate() as Node2D
	add_child(main)
	main.set("wave", 6)
	main.set("materials", 120)
	var player: Node2D = main.get("player")
	player.set("debug_invincible", true)
	player.set_physics_process(false)
	player.set("velocity", Vector2(200.0, 0.0))
	player.set("facing", Vector2.RIGHT)
	var mgr: Node = player.get_node("WeaponManager")
	mgr.call("add_weapon", "can", 2)
	mgr.call("add_weapon", "fork", 2)
	mgr.call("add_weapon", "shell", 1)
	mgr.call("add_weapon", "bottle", 1)
	main.call("_start_wave")
	for p in [Vector2(560.0, 330.0), Vector2(980.0, 560.0), Vector2(1040.0, 620.0)]:
		main.call("_spawn_enemy", p)

	await get_tree().create_timer(1.2, true).timeout
	for i in 16:
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		img.save_png("res://docs/walk_%02d.png" % i)
		await get_tree().create_timer(0.07, true).timeout
	get_tree().quit()
