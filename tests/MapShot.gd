extends Node

## 两张地图的截图冒烟：输出 docs/map_1.png、docs/map_2.png（带装饰物）。
##
##   godot --path . res://tests/MapShot.tscn
##   godot --path . res://tests/MapShot.tscn -- --out "D:/shots"
##
## 不会改玩家存档：Profile 的存档路径临时指到系统临时目录。

var out_dir: String = "res://docs"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_parse_args()
	Profile.save_path = OS.get_environment("TEMP").path_join("map_shot.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""

	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	main.get("player").set("debug_invincible", true)
	main.set("wave", 3)
	main.call("_start_wave")

	for idx in 2:
		main.set("_debug_map", idx)
		main.call("_apply_map")
		main.call("_scatter_decorations")
		for i in 20:
			await get_tree().process_frame
		await _shot("map_%d.png" % (idx + 1))
		print("[mapshot] map_%d decorations=%d" % [idx + 1,
			main.get_node("Decorations").get_child_count()])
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
	print("[mapshot] ", path, " ", img.get_size(), " err=", err)
