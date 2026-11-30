extends Node

## 临时：手动模式——鼠标瞄准、左键开火、炮台手动放置但仍自动攻击。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("manual_test.cfg")
	Profile.selected_character = 0
	Profile.selected_weapon = ""

	# 设置持久化
	Profile.manual_aim = true
	Profile.save_profile()
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.load_profile()
	_check(Profile.manual_aim, "手动模式写入/读回存档")

	Profile.manual_aim = true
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

	mgr.call("add_weapon", "sentry", 1)
	var aim: Vector2 = player.global_position + Vector2(210.0, 0.0)
	mgr.set("debug_aim_pos", aim)
	mgr.set("debug_fire_held", 1)
	await get_tree().create_timer(1.8).timeout

	_check(bool(mgr.call("manual")), "管理器的 manual 为 true")
	_check(mgr.call("get_target") == mgr.call("aim_point"), "手动模式目标是瞄准点而不是怪")
	var turrets := get_tree().get_nodes_in_group("sentry")
	print("[manual] turrets=", turrets.size())
	_check(turrets.size() >= 1, "左键手动放置炮台")
	if turrets.size() > 0:
		var turret: Node2D = turrets[0]
		print("[manual] turret dist to aim=", turret.global_position.distance_to(aim))
		_check(turret.global_position.distance_to(aim) < 30.0, "炮台放在鼠标位置")
		# 炮台放好后仍然自动攻击附近敌人
		main.call("_spawn_enemy", turret.global_position + Vector2(130.0, 0.0))
		var enemy: Node2D = get_tree().get_nodes_in_group("enemies").back()
		enemy.set("speed", 0.0)
		enemy.set("max_hp", 9999)
		enemy.set("hp", 9999)
		var hp0: int = int(enemy.get("hp"))
		await get_tree().create_timer(2.5).timeout
		_check(int(enemy.get("hp")) < hp0, "手动放置的炮台仍自动攻击")

	# 手枪朝鼠标射击（向上）
	mgr.call("add_weapon", "can", 1)
	mgr.set("debug_aim_pos", player.global_position + Vector2(0.0, -220.0))
	await get_tree().create_timer(2.0).timeout
	var up_seen := false
	for child in get_children():
		var kind = child.get("kind")
		if kind != null and String(kind) == "can":
			var dir = child.get("direction")
			if dir is Vector2 and dir.y < -0.9:
				up_seen = true
	print("[manual] pistol upward=", up_seen)
	_check(up_seen, "手枪朝鼠标（上方）射击")

	# 自动模式仍然锁最近的怪
	Profile.manual_aim = false
	main.call("_spawn_enemy", player.global_position + Vector2(160.0, 0.0))
	var target_enemy: Node2D = get_tree().get_nodes_in_group("enemies").back()
	target_enemy.set("speed", 0.0)
	await get_tree().create_timer(0.8).timeout
	_check(mgr.call("get_target") == target_enemy, "自动模式目标回到最近的怪")

	print("[manual] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[manual] ", "ok   " if condition else "FAIL ", what)
