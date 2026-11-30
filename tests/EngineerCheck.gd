extends Node

## 临时：工程师（第 6 个角色）——属性、被动、开局炮台。

const Characters := preload("res://scripts/data/Characters.gd")

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("engineer_test.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 5
	Profile.selected_weapon = ""
	_check(Characters.count() == 6, "角色数量为 6")
	var def: Dictionary = Characters.get_def(5)
	_check(String(def.get("name", "")) == "工程师", "第 6 个角色是工程师")
	_check(String(def.get("passive", "")) == "engineer", "角色被动是 engineer")

	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	var player: Node2D = main.get("player")
	var mgr: Node = player.get_node("WeaponManager")
	var visual: Sprite2D = player.get_node_or_null("Visual/Sprite") as Sprite2D
	print("[engineer] hp=", player.max_hp, " armor=", player.armor, " passive=", player.passive,
		" tex=", visual.texture.resource_path if visual != null and visual.texture != null else "?")
	_check(player.max_hp == 110, "初始生命 110")
	_check(player.armor == 1, "+1 护甲")
	_check(String(player.get("passive")) == "engineer", "主场景读取到被动")
	_check(visual != null and visual.texture != null and visual.texture.resource_path.ends_with("Player_6.png"),
		"使用 Player_6 贴图")

	var weapons: Array = mgr.get_children()
	var weapon: Node = weapons[0] if weapons.size() > 0 else null
	_check(weapon != null and String(weapon.get("kind")) == "sentry", "开局武器是哨戒炮")
	_check(weapon != null and int(weapon.get("tier")) == 2, "开局 T2")

	if weapon != null:
		_check(int(weapon.call("_max_turrets")) == 3, "工程师最多 3 台炮台")
		weapon.call("_attack")
		var turrets := get_tree().get_nodes_in_group("sentry")
		_check(turrets.size() == 1, "成功部署炮台")
		if turrets.size() > 0:
			var life: float = float(turrets[0].get("lifetime"))
			print("[engineer] turret lifetime=", life)
			_check(absf(life - (9.0 + 2.0) * 1.3) < 0.01, "炮台持续 +30%")

	print("[engineer] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[engineer] ", "ok   " if condition else "FAIL ", what)
