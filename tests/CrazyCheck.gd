extends Node

## 临时：疯狂模式——模式选择、全武器 T4、不出售武器、每 5 波 BOSS。

const Difficulties := preload("res://scripts/data/Difficulties.gd")

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("crazy_test.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 1
	Profile.selected_character = 0
	Profile.selected_weapon = "can"
	Profile.selected_difficulty = 1

	# 菜单：开始游戏 → 模式页 → 选疯狂 → 角色页
	var menu: Control = (load("res://scenes/Menu.tscn") as PackedScene).instantiate() as Control
	add_child(menu)
	await get_tree().process_frame
	# 模拟上一局留下的自选，开新局必须清空
	Profile.crazy_weapons = ["can", "bone"]
	menu.set("_crazy_picks", ["can", "bone"])
	menu.call("_press_item", 0)
	_check((menu.get("_crazy_picks") as Array).is_empty(), "新一局重置武器自选")
	_check(Profile.crazy_weapons.is_empty(), "旧自选数据已清空")
	_check(String(menu.get("mode")) == "mode", "开始游戏进入模式选择")
	menu.set("_mode_index", 1)
	menu.call("_enter_character_from_mode")
	_check(int(Profile.game_mode) == 1, "选择疯狂模式")
	_check(String(menu.get("mode")) == "character", "模式后进入角色选择")
	menu.call("_enter_weapon")
	menu.set("_crazy_picks", [])
	for i in 3:
		menu.call("_add_crazy_weapon", 0)   # 手枪 x3
	for i in 3:
		menu.call("_add_crazy_weapon", 2)   # 战斧 x3
	var picks: Array = menu.get("_crazy_picks")
	print("[crazy] self picks=", picks)
	_check(picks.size() == 6, "武器页自选 6 把")
	_check(picks.count("can") == 3 and picks.count("bone") == 3, "允许选重复武器")
	menu.call("_remove_crazy_weapon", 0)
	_check(int(menu.get("_crazy_picks").size()) == 5, "右键减掉一把")
	menu.call("_add_crazy_weapon", 0)
	picks = menu.get("_crazy_picks")
	_check(picks.size() == 6, "再补回一把")
	Profile.crazy_weapons = picks.duplicate()
	menu.free()
	await get_tree().process_frame

	Profile.save_profile()
	Profile.crazy_weapons = []
	Profile.load_profile()
	_check(Profile.crazy_weapons.size() == 6, "6 把自选写入/读回存档")
	_check(Profile.crazy_weapons.count("can") == 3, "存档保留重复武器")

	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	var player: Node2D = main.get("player")
	var mgr: Node = player.get_node("WeaponManager")
	var weapons: Array = mgr.get_children()
	var first: Node = weapons[0] if weapons.size() > 0 else null
	print("[crazy] start kind=", first.get("kind") if first != null else "?", " tier=", first.get("tier") if first != null else -1,
		" weapons=", weapons.size())
	_check(bool(main.get("crazy_mode")), "主场景进入疯狂模式")
	_check(weapons.size() == 6, "开局 6 把武器")
	var all_t4 := true
	var kinds: Dictionary = {}
	for w in weapons:
		if int(w.get("tier")) != 4:
			all_t4 = false
		var wkind := String(w.get("kind"))
		kinds[wkind] = int(kinds.get(wkind, 0)) + 1
	_check(all_t4, "6 把武器全部 T4")
	_check(int(kinds.get("can", 0)) == 3 and int(kinds.get("bone", 0)) == 3, "主场景拿到 3 手枪 + 3 战斧")
	_check(kinds.size() == 2, "6 把就是自选的两种武器")

	var bonds: Array = main.get("bonds")
	print("[crazy] bonds=", bonds)
	_check(bonds.size() == 2, "3+3 激活 2 个羁绊")
	var aspd: float = float(player.get("bonus_attack_speed"))
	var dmg: float = float(player.get("bonus_damage"))
	print("[crazy] player aspd=", aspd, " dmg=", dmg)
	_check(aspd > 0.0, "火力压制给攻速")
	_check(dmg > 0.05, "重击给伤害")

	var base_hp: float = float(Difficulties.get_def(Profile.selected_difficulty).get("enemy_hp", 1.0))
	var hp_mult: float = float(main.get("difficulty_def").get("enemy_hp", 1.0))
	print("[crazy] enemy hp mult base=", base_hp, " crazy=", hp_mult)
	_check(hp_mult > base_hp + 0.1, "疯狂模式难度更高")

	var s1: float = float(main.call("_enemy_wave_speed", 1))
	var s10: float = float(main.call("_enemy_wave_speed", 10))
	var s20: float = float(main.call("_enemy_wave_speed", 20))
	print("[crazy] wave speed 1/10/20 = ", s1, " / ", s10, " / ", s20)
	_check(s10 > s1 and s20 > s10, "怪物移速随波数加快")

	for w in [5, 10, 15, 20]:
		_check(bool(main.call("_is_boss_wave", w)), "第 %d 波是 BOSS 波" % w)
	for w in [4, 6, 11]:
		_check(not bool(main.call("_is_boss_wave", w)), "第 %d 波不是 BOSS 波" % w)

	var weapon_offers := 0
	for i in 40:
		var offer: Dictionary = main.call("_make_offer")
		if String(offer.get("type", "")) == "weapon":
			weapon_offers += 1
	_check(weapon_offers == 0, "疯狂模式商店不出售武器（%d）" % weapon_offers)

	# 第 5 波 BOSS 打完继续，不直接通关
	main.set("wave", 5)
	main.set("phase", "wave")
	main.call("_spawn_boss_now", Vector2(1000.0, 300.0))
	var boss: Node2D = main.get("boss")
	print("[crazy] wave5 boss hp=", boss.get("max_hp") if boss != null else -1)
	_check(boss != null and int(boss.get("max_hp")) < 4500, "前期 BOSS 血量有缩放")
	main.call("_on_boss_died")
	_check(String(main.get("phase")) != "won", "第 5 波 BOSS 打完不结束整局")

	print("[crazy] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[crazy] ", "ok   " if condition else "FAIL ", what)
