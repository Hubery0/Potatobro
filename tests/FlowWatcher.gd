extends Node

## 菜单流程冒烟（挂到 root，切换场景时不会被释放）。
## 检查：菜单 → 角色/难度 → 武器 → Main（带选中的开局武器） → 返回菜单。

var _ok: bool = true


func _ready() -> void:
	await get_tree().create_timer(1.0, true).timeout
	var menu := get_tree().current_scene
	_expect(menu != null and menu.scene_file_path == "res://scenes/Menu.tscn", "菜单是启动场景")
	if menu != null:
		menu.call("_press_item", 0)
		await get_tree().create_timer(0.4, true).timeout
		_expect(String(menu.get("mode")) == "mode", "开始游戏先选模式")
		menu.set("_mode_index", 0)
		menu.call("_enter_character_from_mode")
		await get_tree().create_timer(0.4, true).timeout
		_expect(String(menu.get("mode")) == "character", "选模式后进入角色选择")
		menu.call("_set_difficulty", 2)
		menu.call("_enter_weapon")
		await get_tree().create_timer(0.3, true).timeout
		_expect(String(menu.get("mode")) == "weapon", "角色/难度之后进入武器选择")
		menu.call("_set_weapon", 2)
		await get_tree().create_timer(0.2, true).timeout
		menu.call("_start_run")

	await get_tree().create_timer(1.5, true).timeout
	var main := get_tree().current_scene
	_expect(main != null and main.scene_file_path == "res://scenes/Main.tscn", "选完武器进入 Main")
	if main != null:
		var player: Node2D = main.get("player")
		var weapons: Array = player.get_node("WeaponManager").get_children()
		var kinds: Array = []
		for weapon in weapons:
			kinds.append(String(weapon.get("kind")))
		_expect(kinds == ["bone"], "开局武器是选中的战斧（实际 %s）" % [kinds])
		_expect(main.get("difficulty_def").get("level") == 3, "难度 3 生效")
		main.call("_back_to_menu")
		await get_tree().create_timer(1.2, true).timeout
		var back := get_tree().current_scene
		_expect(back != null and back.scene_file_path == "res://scenes/Menu.tscn", "返回菜单回到 Menu")

	print("[flow] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _expect(condition: bool, what: String) -> void:
	if not condition:
		_ok = false
	print("[flow] ", "ok   " if condition else "FAIL ", what)
