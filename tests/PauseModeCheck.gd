extends Node

## 临时：暂停菜单里切换自动/手动模式。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("pause_mode_test.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""
	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	var hud: Node = main.get("hud")
	for i in 30:
		await get_tree().process_frame
	hud.call("pause_game")
	await get_tree().process_frame
	_check(bool(get_tree().paused), "暂停中")

	var manual_rect: Rect2 = hud.get("_pause_manual_rect")
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = manual_rect.get_center()
	hud.call("_gui_input", ev)
	_check(Profile.manual_aim, "暂停时点击手动")
	_check(bool(get_tree().paused), "切换模式不会取消暂停")

	var auto_rect: Rect2 = hud.get("_pause_auto_rect")
	ev.position = auto_rect.get_center()
	hud.call("_gui_input", ev)
	_check(not Profile.manual_aim, "暂停时点击自动")

	hud.call("resume")
	_check(not bool(get_tree().paused), "继续游戏")
	print("[pause-mode] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[pause-mode] ", "ok   " if condition else "FAIL ", what)
