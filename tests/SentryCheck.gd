extends Node

## 临时：哨戒炮——4 连发、子弹伤害、射速检查。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("sentry_test.cfg")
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
	mgr.call("add_weapon", "sentry", 1)
	main.call("_spawn_enemy", player.global_position + Vector2(150.0, 0.0))
	var enemy: Node2D = get_tree().get_nodes_in_group("enemies").back()
	enemy.set("speed", 0.0)
	enemy.set("max_hp", 99999)
	enemy.set("hp", 99999)

	var ids: Dictionary = {}
	var hp0: int = int(enemy.get("hp"))
	var turret_seen := false
	for i in 240:
		await get_tree().process_frame
		if get_tree().get_nodes_in_group("sentry").size() > 0:
			turret_seen = true
		for b in get_tree().get_nodes_in_group("sentry_bullet"):
			ids[b.get_instance_id()] = true
	var hp1: int = int(enemy.get("hp")) if is_instance_valid(enemy) else -1
	print("[sentry] turret=", turret_seen, " bullets=", ids.size(), " hp ", hp0, "->", hp1)
	_check(turret_seen, "炮台部署")
	_check(ids.size() >= 4, "4 连发（实际 %d 发）" % ids.size())
	_check(hp0 - hp1 >= 4 * 7, "子弹伤害提高（总共 %d）" % (hp0 - hp1))

	if turret_seen:
		var turret: Node2D = get_tree().get_nodes_in_group("sentry")[0]
		var sprite: Sprite2D = turret.get_node_or_null("Sprite") as Sprite2D
		var rot: float = sprite.rotation if sprite != null else 0.0
		print("[sentry] rotation=", rot, " turret_z=", turret.z_index, " player_z=", player.z_index)
		_check(absf(rot - PI * 0.25) < 0.25, "炮口转向右侧目标")
		_check(turret.z_index < player.z_index, "玩家在炮台之上")

	print("[sentry] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[sentry] ", "ok   " if condition else "FAIL ", what)
