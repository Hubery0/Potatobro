extends Node

## 临时：冰霜弩——减速、冻结、冻结易伤检查。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("frost_test.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""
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
	mgr.call("add_weapon", "frostbow", 4)
	var weapon: Node = mgr.get_children().back()
	_check(String(weapon.get("kind")) == "frostbow", "冰霜弩已注册")

	main.call("_spawn_enemy", player.global_position + Vector2(220.0, 0.0))
	var enemy: Node2D = get_tree().get_nodes_in_group("enemies").back()
	enemy.set("speed", 0.0)
	enemy.set("max_hp", 99999)
	enemy.set("hp", 99999)

	var slow_seen := false
	var frozen_seen := false
	for i in 600:
		await get_tree().process_frame
		if float(enemy.get("_slow_left")) > 0.0:
			slow_seen = true
		if float(enemy.get("_freeze_left")) > 0.0:
			frozen_seen = true
			break
	_check(slow_seen, "冰箭命中减速")
	_check(frozen_seen, "叠满冰霜后冻结")

	if frozen_seen:
		var before: int = int(enemy.get("hp"))
		enemy.take_damage(10)
		await get_tree().process_frame
		var diff: int = before - int(enemy.get("hp"))
		print("[frost] frozen damage 10 -> ", diff)
		_check(diff == 13, "冻结目标受到 30% 额外伤害")

	print("[frost] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[frost] ", "ok   " if condition else "FAIL ", what)
