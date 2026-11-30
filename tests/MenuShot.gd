extends Node

## 菜单渲染冒烟：截取主菜单、设置、进度、制作人名单四张图。
##
##   godot --path . res://tests/MenuShot.tscn
##   godot --path . res://tests/MenuShot.tscn -- --out "D:/shots"   # 换输出目录
##
## 默认写到 res://docs/。截图时用的示例进度只放在内存里，不会写进存档。

var out_dir: String = "res://docs"

var menu: Control
var _backup: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.manual_aim = false
	Profile.game_mode = 0
	_parse_args()

	await get_tree().process_frame
	menu = (load("res://scenes/Menu.tscn") as PackedScene).instantiate() as Control
	get_tree().root.add_child(menu)
	_use_demo_progress()

	await get_tree().create_timer(1.0, true).timeout
	menu.set("_sel", 0)
	await get_tree().process_frame
	await _shot("menu.png")

	menu.set("mode", "mode")
	menu.set("_mode_index", 1)
	await get_tree().create_timer(0.4, true).timeout
	await _shot("menu_mode.png")

	menu.set("mode", "character")
	menu.set("_char_index", 1)
	await get_tree().create_timer(0.4, true).timeout
	await _shot("menu_character.png")

	menu.set("mode", "weapon")
	menu.set("_weapon_index", 15)
	await get_tree().create_timer(0.4, true).timeout
	await _shot("menu_weapon.png")

	Profile.game_mode = 1
	menu.set("mode", "weapon")
	menu.set("_weapon_index", 0)
	menu.set("_crazy_picks", ["can", "bottle", "bone", "fork", "net", "battery"])
	await get_tree().create_timer(0.4, true).timeout
	await _shot("menu_weapon_crazy.png")
	Profile.game_mode = 0

	menu.set("mode", "settings")
	await get_tree().create_timer(0.4, true).timeout
	await _shot("menu_settings.png")

	menu.set("mode", "progress")
	await get_tree().create_timer(0.4, true).timeout
	await _shot("menu_progress.png")

	menu.set("mode", "credits")
	await get_tree().create_timer(0.4, true).timeout
	await _shot("menu_credits.png")

	_restore_progress()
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


func _use_demo_progress() -> void:
	_backup = {
		"best_wave": Profile.best_wave,
		"best_level": Profile.best_level,
		"runs": Profile.runs,
		"wins": Profile.wins,
		"kills": Profile.kills,
		"materials": Profile.materials,
	}
	Profile.best_wave = 13
	Profile.best_level = 22
	Profile.runs = 7
	Profile.wins = 1
	Profile.kills = 842
	Profile.materials = 3120


func _restore_progress() -> void:
	for key in _backup:
		Profile.set(String(key), _backup[key])


func _shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path := out_dir.path_join(file)
	if out_dir.begins_with("res://"):
		path = ProjectSettings.globalize_path(path)
	var err := img.save_png(path)
	if err != OK:
		push_warning("截图写入失败：%s（错误码 %d），可以加 -- --out <可写目录>" % [path, err])
	print("[menu-shot] ", path, " ", img.get_size(), " err=", err)
