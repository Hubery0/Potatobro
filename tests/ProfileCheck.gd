extends Node

## 存档冒烟：写到临时目录 → 读回 → 检查音量总线。
##
##   godot --headless --path . res://tests/ProfileCheck.tscn
##
## 全程使用系统临时目录里的 profile_test.cfg，不会碰玩家真正的存档。

var _ok: bool = true


func _ready() -> void:
	var profile := get_node("/root/Profile")
	profile.save_path = OS.get_environment("TEMP").path_join("profile_test.cfg")
	profile.best_wave = 9
	profile.best_level = 17
	profile.runs = 3
	profile.wins = 1
	profile.kills = 456
	profile.materials = 789
	profile.music_volume = 0.42
	profile.sfx_volume = 0.66
	profile.fullscreen = false
	_expect(profile.save_profile(), "写盘")

	profile.best_wave = 0
	profile.runs = 0
	profile.music_volume = 1.0
	profile.load_profile()
	_expect(profile.best_wave == 9 and profile.runs == 3 and profile.wins == 1, "读回进度")
	_expect(is_equal_approx(profile.music_volume, 0.42), "读回音量")

	profile.apply_settings()
	var music_db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
	var sfx_db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))
	_expect(absf(music_db - linear_to_db(0.42)) < 0.01, "音乐总线音量")
	_expect(absf(sfx_db - linear_to_db(0.66)) < 0.01, "音效总线音量")

	profile.reset_progress()
	_expect(profile.runs == 0 and profile.best_wave == 0, "重置进度")

	print("[profile] ", "PASS" if _ok else "FAIL")
	get_tree().quit(0 if _ok else 1)


func _expect(condition: bool, what: String) -> void:
	if not condition:
		_ok = false
	print("[profile] ", "ok   " if condition else "FAIL ", what)
