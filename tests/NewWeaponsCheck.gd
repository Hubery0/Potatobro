extends Node

## 临时：5 把新武器（拳套/匕首/毒瓶/磁力枪/哨戒炮）检查。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("new_weapons_test.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""
	await _melee_case("gauntlet", 60.0, 200.0, "拳套")
	await _melee_case("daggers", 80.0, 200.0, "匕首")
	await _poison_case()
	await _magnet_case()
	await _sentry_case()
	print("[new] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _make_main() -> Node2D:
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
	return main


func _spawn(main: Node2D, pos: Vector2) -> Node2D:
	main.call("_spawn_enemy", pos)
	var e: Node2D = get_tree().get_nodes_in_group("enemies").back()
	e.set("speed", 0.0)
	e.set("max_hp", 9999)
	e.set("hp", 9999)
	return e


func _melee_case(kind: String, near_dist: float, far_dist: float, tag: String) -> void:
	var main := _make_main()
	var player: Node2D = main.get("player")
	var mgr: Node = player.get_node("WeaponManager")
	mgr.call("add_weapon", kind, 2)
	var near := _spawn(main, player.global_position + Vector2(near_dist, 0.0))
	var far := _spawn(main, player.global_position + Vector2(-far_dist, 0.0))
	var near_hp: int = int(near.get("hp"))
	var far_hp: int = int(far.get("hp"))
	for i in 90:
		await get_tree().process_frame
	var near_now: int = int(near.get("hp")) if is_instance_valid(near) else -1
	var far_now: int = int(far.get("hp")) if is_instance_valid(far) else -1
	print("[new] ", tag, " near ", near_hp, "->", near_now, " far ", far_hp, "->", far_now)
	_check(near_now < near_hp, tag + " 命中近处")
	_check(far_now == far_hp, tag + " 没打到背后")
	main.free()
	await get_tree().process_frame


func _poison_case() -> void:
	var main := _make_main()
	var player: Node2D = main.get("player")
	var mgr: Node = player.get_node("WeaponManager")
	mgr.call("add_weapon", "poison", 2)
	var enemy := _spawn(main, player.global_position + Vector2(200.0, 0.0))
	var hp0: int = int(enemy.get("hp"))
	var pool_seen := false
	for i in 240:
		await get_tree().process_frame
		if get_tree().get_nodes_in_group("poison_pool").size() > 0:
			pool_seen = true
	var hp1: int = int(enemy.get("hp")) if is_instance_valid(enemy) else -1
	print("[new] poison hp ", hp0, "->", hp1, " pool=", pool_seen)
	_check(pool_seen, "毒瓶留下毒池")
	_check(hp1 < hp0 - 5, "毒池造成持续伤害")
	main.free()
	await get_tree().process_frame


func _magnet_case() -> void:
	var main := _make_main()
	var player: Node2D = main.get("player")
	var mgr: Node = player.get_node("WeaponManager")
	mgr.call("add_weapon", "magnet", 2)
	var enemy := _spawn(main, player.global_position + Vector2(210.0, 0.0))
	var start: float = enemy.global_position.distance_to(player.global_position)
	var field_seen := false
	for i in 180:
		await get_tree().process_frame
		if get_tree().get_nodes_in_group("magnet_field").size() > 0:
			field_seen = true
	var end: float = enemy.global_position.distance_to(player.global_position)
	print("[new] magnet ", start, "->", end, " field=", field_seen)
	_check(field_seen, "磁力场展开")
	_check(end < start - 20.0, "敌人被吸近")
	main.free()
	await get_tree().process_frame


func _sentry_case() -> void:
	var main := _make_main()
	var player: Node2D = main.get("player")
	var mgr: Node = player.get_node("WeaponManager")
	mgr.call("add_weapon", "sentry", 2)
	var enemy := _spawn(main, player.global_position + Vector2(150.0, 0.0))
	var hp0: int = int(enemy.get("hp"))
	var turret_seen := false
	for i in 180:
		await get_tree().process_frame
		if get_tree().get_nodes_in_group("sentry").size() > 0:
			turret_seen = true
	var hp1: int = int(enemy.get("hp")) if is_instance_valid(enemy) else -1
	print("[new] sentry hp ", hp0, "->", hp1, " turret=", turret_seen)
	_check(turret_seen, "哨戒炮部署")
	_check(hp1 < hp0, "炮台自动射击")
	main.free()
	await get_tree().process_frame


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[new] ", "ok   " if condition else "FAIL ", what)
