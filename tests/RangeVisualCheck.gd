extends Node

## 临时：射程属性变大时，法阵/环绕/近战出拳等可视化范围同步变大。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("range_visual.cfg")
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

	# 法杖：贴图法阵的尺寸必须跟 _radius() 一致，并随 range_mult 放大
	mgr.call("add_weapon", "net", 2)
	await get_tree().process_frame
	await get_tree().process_frame
	var net: Node2D = mgr.call("get_weapon", "net")
	var aura: Sprite2D = net.get("_aura")
	var r0: float = float(net.call("_radius"))
	var s0: float = aura.scale.x if aura != null else 0.0
	print("[range] net r0=", r0, " aura_scale=", s0)
	_check(aura != null and aura.visible, "法阵已显示")
	_check(aura != null and aura.texture != null and aura.texture.resource_path.ends_with("WandAura.png"),
		"法阵使用新贴图")
	_check(absf(s0 - r0 * 2.0 / 512.0) < 0.02, "法阵大小匹配命中半径")
	player.apply_stat("range", 0.6)
	await get_tree().process_frame
	await get_tree().process_frame
	var r1: float = float(net.call("_radius"))
	var s1: float = aura.scale.x
	print("[range] net r1=", r1, " aura_scale=", s1)
	_check(r1 > r0 * 1.5, "法杖射程变大")
	_check(absf(s1 - r1 * 2.0 / 512.0) < 0.03 and s1 > s0, "法阵视觉同步变大")

	# 钉锤：环绕半径跟着 range_mult
	mgr.call("add_weapon", "shell", 2)
	await get_tree().process_frame
	await get_tree().process_frame
	var shell: Node2D = mgr.call("get_weapon", "shell")
	var d0: float = (shell.call("_shell_positions")[0] as Vector2).distance_to(player.global_position)
	player.apply_stat("range", 0.5)
	await get_tree().process_frame
	await get_tree().process_frame
	var d1: float = (shell.call("_shell_positions")[0] as Vector2).distance_to(player.global_position)
	print("[range] shell d0=", d0, " d1=", d1)
	_check(d1 > d0 * 1.2, "钉锤环绕半径同步变大")

	# 拳套：出拳视觉距离跟着 range_mult
	mgr.call("add_weapon", "gauntlet", 2)
	await get_tree().process_frame
	await get_tree().process_frame
	var gauntlet: Node2D = mgr.call("get_weapon", "gauntlet")
	gauntlet.call("_attack")
	await get_tree().process_frame
	var strikes := get_tree().get_nodes_in_group("melee_strike")
	var strike_dist: float = 0.0
	for s in strikes:
		strike_dist = maxf(strike_dist, float(s.get("distance")))
	print("[range] gauntlet strike distance=", strike_dist)
	_check(strike_dist > 50.0, "拳套出拳视觉距离同步变大")

	# 磁力场 / 毒池 / 炮台射程
	mgr.call("add_weapon", "magnet", 2)
	await get_tree().process_frame
	var magnet: Node2D = mgr.call("get_weapon", "magnet")
	magnet.call("_attack")
	await get_tree().process_frame
	var fields := get_tree().get_nodes_in_group("magnet_field")
	_check(fields.size() > 0 and float(fields[0].get("radius")) > 111.0, "引力场半径同步变大")

	mgr.call("add_weapon", "poison", 2)
	await get_tree().process_frame
	var poison: Node2D = mgr.call("get_weapon", "poison")
	poison.call("_attack")
	await get_tree().process_frame
	var shot: Node2D = null
	for child in get_children():
		if child.get("kind") != null and String(child.get("kind")) == "poisonbottle":
			shot = child
			break
	_check(shot != null and float(shot.get("pool_radius")) > 68.0, "毒池半径同步变大")

	mgr.call("add_weapon", "sentry", 2)
	await get_tree().process_frame
	var sentry_w: Node2D = mgr.call("get_weapon", "sentry")
	sentry_w.call("_attack")
	await get_tree().process_frame
	var turrets := get_tree().get_nodes_in_group("sentry")
	_check(turrets.size() > 0 and float(turrets[0].get("range")) > 254.0, "炮台射程同步变大")

	print("[range] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[range] ", "ok   " if condition else "FAIL ", what)
