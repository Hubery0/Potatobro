extends Node

## 临时：火焰喷射器——射程外不喷、火苗尖端能打到。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("flame_range.cfg")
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
	mgr.call("add_weapon", "flame", 2)

	# 只有远处一只怪：不应该喷火
	main.call("_spawn_enemy", player.global_position + Vector2(300.0, 0.0))
	var far: Node2D = get_tree().get_nodes_in_group("enemies").back()
	far.set("speed", 0.0)
	far.set("max_hp", 9999)
	far.set("hp", 9999)
	var sprayed_far := false
	for i in 90:
		await get_tree().process_frame
		if get_tree().get_nodes_in_group("flame_fx").size() > 0:
			sprayed_far = true
	_check(not sprayed_far, "远处目标不空喷")

	# 挪到 100px：应该开喷并掉血
	far.global_position = player.global_position + Vector2(100.0, 0.0)
	var sprayed_near := false
	var far_hp0: int = int(far.get("hp"))
	for i in 60:
		await get_tree().process_frame
		if get_tree().get_nodes_in_group("flame_fx").size() > 0:
			sprayed_near = true
	_check(sprayed_near, "目标进入射程后开喷")
	_check(int(far.get("hp")) < far_hp0, "进入射程后命中")

	# 火苗尖端 vs 更远处：60 目标、128 尖端、170 范围外
	for e in get_tree().get_nodes_in_group("enemies"):
		e.free()
	for i in 10:
		await get_tree().process_frame
	main.call("_spawn_enemy", player.global_position + Vector2(60.0, 0.0))
	var target: Node2D = get_tree().get_nodes_in_group("enemies").back()
	main.call("_spawn_enemy", player.global_position + Vector2(128.0, 0.0))
	var tip: Node2D = get_tree().get_nodes_in_group("enemies").back()
	main.call("_spawn_enemy", player.global_position + Vector2(170.0, 0.0))
	var beyond: Node2D = get_tree().get_nodes_in_group("enemies").back()
	for e in [target, tip, beyond]:
		e.set("speed", 0.0)
		e.set("max_hp", 9999)
		e.set("hp", 9999)
	var tip_hp: int = int(tip.get("hp"))
	var beyond_hp: int = int(beyond.get("hp"))
	for i in 90:
		await get_tree().process_frame
	print("[flame-range] tip ", tip_hp, "->", int(tip.get("hp")), " beyond ", beyond_hp, "->", int(beyond.get("hp")))
	_check(int(tip.get("hp")) < tip_hp, "火苗尖端（128px）能打到")
	_check(int(beyond.get("hp")) == beyond_hp, "火焰外（170px）打不到")

	print("[flame-range] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[flame-range] ", "ok   " if condition else "FAIL ", what)
