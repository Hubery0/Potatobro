extends Node

## 存档与设置（自动加载，全局名 `Profile`）。
##
## - 进度：最高波次、通关次数、累计击杀等，显示在菜单「进度」面板。
## - 设置：音乐/音效音量、全屏，显示在菜单「设置」面板。
##
## 数据保存在 user://profile.cfg（Windows 下是
## %APPDATA%\Godot\app_userdata\Potatobro\profile.cfg），删掉它等于清空记录。
## 音量通过独立的 Music / SFX 总线路由，滑块拖动时能实时听到变化。

const SAVE_PATH := "user://profile.cfg"
const VERSION := "1.0.3"
const LEGACY_FOLDER := "TrashDweller"

const BUS_MUSIC := "Music"
const BUS_SFX := "SFX"

var save_path: String = SAVE_PATH

# ---- 进度 ----
var best_wave: int = 0
var best_level: int = 1
var runs: int = 0
var wins: int = 0
var kills: int = 0
var materials: int = 0

# ---- 本局选择 ----
var selected_character: int = 0
var selected_difficulty: int = 1
var selected_weapon: String = ""
var last_map: int = 0
## 0 = 闯关模式（完整玩法），1 = 疯狂模式（自选 6 把满级武器、只升属性、每 5 波 BOSS）。
var game_mode: int = 0
## 疯狂模式自选的 6 把武器（kind）。
var crazy_weapons: Array = []

# ---- 设置 ----
var music_volume: float = 0.7
var sfx_volume: float = 0.8
var fullscreen: bool = false
## 手动模式：鼠标瞄准、左键攻击；炮台改为左键放置（炮台仍自动攻击）。
var manual_aim: bool = false

var is_loaded: bool = false


func _ready() -> void:
	_ensure_bus(BUS_MUSIC)
	_ensure_bus(BUS_SFX)
	_migrate_legacy_profile()
	load_profile()
	apply_settings()


## 游戏从 TrashDweller 改名成 Potatobro 后，user:// 目录也跟着变了；
## 首次启动时把旧目录里的存档复制过来，避免丢进度。
func _migrate_legacy_profile() -> void:
	if FileAccess.file_exists(save_path):
		return
	var legacy := OS.get_user_data_dir().get_base_dir().path_join(LEGACY_FOLDER).path_join("profile.cfg")
	if not FileAccess.file_exists(legacy):
		return
	var data := FileAccess.get_file_as_bytes(legacy)
	if data.is_empty():
		return
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		return
	file.store_buffer(data)
	file.close()


# ---------------- 读取 / 保存 ----------------

func load_profile() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		is_loaded = false
		return
	is_loaded = true
	best_wave = int(cfg.get_value("progress", "best_wave", 0))
	best_level = int(cfg.get_value("progress", "best_level", 1))
	runs = int(cfg.get_value("progress", "runs", 0))
	wins = int(cfg.get_value("progress", "wins", 0))
	kills = int(cfg.get_value("progress", "kills", 0))
	materials = int(cfg.get_value("progress", "materials", 0))
	selected_character = int(cfg.get_value("run", "selected_character", 0))
	selected_difficulty = int(cfg.get_value("run", "selected_difficulty", 1))
	selected_weapon = String(cfg.get_value("run", "selected_weapon", ""))
	last_map = int(cfg.get_value("run", "last_map", 0))
	game_mode = clampi(int(cfg.get_value("run", "game_mode", 0)), 0, 1)
	crazy_weapons.clear()
	var raw_weapons = cfg.get_value("run", "crazy_weapons", [])
	if raw_weapons is Array:
		for kind in raw_weapons:
			var k := String(kind)
			if k != "" and not crazy_weapons.has(k) and crazy_weapons.size() < 6:
				crazy_weapons.append(k)
	music_volume = clampf(float(cfg.get_value("settings", "music_volume", 0.7)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("settings", "sfx_volume", 0.8)), 0.0, 1.0)
	fullscreen = bool(cfg.get_value("settings", "fullscreen", false))
	manual_aim = bool(cfg.get_value("settings", "manual_aim", false))


func save_profile() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "best_wave", best_wave)
	cfg.set_value("progress", "best_level", best_level)
	cfg.set_value("progress", "runs", runs)
	cfg.set_value("progress", "wins", wins)
	cfg.set_value("progress", "kills", kills)
	cfg.set_value("progress", "materials", materials)
	cfg.set_value("run", "selected_character", selected_character)
	cfg.set_value("run", "selected_difficulty", selected_difficulty)
	cfg.set_value("run", "selected_weapon", selected_weapon)
	cfg.set_value("run", "last_map", last_map)
	cfg.set_value("run", "game_mode", game_mode)
	cfg.set_value("run", "crazy_weapons", crazy_weapons)
	cfg.set_value("settings", "music_volume", music_volume)
	cfg.set_value("settings", "sfx_volume", sfx_volume)
	cfg.set_value("settings", "fullscreen", fullscreen)
	cfg.set_value("settings", "manual_aim", manual_aim)
	cfg.set_value("meta", "version", VERSION)
	var err := cfg.save(save_path)
	if err == OK:
		is_loaded = true
	else:
		push_warning("存档写入失败：%s（错误码 %d）" % [save_path, err])
	return err == OK


# ---------------- 进度 ----------------

func record_run(wave_num: int, level_num: int, won: bool, kill_count: int, gained: int) -> void:
	runs += 1
	if won:
		wins += 1
	kills += maxi(kill_count, 0)
	materials += maxi(gained, 0)
	best_wave = maxi(best_wave, wave_num)
	best_level = maxi(best_level, level_num)
	save_profile()


func reset_progress() -> void:
	best_wave = 0
	best_level = 1
	runs = 0
	wins = 0
	kills = 0
	materials = 0
	save_profile()


# ---------------- 设置 ----------------

func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume(BUS_MUSIC, music_volume)


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume(BUS_SFX, sfx_volume)


func toggle_fullscreen() -> void:
	fullscreen = not fullscreen
	apply_fullscreen()


func apply_settings() -> void:
	_apply_bus_volume(BUS_MUSIC, music_volume)
	_apply_bus_volume(BUS_SFX, sfx_volume)
	apply_fullscreen()


func apply_fullscreen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var target := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != target:
		DisplayServer.window_set_mode(target)


func _apply_bus_volume(bus_name: String, value: float) -> void:
	var idx := _ensure_bus(bus_name)
	if idx < 0:
		return
	AudioServer.set_bus_mute(idx, value <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(value, 0.001)))


func _ensure_bus(bus_name: String) -> int:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		return idx
	AudioServer.add_bus()
	idx = AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")
	return idx
