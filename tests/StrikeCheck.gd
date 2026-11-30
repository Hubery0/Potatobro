extends Node

## 临时：拳套/匕首交替使用左右武器素材检查。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("strike_test.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""
	await _case("gauntlet", 60.0, ["GauntletA.png", "GauntletB.png"], "拳套")
	await _case("daggers", 80.0, ["DaggerA.png", "DaggerB.png"], "匕首")
	print("[strike] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _case(kind: String, dist: float, expected: Array, tag: String) -> void:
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
	mgr.call("add_weapon", kind, 2)
	main.call("_spawn_enemy", player.global_position + Vector2(dist, 0.0))
	var enemy: Node2D = get_tree().get_nodes_in_group("enemies").back()
	enemy.set("speed", 0.0)
	enemy.set("max_hp", 9999)
	enemy.set("hp", 9999)
	var hp0: int = int(enemy.get("hp"))

	var seen: Dictionary = {}
	for i in 120:
		await get_tree().process_frame
		for s in get_tree().get_nodes_in_group("melee_strike"):
			var tex: Texture2D = s.get("texture")
			if tex != null:
				seen[tex.resource_path.get_file()] = true
	print("[strike] ", tag, " textures=", seen.keys(), " hp=", hp0, "->", int(enemy.get("hp")))
	for name in expected:
		_check(seen.has(name), tag + " 用到 " + name)
	_check(int(enemy.get("hp")) < hp0, tag + " 仍然造成伤害")
	main.free()
	await get_tree().process_frame


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[strike] ", "ok   " if condition else "FAIL ", what)
