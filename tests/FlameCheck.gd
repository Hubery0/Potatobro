extends Node

## 临时：火焰喷射器——锥形命中、点燃跳伤、背后不命中。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("flame_test.cfg")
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

	main.call("_spawn_enemy", player.global_position + Vector2(90.0, 0.0))
	var front: Node2D = get_tree().get_nodes_in_group("enemies").back()
	main.call("_spawn_enemy", player.global_position + Vector2(-120.0, 0.0))
	var back: Node2D = get_tree().get_nodes_in_group("enemies").back()
	for e in [front, back]:
		e.set("speed", 0.0)
		e.set("max_hp", 9999)
		e.set("hp", 9999)
	var front_before: int = int(front.get("hp"))
	var back_before: int = int(back.get("hp"))

	var saw_fx := false
	var saw_burn := false
	for i in 300:
		await get_tree().process_frame
		if get_tree().get_nodes_in_group("flame_fx").size() > 0:
			saw_fx = true
		if float(front.get("_burn_left")) > 0.0:
			saw_burn = true
	var front_after: int = int(front.get("hp")) if is_instance_valid(front) else -1
	var back_after: int = int(back.get("hp")) if is_instance_valid(back) else -1
	print("[flame] front ", front_before, " -> ", front_after, " back ", back_before, " -> ", back_after)
	_check(saw_fx, "喷火特效出现")
	_check(saw_burn, "命中点燃")
	_check(front_after <= front_before - 30, "正面怪吃到直伤+燃烧")
	_check(back_after == back_before, "背后的怪没被喷到")

	print("[flame] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[flame] ", "ok   " if condition else "FAIL ", what)
