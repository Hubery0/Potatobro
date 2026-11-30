extends Node

## 临时：暂停、打击感、波次预览检查。

var _ok := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.save_path = OS.get_environment("TEMP").path_join("feel_test.cfg")
	Profile.manual_aim = false
	Profile.game_mode = 0
	Profile.selected_character = 0
	Profile.selected_weapon = ""
	var main: Node2D = (load("res://scenes/Main.tscn") as PackedScene).instantiate() as Node2D
	add_child(main)
	await get_tree().process_frame
	var hud: Control = main.get("hud")

	var info: Dictionary = main.get("next_wave_info")
	print("[feel] preview=", info)
	_check(info.get("wave") == 2, "开局预览下一波是第 2 波")
	_check((info.get("enemies", []) as Array).size() > 0, "预览里有怪")

	hud.call("pause_game")
	_check(get_tree().paused, "暂停后 tree.paused")
	_check(String(hud.get("mode")) == "pause", "暂停界面打开")
	hud.call("resume")
	_check(not get_tree().paused, "继续后取消暂停")
	_check(String(hud.get("mode")) == "none", "继续后关闭界面")

	main.call("hitstop", 0.08, 0.1)
	print("[feel] dbg after call until=", main.get("_hitstop_until"), " now=", Time.get_ticks_msec(),
		" ts=", Engine.time_scale, " paused=", get_tree().paused)
	_check(Engine.time_scale < 0.2, "顿帧降低 time_scale（%.2f）" % Engine.time_scale)
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < 300:
		await get_tree().process_frame
	print("[feel] dbg after wait until=", main.get("_hitstop_until"), " now=", Time.get_ticks_msec(),
		" ts=", Engine.time_scale, " paused=", get_tree().paused)
	_check(absf(Engine.time_scale - 1.0) < 0.001, "顿帧自动恢复（%.2f）" % Engine.time_scale)

	hud.call("hurt_flash")
	_check(float(hud.get("_hurt_flash")) > 0.5, "受伤红屏触发")

	main.call("feel_hit", true, false)
	_check(Engine.time_scale < 1.0, "暴击触发顿帧")

	main.set("wave", 19)
	main.call("_start_wave")
	var boss_info: Dictionary = main.get("next_wave_info")
	_check(bool(boss_info.get("boss", false)), "第 19 波预览最终 BOSS")
	Engine.time_scale = 1.0

	print("[feel] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _check(condition: bool, what: String) -> void:
	_ok = _ok and condition
	print("[feel] ", "ok   " if condition else "FAIL ", what)
