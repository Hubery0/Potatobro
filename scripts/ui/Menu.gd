extends Control

## 主菜单（全 CanvasItem 自绘，风格与 scripts/ui/HUD.gd 一致）。
##
## 布局：顶部大标题「土豆兄弟」、中间拿双枪的土豆、底部一排
## 「开始游戏 / 设置 / 进度 / 退出」，右下角版本号。
## 背景是程序生成的洞窟：暖色灯光 + 岩壁边框 + 雾 + 怪物剪影。
##
## - 鼠标点按 + 方向键/Enter 都能操作，Esc 返回上一层。
## - 「开始游戏」先进入「角色选择」，选定角色后淡出进入 scenes/Main.tscn。
## - 设置/进度读写 Profile 自动加载（scripts/Profile.gd）。
## - 想换成自己的游戏名：改 TITLE_MAIN / TITLE_ACCENT；英文会自动用 Bake Soda 字体。
## - 想用自己的背景图：把干净 PNG 放到 MENU_BG 路径，会自动铺满并压暗。

const Characters := preload("res://scripts/data/Characters.gd")
const Bonds := preload("res://scripts/data/Bonds.gd")
const Difficulties := preload("res://scripts/data/Difficulties.gd")
const WeaponManagerScript := preload("res://scripts/WeaponManager.gd")
const WeaponScript := preload("res://scripts/weapons/Weapon.gd")

## 开局武器列表（顺序即界面顺序）与说明。
const WEAPON_ORDER: Array = ["can", "bottle", "bone", "fork", "net", "battery", "tire", "shell", "boomerang", "frostbow", "flame", "magnet", "gauntlet", "daggers", "poison", "sentry"]
const WEAPON_MELEE: Array = ["bone", "fork", "net", "tire", "shell"]
## 钉锤走的是每 0.6 秒一圈的判定，base_interval 是占位值，界面上单独显示。
const WEAPON_INTERVAL_OVERRIDE: Dictionary = {"shell": 0.6}
const WEAPON_DESC: Dictionary = {
	"can": "单发点射，稳定可靠",
	"bottle": "扇形霰弹，近身爆发",
	"bone": "回旋战斧，穿透回头",
	"fork": "大范围挥砍，多段伤害",
	"net": "周身法阵，减速敌人",
	"battery": "连锁闪电，跳跃多个目标",
	"tire": "弹射电锯，撞墙反弹",
	"shell": "环绕钉锤，贴身碾压",
	"boomerang": "去程/回程都带伤害，空中高速旋转",
	"frostbow": "命中减速，叠满冻结，冻结目标受额外伤害",
	"flame": "短距锥形火焰，命中点燃",
	"magnet": "发射引力球，把怪吸到一起",
	"gauntlet": "贴脸快速连拳，附带击退",
	"daggers": "极快短刺，暴击率更高",
	"poison": "投掷毒瓶，留下持续伤害毒池",
	"sentry": "部署自动炮台，最多同时 2 台",
}

const TITLE_MAIN := "马铃薯"
const TITLE_ACCENT := "哥们"
const TITLE_SIZE := 164
const TITLE_BASELINE := 222.0

const GAME_SCENE := "res://scenes/Main.tscn"

const SCREEN := Vector2(1280.0, 720.0)
const SCREEN_RECT := Rect2(0.0, 0.0, 1280.0, 720.0)

const MENU_ITEMS: Array = ["开始游戏", "设置", "进度", "退出"]
const CREDITS_INDEX := 4

const BTN_W := 232.0
const BTN_H := 62.0
const BTN_GAP := 16.0
const BTN_Y := 592.0

const SETTINGS_PANEL := Rect2(280.0, 130.0, 720.0, 470.0)
const PROGRESS_PANEL := Rect2(250.0, 80.0, 780.0, 570.0)
const CREDITS_PANEL := Rect2(320.0, 150.0, 640.0, 420.0)

## 角色选择：左边大卡片、右边纪录卡片、底部角色格。
const CHAR_CARD := Rect2(80.0, 140.0, 636.0, 330.0)
const CHAR_INFO := Rect2(736.0, 140.0, 464.0, 330.0)
const CHAR_GRID_Y := 500.0
const CHAR_TILE := 126.0
const CHAR_GAP := 16.0

const FADE_TIME := 0.3
const MUSIC_DB := -12.0

const POTATO_TEX := "res://assets/game/sprites/Players/Player_1.png"
const PISTOL_TEX := "res://assets/game/sprites/Weapons/Range/WeaponPistol.png"
const SHADOW_TEX := "res://assets/game/sprites/shadow.png"
const ENEMY_DIR := "res://assets/game/sprites/Enemies/"

## 可选：想用自己的背景图，把干净的 PNG（不要带按钮/文字）放到这个路径，
## 菜单会自动铺满并压暗；文件不存在时使用下面的程序化洞窟背景。
const MENU_BG := "res://assets/game/sprites/MenuBG.png"

const C_BG := Color(0.075, 0.065, 0.055)
const C_ROCK := Color(0.038, 0.03, 0.024)
const C_ROCK_EDGE := Color(0.16, 0.125, 0.095)
const C_CREAM := Color(0.95, 0.92, 0.86)
const C_ACCENT := Color(1.0, 0.79, 0.36)
const C_RED := Color(0.88, 0.18, 0.13)
const C_BTN_TEXT := Color(0.97, 0.95, 0.91)

## 标题逐字参数：轻微歪扭 + 高低错落，模仿手写 logo。
const LETTER_ROT: Array = [-2.2, 1.6, -1.4, 2.0]
const LETTER_DY: Array = [3.0, -4.0, 2.0, -3.0]

## 背景剪影：贴图名、位置、缩放、角度、透明度。
var _bg_entries: Array = [
	{"tex": "Enemy_3.png", "pos": Vector2(150.0, 120.0), "scale": 2.4, "rot": -0.35, "alpha": 0.11},
	{"tex": "Enemy_1.png", "pos": Vector2(330.0, 70.0), "scale": 1.7, "rot": 0.18, "alpha": 0.09},
	{"tex": "Enemy_7.png", "pos": Vector2(470.0, 150.0), "scale": 1.4, "rot": -0.5, "alpha": 0.07},
	{"tex": "Enemy_8.png", "pos": Vector2(640.0, 60.0), "scale": 2.8, "rot": 0.3, "alpha": 0.06},
	{"tex": "Enemy_5.png", "pos": Vector2(880.0, 120.0), "scale": 2.1, "rot": -0.2, "alpha": 0.09},
	{"tex": "Enemy_9.png", "pos": Vector2(1060.0, 60.0), "scale": 1.6, "rot": 0.42, "alpha": 0.08},
	{"tex": "Enemy_3.png", "pos": Vector2(1195.0, 160.0), "scale": 2.3, "rot": -0.28, "alpha": 0.11},
	{"tex": "Enemy_6.png", "pos": Vector2(60.0, 330.0), "scale": 2.6, "rot": 0.24, "alpha": 0.1},
	{"tex": "Enemy_5.png", "pos": Vector2(120.0, 505.0), "scale": 1.8, "rot": -0.4, "alpha": 0.08},
	{"tex": "Enemy_2.png", "pos": Vector2(40.0, 640.0), "scale": 2.0, "rot": 0.12, "alpha": 0.09},
	{"tex": "Enemy_7.png", "pos": Vector2(230.0, 700.0), "scale": 2.3, "rot": -0.22, "alpha": 0.07},
	{"tex": "Enemy_6.png", "pos": Vector2(440.0, 730.0), "scale": 1.9, "rot": 0.35, "alpha": 0.06},
	{"tex": "Enemy_3.png", "pos": Vector2(640.0, 760.0), "scale": 2.6, "rot": -0.1, "alpha": 0.07},
	{"tex": "Enemy_9.png", "pos": Vector2(860.0, 740.0), "scale": 2.2, "rot": 0.26, "alpha": 0.06},
	{"tex": "Enemy_2.png", "pos": Vector2(1060.0, 700.0), "scale": 2.0, "rot": -0.3, "alpha": 0.07},
	{"tex": "Enemy_8.png", "pos": Vector2(1245.0, 640.0), "scale": 2.2, "rot": 0.2, "alpha": 0.1},
	{"tex": "Enemy_3.png", "pos": Vector2(1265.0, 380.0), "scale": 2.1, "rot": -0.34, "alpha": 0.1},
	{"tex": "Enemy_1.png", "pos": Vector2(1215.0, 500.0), "scale": 1.5, "rot": 0.5, "alpha": 0.08},
]

var mode: String = "main"

var _font: Font
var _font_cjk: Font
var _potato: Texture2D
var _pistol: Texture2D
var _shadow: Texture2D
var _bg_image: Texture2D = null
var _bg_textures: Dictionary = {}
var _blob: GradientTexture2D
var _glow: GradientTexture2D
var _warm: GradientTexture2D
var _vignette: GradientTexture2D

var _btn_style: StyleBoxFlat
var _btn_hot_style: StyleBoxFlat
var _panel_style: StyleBoxFlat
var _card_style: StyleBoxFlat
var _track_style: StyleBoxFlat
var _tile_sel_style: StyleBoxFlat
var _diff_style: StyleBoxFlat
var _diff_hover_style: StyleBoxFlat

var _buttons: Array[Rect2] = []
var _credits_rect := Rect2()
var _settings_back := Rect2()
var _progress_back := Rect2()
var _progress_reset := Rect2()
var _credits_back := Rect2()
var _music_slider := Rect2()
var _sfx_slider := Rect2()
var _fullscreen_rect := Rect2()
var _manual_rect := Rect2()
var _stat_rects: Array[Rect2] = []

var _char_index: int = 0
var _difficulty: int = 1
var _weapon_index: int = 0
var _crazy_picks: Array = []
var _char_rects: Array[Rect2] = []
var _diff_rects: Array[Rect2] = []
var _weapon_tiles: Array[Rect2] = []
var _weapon_data: Dictionary = {}
var _weapon_icons: Dictionary = {}
var _char_back := Rect2()
var _char_start := Rect2()
var _weapon_back := Rect2()
var _weapon_start := Rect2()
var _char_textures: Dictionary = {}

var _mode_index: int = 0
var _mode_cards: Array[Rect2] = []
var _mode_start := Rect2()
var _mode_back := Rect2()

var _rock_top := PackedVector2Array()
var _rock_bottom := PackedVector2Array()
var _rock_left := PackedVector2Array()
var _rock_right := PackedVector2Array()

var _time: float = 0.0
var _intro: float = 1.0
var _fade: float = 0.0
var _pending: String = ""

var _sel: int = 0
var _mouse := Vector2.ZERO
var _last_mouse := Vector2(-1.0, -1.0)
var _drag: String = ""
var _reset_confirm: bool = false
var _reset_confirm_left: float = 0.0

var _ui_sfx: AudioStreamPlayer
var _music: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_setup_font()
	_setup_textures()
	_setup_styles()
	_layout()
	_build_weapon_data()
	_build_rock_frame()
	_setup_audio()
	queue_redraw()


# ---------------- 初始化 ----------------

func _setup_font() -> void:
	var sys := SystemFont.new()
	sys.font_names = PackedStringArray([
		"Microsoft YaHei", "Microsoft YaHei UI", "SimHei", "Noto Sans CJK SC", "sans-serif"
	])
	var bold := SystemFont.new()
	bold.font_names = sys.font_names
	bold.font_weight = 700
	bold.fallbacks = [sys]
	_font_cjk = bold

	var baked := load("res://assets/game/font/Bake Soda.otf") as FontFile
	if baked != null:
		baked.fallbacks = [bold]
		_font = baked
	else:
		_font = bold


func _setup_textures() -> void:
	_potato = load(POTATO_TEX) as Texture2D
	_pistol = load(PISTOL_TEX) as Texture2D
	_shadow = load(SHADOW_TEX) as Texture2D
	_blob = _radial_texture(Color(1, 1, 1, 1), Color(1, 1, 1, 0), Vector2(0.5, 0.5), 0.5)
	_glow = _radial_texture(Color(0.98, 0.78, 0.52, 0.34), Color(0.98, 0.78, 0.52, 0.0), Vector2(0.5, 0.5), 0.55)
	_warm = _radial_texture(Color(1.0, 0.72, 0.38, 0.36), Color(1.0, 0.72, 0.38, 0.0), Vector2(0.5, 0.5), 0.5)
	_vignette = _three_stop_texture(
		PackedFloat32Array([0.0, 0.42, 1.0]),
		PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.05), Color(0, 0, 0, 0.88)]),
		Vector2(0.5, 0.5), 0.85)
	for entry in _bg_entries:
		var file := String(entry.tex)
		if not _bg_textures.has(file):
			_bg_textures[file] = load(ENEMY_DIR + file) as Texture2D
	for character in Characters.ALL:
		var path := String(character.tex)
		if not _char_textures.has(path):
			_char_textures[path] = load(path) as Texture2D
	if ResourceLoader.exists(MENU_BG):
		_bg_image = load(MENU_BG) as Texture2D


func _radial_texture(inner: Color, outer: Color, center: Vector2, radius: float) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, inner)
	gradient.set_color(1, outer)
	return _texture_from_gradient(gradient, center, radius)


func _three_stop_texture(offsets: PackedFloat32Array, colors: PackedColorArray,
		center: Vector2, radius: float) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = offsets
	gradient.colors = colors
	return _texture_from_gradient(gradient, center, radius)


func _texture_from_gradient(gradient: Gradient, center: Vector2, radius: float) -> GradientTexture2D:
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.width = 512
	tex.height = 512
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = center
	tex.fill_to = center + Vector2(radius, 0.0)
	return tex


func _setup_styles() -> void:
	_btn_style = _style(Color(0.165, 0.15, 0.135, 0.97), Color(0.72, 0.19, 0.15), 14)
	_btn_style.set_border_width_all(3)
	_btn_style.shadow_color = Color(0, 0, 0, 0.5)
	_btn_style.shadow_size = 6
	_btn_style.shadow_offset = Vector2(0, 4)
	_btn_hot_style = _style(Color(0.3, 0.255, 0.21, 1.0), Color(1.0, 0.46, 0.3), 14)
	_btn_hot_style.set_border_width_all(3)
	_btn_hot_style.shadow_color = Color(1.0, 0.35, 0.18, 0.45)
	_btn_hot_style.shadow_size = 16
	_panel_style = _style(Color(0.1, 0.088, 0.076, 0.98), Color(0.42, 0.34, 0.26, 0.9), 18)
	_panel_style.set_border_width_all(2)
	_panel_style.shadow_color = Color(0, 0, 0, 0.55)
	_panel_style.shadow_size = 18
	_card_style = _style(Color(0.15, 0.135, 0.12, 1.0), Color(0.3, 0.26, 0.22, 0.9), 12)
	_track_style = _style(Color(0.21, 0.19, 0.16, 1.0), Color(0.09, 0.08, 0.07, 0.9), 8)
	_tile_sel_style = _style(Color(0.24, 0.205, 0.165, 1.0), C_ACCENT, 14)
	_tile_sel_style.set_border_width_all(4)
	_tile_sel_style.shadow_color = Color(1.0, 0.72, 0.28, 0.4)
	_tile_sel_style.shadow_size = 12
	_diff_style = _style(Color(0.17, 0.155, 0.14, 1.0), Color(0.38, 0.32, 0.26, 0.9), 10)
	_diff_hover_style = _style(Color(0.28, 0.24, 0.19, 1.0), C_ACCENT, 10)


func _style(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	return s


## 收集 8 件武器的名字、图标、基础伤害/间隔，用于武器选择页。
func _build_weapon_data() -> void:
	_weapon_data.clear()
	_weapon_icons.clear()
	# TRASH_INFO / WEAPON_ART 是 WeaponManager 的实例字段，借一个临时实例读出来
	var manager: Node = WeaponManagerScript.new()
	var names: Dictionary = manager.get("TRASH_INFO")
	var arts: Dictionary = manager.get("WEAPON_ART")
	for kind in WEAPON_ORDER:
		var info: Dictionary = names.get(kind, {})
		var art: Dictionary = arts.get(kind, {})
		var damage: float = 0.0
		var interval: float = 1.0
		var script: Script = WeaponManagerScript.WEAPON_SCRIPTS.get(kind)
		if script != null:
			var probe: Node = script.new()
			damage = float(probe.get("base_damage"))
			interval = float(probe.get("base_interval"))
			probe.free()
		interval = float(WEAPON_INTERVAL_OVERRIDE.get(kind, interval))
		var icon_path := String(art.get("icon", ""))
		_weapon_icons[kind] = load(icon_path) if icon_path != "" else null
		_weapon_data[kind] = {
			"name": String(info.get("name", kind)),
			"color": info.get("color", Color.WHITE),
			"desc": String(WEAPON_DESC.get(kind, "")),
			"damage": damage,
			"interval": interval,
			"melee": kind in WEAPON_MELEE,
		}
	manager.free()


func _layout() -> void:
	_buttons.clear()
	var total: float = BTN_W * float(MENU_ITEMS.size()) + BTN_GAP * float(MENU_ITEMS.size() - 1)
	var x0: float = (SCREEN.x - total) * 0.5
	for i in MENU_ITEMS.size():
		_buttons.append(Rect2(x0 + float(i) * (BTN_W + BTN_GAP), BTN_Y, BTN_W, BTN_H))
	_credits_rect = Rect2(SCREEN.x - 48.0 - 110.0, 26.0, 110.0, 30.0)

	_music_slider = Rect2(SETTINGS_PANEL.position.x + 300.0, 293.0, 340.0, 14.0)
	_sfx_slider = Rect2(SETTINGS_PANEL.position.x + 300.0, 369.0, 340.0, 14.0)
	_fullscreen_rect = Rect2(SETTINGS_PANEL.position.x + 300.0, 432.0, 120.0, 40.0)
	_manual_rect = Rect2(SETTINGS_PANEL.position.x + 580.0, 432.0, 120.0, 40.0)
	_settings_back = Rect2(SCREEN.x * 0.5 - 110.0, 500.0, 220.0, 52.0)

	_stat_rects = [
		Rect2(306.0, 372.0, 320.0, 84.0),
		Rect2(654.0, 372.0, 320.0, 84.0),
		Rect2(306.0, 468.0, 320.0, 84.0),
		Rect2(654.0, 468.0, 320.0, 84.0),
	]
	_progress_reset = Rect2(PROGRESS_PANEL.position.x + 56.0, 574.0, 190.0, 48.0)
	_progress_back = Rect2(SCREEN.x * 0.5 - 100.0, 574.0, 200.0, 48.0)

	_credits_back = Rect2(SCREEN.x * 0.5 - 100.0, 480.0, 200.0, 48.0)

	_mode_back = Rect2(48.0, 30.0, 150.0, 46.0)
	_mode_cards = [
		Rect2(140.0, 180.0, 480.0, 330.0),
		Rect2(660.0, 180.0, 480.0, 330.0),
	]
	_mode_start = Rect2(SCREEN.x * 0.5 - 120.0, 558.0, 240.0, 56.0)

	_char_back = Rect2(48.0, 30.0, 150.0, 46.0)
	_char_start = Rect2(CHAR_INFO.position.x + 82.0, CHAR_INFO.position.y + 236.0, 300.0, 58.0)
	_char_rects.clear()
	var count: int = Characters.count()
	var grid_total: float = CHAR_TILE * float(count) + CHAR_GAP * float(count - 1)
	var grid_x: float = (SCREEN.x - grid_total) * 0.5
	for i in count:
		_char_rects.append(Rect2(grid_x + float(i) * (CHAR_TILE + CHAR_GAP), CHAR_GRID_Y, CHAR_TILE, CHAR_TILE))

	_diff_rects.clear()
	var diff_count: int = Difficulties.count()
	var diff_w: float = 72.0
	var diff_gap: float = 8.0
	var diff_total: float = diff_w * float(diff_count) + diff_gap * float(diff_count - 1)
	var diff_x: float = CHAR_INFO.position.x + (CHAR_INFO.size.x - diff_total) * 0.5
	for i in diff_count:
		_diff_rects.append(Rect2(diff_x + float(i) * (diff_w + diff_gap), 212.0, diff_w, 42.0))

	_weapon_back = Rect2(48.0, 30.0, 150.0, 46.0)
	_weapon_tiles.clear()
	var weapon_count: int = WEAPON_ORDER.size()
	var cols: int = 8
	var tile_size: float = 70.0
	var tile_gap: float = 10.0
	var row_total: float = tile_size * float(cols) + tile_gap * float(cols - 1)
	var row_x: float = (SCREEN.x - row_total) * 0.5
	for i in weapon_count:
		var col: int = i % cols
		var row: int = i / cols
		_weapon_tiles.append(Rect2(
			row_x + float(col) * (tile_size + tile_gap),
			414.0 + float(row) * 82.0,
			tile_size, tile_size))
	_weapon_start = Rect2(SCREEN.x * 0.5 - 100.0, 584.0, 200.0, 52.0)


## 生成洞窟岩壁的内边缘（固定随机种子，每次打开菜单形状一致）。
func _build_rock_frame() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261129
	_rock_top = _edge_horizontal(rng, 92.0, 34.0)
	_rock_bottom = _edge_horizontal(rng, SCREEN.y - 64.0, 26.0)
	_rock_left = _edge_vertical(rng, 78.0, 30.0)
	_rock_right = _edge_vertical(rng, SCREEN.x - 74.0, 30.0)


func _edge_horizontal(rng: RandomNumberGenerator, base_y: float, amp: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var x: float = -12.0
	pts.append(Vector2(x, base_y))
	while x < SCREEN.x + 12.0:
		x += rng.randf_range(52.0, 104.0)
		pts.append(Vector2(minf(x, SCREEN.x + 12.0), base_y + rng.randf_range(-amp, amp)))
	return pts


func _edge_vertical(rng: RandomNumberGenerator, base_x: float, amp: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var y: float = -12.0
	pts.append(Vector2(base_x, y))
	while y < SCREEN.y + 12.0:
		y += rng.randf_range(52.0, 104.0)
		pts.append(Vector2(base_x + rng.randf_range(-amp, amp), minf(y, SCREEN.y + 12.0)))
	return pts


func _setup_audio() -> void:
	_music = AudioStreamPlayer.new()
	_music.stream = load("res://assets/game/audio/Bg Music.mp3")
	if _music.stream is AudioStreamMP3:
		(_music.stream as AudioStreamMP3).loop = true
	_music.bus = Profile.BUS_MUSIC
	_music.volume_db = MUSIC_DB
	add_child(_music)
	_music.play()

	_ui_sfx = AudioStreamPlayer.new()
	_ui_sfx.stream = load("res://assets/game/audio/UI Pop.mp3")
	_ui_sfx.bus = Profile.BUS_SFX
	_ui_sfx.volume_db = -8.0
	add_child(_ui_sfx)


func _click() -> void:
	if _ui_sfx != null:
		_ui_sfx.play()


# ---------------- 每帧 ----------------

func _process(delta: float) -> void:
	_time += delta
	_intro = maxf(_intro - delta / 0.4, 0.0)
	if _reset_confirm_left > 0.0:
		_reset_confirm_left = maxf(_reset_confirm_left - delta, 0.0)
		if _reset_confirm_left <= 0.0:
			_reset_confirm = false
	_update_mouse()
	if _pending != "":
		_fade = minf(_fade + delta / FADE_TIME, 1.0)
		if _music != null:
			_music.volume_db = lerpf(MUSIC_DB, -46.0, _fade)
		if _fade >= 1.0:
			_execute_pending()
	queue_redraw()


func _update_mouse() -> void:
	_mouse = get_local_mouse_position()
	if mode != "main" or _pending != "" or _intro > 0.0:
		_last_mouse = _mouse
		return
	if _mouse != _last_mouse:
		var hit := _hit_main(_mouse)
		if hit >= 0:
			_sel = hit
	_last_mouse = _mouse


func _hit_main(pos: Vector2) -> int:
	for i in _buttons.size():
		if _buttons[i].has_point(pos):
			return i
	if _credits_rect.has_point(pos):
		return CREDITS_INDEX
	return -1


func _execute_pending() -> void:
	var action := _pending
	_pending = ""
	if action == "game":
		get_tree().change_scene_to_file(GAME_SCENE)
	elif action == "quit":
		get_tree().quit()


# ---------------- 输入 ----------------

func _gui_input(event: InputEvent) -> void:
	if _pending != "" or _intro > 0.0:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed and mode == "weapon" and Profile.game_mode == 1:
				_on_right_press(mb.position)
				accept_event()
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_on_press(mb.position)
		else:
			if _drag != "":
				Profile.save_profile()
			_drag = ""
	elif event is InputEventMouseMotion and _drag != "":
		_set_volume_from_x((event as InputEventMouseMotion).position.x)


func _unhandled_input(event: InputEvent) -> void:
	if _pending != "" or _intro > 0.0:
		return
	if not (event is InputEventKey):
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_ESCAPE:
			if mode != "main":
				_back()
		KEY_LEFT, KEY_UP:
			_move_selection(-1)
		KEY_RIGHT, KEY_DOWN:
			_move_selection(1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_activate()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9:
			var index := int(key.keycode) - int(KEY_1)
			if mode == "mode" and index < 2:
				_mode_index = index
				_click()
			elif mode == "character" and index < Difficulties.count():
				_set_difficulty(index)
			elif mode == "weapon" and index < WEAPON_ORDER.size():
				if Profile.game_mode == 1:
					_add_crazy_weapon(index)
				else:
					_set_weapon(index)
		KEY_0:
			if mode == "weapon":
				if Profile.game_mode == 1:
					_add_crazy_weapon(9)
				else:
					_set_weapon(9)
		KEY_MINUS:
			if mode == "weapon":
				if Profile.game_mode == 1:
					_add_crazy_weapon(10)
				else:
					_set_weapon(10)
		KEY_F11:
			Profile.toggle_fullscreen()
			Profile.save_profile()


func _move_selection(dir: int) -> void:
	if mode == "mode":
		_mode_index = wrapi(_mode_index + dir, 0, 2)
		_click()
		return
	if mode == "character":
		_char_index = wrapi(_char_index + dir, 0, Characters.count())
		return
	if mode == "weapon":
		_weapon_index = wrapi(_weapon_index + dir, 0, WEAPON_ORDER.size())
		return
	if mode != "main":
		return
	_sel = wrapi(_sel + dir, 0, MENU_ITEMS.size())


func _activate() -> void:
	if mode == "mode":
		_enter_character_from_mode()
		return
	if mode == "character":
		_enter_weapon()
		return
	if mode == "weapon":
		_start_run()
		return
	if mode != "main":
		_close_panel()
		return
	_press_item(_sel)


func _press_item(index: int) -> void:
	if index < 0 or index > CREDITS_INDEX:
		return
	_click()
	_reset_confirm = false
	match index:
		0:
			_enter_mode()
		1:
			mode = "settings"
		2:
			mode = "progress"
		3:
			_pending = "quit"
		4:
			mode = "credits"


## 主菜单「开始游戏」：先选模式，再选角色/武器。
func _enter_mode() -> void:
	_click()
	mode = "mode"
	_mode_index = clampi(int(Profile.game_mode), 0, 1)


func _enter_character_from_mode() -> void:
	_click()
	Profile.game_mode = _mode_index
	Profile.save_profile()
	mode = "character"
	_char_index = clampi(Profile.selected_character, 0, Characters.count() - 1)
	_difficulty = clampi(Profile.selected_difficulty, 0, Difficulties.count() - 1)


## 角色页「下一步」：带着角色和难度进入武器选择。
func _enter_weapon() -> void:
	_click()
	mode = "weapon"
	_weapon_index = _default_weapon_index()
	if Profile.game_mode == 1 and _crazy_picks.is_empty():
		for kind in Profile.crazy_weapons:
			var k := String(kind)
			if WEAPON_ORDER.has(k) and _crazy_picks.size() < 6:
				_crazy_picks.append(k)
		if not _crazy_picks.is_empty():
			_weapon_index = maxi(WEAPON_ORDER.find(String(_crazy_picks[0])), 0)


## 疯狂模式：左键加一把（可重复），右键减一把，最多 6 把。
func _add_crazy_weapon(index: int) -> void:
	index = clampi(index, 0, WEAPON_ORDER.size() - 1)
	if _crazy_picks.size() >= 6:
		return
	_crazy_picks.append(String(WEAPON_ORDER[index]))
	_weapon_index = index
	_click()


func _remove_crazy_weapon(index: int) -> void:
	index = clampi(index, 0, WEAPON_ORDER.size() - 1)
	var kind := String(WEAPON_ORDER[index])
	var at: int = _crazy_picks.find(kind)
	if at >= 0:
		_crazy_picks.remove_at(at)
	_weapon_index = index
	_click()


func _default_weapon_index() -> int:
	var chosen := String(Profile.selected_weapon)
	var index := WEAPON_ORDER.find(chosen)
	if index >= 0:
		return index
	var fallback := String(Characters.get_def(_char_index).get("weapon", "can"))
	index = WEAPON_ORDER.find(fallback)
	return maxi(index, 0)


## 武器页按「开始」：记住角色、难度、开局武器，淡出进游戏。
func _start_run() -> void:
	if Profile.game_mode == 1 and _crazy_picks.size() != 6:
		return
	_click()
	Profile.selected_character = _char_index
	Profile.selected_difficulty = _difficulty
	if Profile.game_mode == 1:
		Profile.crazy_weapons = _crazy_picks.duplicate()
		Profile.selected_weapon = String(_crazy_picks[0])
	else:
		Profile.selected_weapon = String(WEAPON_ORDER[_weapon_index])
	Profile.save_profile()
	_pending = "game"


func _set_difficulty(index: int) -> void:
	index = clampi(index, 0, Difficulties.count() - 1)
	if index == _difficulty:
		return
	_difficulty = index
	_click()


func _set_weapon(index: int) -> void:
	index = clampi(index, 0, WEAPON_ORDER.size() - 1)
	if index == _weapon_index:
		return
	_weapon_index = index
	_click()


## Esc / 返回：武器页回角色页，角色页回模式页，其它面板回主菜单。
func _back() -> void:
	if mode == "weapon":
		mode = "character"
		_click()
		return
	if mode == "character":
		mode = "mode"
		_click()
		return
	_close_panel()


func _close_panel() -> void:
	mode = "main"
	_reset_confirm = false
	_drag = ""
	_click()


func _on_press(pos: Vector2) -> void:
	match mode:
		"main":
			var hit := _hit_main(pos)
			if hit >= 0:
				_sel = hit
				_press_item(hit)
		"mode":
			for i in _mode_cards.size():
				if _mode_cards[i].has_point(pos):
					_mode_index = i
					_click()
					return
			if _mode_start.has_point(pos):
				_enter_character_from_mode()
			elif _mode_back.has_point(pos):
				_back()
		"character":
			for i in _diff_rects.size():
				if _diff_rects[i].has_point(pos):
					_set_difficulty(i)
					return
			for i in _char_rects.size():
				if _char_rects[i].has_point(pos):
					if _char_index != i:
						_click()
					_char_index = i
					return
			if _char_start.has_point(pos):
				_enter_weapon()
			elif _char_back.has_point(pos):
				_close_panel()
		"weapon":
			if Profile.game_mode == 1:
				for i in _weapon_tiles.size():
					if _weapon_tiles[i].has_point(pos):
						_add_crazy_weapon(i)
						return
			else:
				for i in _weapon_tiles.size():
					if _weapon_tiles[i].has_point(pos):
						_set_weapon(i)
						return
			if _weapon_start.has_point(pos):
				_start_run()
			elif _weapon_back.has_point(pos):
				_back()
		"settings":
			if _slider_zone(_music_slider).has_point(pos):
				_drag = "music"
				_set_volume_from_x(pos.x)
			elif _slider_zone(_sfx_slider).has_point(pos):
				_drag = "sfx"
				_set_volume_from_x(pos.x)
			elif _fullscreen_rect.has_point(pos):
				Profile.toggle_fullscreen()
				Profile.save_profile()
				_click()
			elif _manual_rect.has_point(pos):
				Profile.manual_aim = not Profile.manual_aim
				Profile.save_profile()
				_click()
			elif _settings_back.has_point(pos):
				_close_panel()
		"progress":
			if _progress_reset.has_point(pos):
				_click()
				if _reset_confirm:
					Profile.reset_progress()
					_reset_confirm = false
				else:
					_reset_confirm = true
					_reset_confirm_left = 4.0
			elif _progress_back.has_point(pos):
				_close_panel()
		"credits":
			if _credits_back.has_point(pos):
				_close_panel()


func _on_right_press(pos: Vector2) -> void:
	if mode != "weapon" or Profile.game_mode != 1:
		return
	for i in _weapon_tiles.size():
		if _weapon_tiles[i].has_point(pos):
			_remove_crazy_weapon(i)
			return


func _slider_zone(track: Rect2) -> Rect2:
	return Rect2(track.position.x - 14.0, track.position.y - 22.0, track.size.x + 28.0, track.size.y + 44.0)


func _set_volume_from_x(x: float) -> void:
	var track := _music_slider if _drag == "music" else _sfx_slider
	var value := clampf((x - track.position.x) / track.size.x, 0.0, 1.0)
	if _drag == "music":
		Profile.set_music_volume(value)
	elif _drag == "sfx":
		Profile.set_sfx_volume(value)


# ---------------- 绘制：主入口 ----------------

func _draw() -> void:
	_draw_background()
	if mode != "character" and mode != "weapon" and mode != "mode":
		_draw_title()
		_draw_hero()
	match mode:
		"main":
			_draw_main_buttons()
		"mode":
			_draw_mode()
		"character":
			_draw_character()
		"weapon":
			_draw_weapon()
		"settings":
			_draw_settings()
		"progress":
			_draw_progress()
		"credits":
			_draw_credits()
	_draw_footer()
	var veil: float = maxf(_intro, _fade)
	if veil > 0.0:
		draw_rect(SCREEN_RECT, Color(0.02, 0.018, 0.016, veil))


func _draw_background() -> void:
	if _bg_image != null:
		_draw_bg_image()
		return

	draw_rect(SCREEN_RECT, C_BG)
	draw_texture_rect(_glow, Rect2(-180.0, -120.0, 1640.0, 1000.0), false)
	draw_texture_rect(_blob, SCREEN_RECT, false, Color(0.55, 0.42, 0.28, 0.1))

	for entry in _bg_entries:
		var tex: Texture2D = _bg_textures.get(String(entry.tex))
		if tex == null:
			continue
		var phase := float(entry.pos.x) * 0.013 + float(entry.pos.y) * 0.007
		var bob := sin(_time * 0.55 + phase) * 5.0
		var rot := float(entry.rot) + sin(_time * 0.22 + phase) * 0.035
		var scl := float(entry.scale) * (1.0 + sin(_time * 0.4 + phase) * 0.012)
		draw_set_transform(Vector2(entry.pos) + Vector2(0.0, bob), rot, Vector2(scl, scl))
		draw_texture_rect(tex, Rect2(-75.0, -75.0, 150.0, 150.0), false,
			Color(1.0, 0.93, 0.84, float(entry.alpha)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 主角脚下那团暖光
	draw_texture_rect(_warm, Rect2(SCREEN.x * 0.5 - 430.0, 250.0, 860.0, 560.0), false)
	draw_texture_rect(_blob, Rect2(SCREEN.x * 0.5 - 470.0, 390.0, 940.0, 330.0), false,
		Color(0.95, 0.62, 0.3, 0.2))

	# 洞窟底部的雾
	var fog: Array = [
		[Vector2(200.0, 690.0), 620.0, 0.4],
		[Vector2(640.0, 730.0), 820.0, 0.35],
		[Vector2(1090.0, 690.0), 640.0, 0.4],
	]
	for f in fog:
		var p: Vector2 = f[0]
		var size: float = float(f[1])
		var drift := sin(_time * 0.18 + p.x * 0.01) * 22.0
		draw_texture_rect(_blob, Rect2(p + Vector2(drift - size * 0.5, -size * 0.5), Vector2(size, size)),
			false, Color(0.3, 0.22, 0.15, float(f[2]) * 0.45))

	_draw_rock_frame()
	draw_texture_rect(_vignette, SCREEN_RECT, false)


func _draw_bg_image() -> void:
	if _bg_image == null:
		return
	draw_rect(SCREEN_RECT, Color(0.03, 0.026, 0.022))
	var tex_size := Vector2(_bg_image.get_width(), _bg_image.get_height())
	var cover: float = maxf(SCREEN.x / tex_size.x, SCREEN.y / tex_size.y)
	var draw_size := tex_size * cover
	draw_texture_rect(_bg_image, Rect2((SCREEN - draw_size) * 0.5, draw_size), false,
		Color(0.86, 0.84, 0.82))
	draw_rect(SCREEN_RECT, Color(0.05, 0.035, 0.025, 0.25))
	draw_texture_rect(_vignette, SCREEN_RECT, false)


func _draw_rock_frame() -> void:
	_draw_rock_strip(_rock_top, 0.0, true)
	_draw_rock_strip(_rock_bottom, SCREEN.y, true)
	_draw_rock_strip(_rock_left, 0.0, false)
	_draw_rock_strip(_rock_right, SCREEN.x, false)


func _draw_rock_strip(pts: PackedVector2Array, edge: float, horizontal: bool) -> void:
	if pts.size() < 2:
		return
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var quad: PackedVector2Array
		if horizontal:
			quad = PackedVector2Array([Vector2(a.x, edge), Vector2(b.x, edge), b, a])
		else:
			quad = PackedVector2Array([Vector2(edge, a.y), Vector2(edge, b.y), b, a])
		draw_colored_polygon(quad, C_ROCK)
	draw_polyline(pts, C_ROCK_EDGE, 2.0, true)


func _draw_title() -> void:
	var chars: Array = []
	var total := 0.0
	for i in TITLE_MAIN.length() + TITLE_ACCENT.length():
		var ch := (TITLE_MAIN + TITLE_ACCENT).substr(i, 1)
		var w: float = _font_cjk.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x
		chars.append({"ch": ch, "w": w})
		total += w
	var x: float = SCREEN.x * 0.5 - total * 0.5
	var bob := sin(_time * 1.7) * 3.0
	var main_len: int = TITLE_MAIN.length()
	for i in chars.size():
		var ch := String(chars[i].ch)
		var w := float(chars[i].w)
		var cx: float = x + w * 0.5
		var rot := deg_to_rad(float(LETTER_ROT[i % LETTER_ROT.size()]))
		var dy := float(LETTER_DY[i % LETTER_DY.size()]) + bob
		var col: Color = Color(0.99, 0.98, 0.95) if i < main_len else C_RED
		draw_set_transform(Vector2(cx, TITLE_BASELINE + dy), rot, Vector2.ONE)
		draw_string_outline(_font_cjk, Vector2(-w * 0.5 + 9.0, 14.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1,
			TITLE_SIZE, 30, Color(0.02, 0.015, 0.012, 0.6))
		draw_string_outline(_font_cjk, Vector2(-w * 0.5, 0.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1,
			TITLE_SIZE, 26, Color(0.03, 0.022, 0.018))
		draw_string(_font_cjk, Vector2(-w * 0.5, 0.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, col)
		x += w

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_hero() -> void:
	var bob := sin(_time * 2.0) * 5.0
	var cx := SCREEN.x * 0.5
	var cy := 424.0 + bob
	var breathe := 1.0 + sin(_time * 2.0) * 0.012

	if _shadow != null:
		draw_set_transform(Vector2(cx, 556.0), 0.0, Vector2(2.4, 0.8))
		draw_texture_rect(_shadow, Rect2(-40.0, -40.0, 80.0, 80.0), false, Color(0, 0, 0, 0.42))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if _potato != null:
		draw_set_transform(Vector2(cx, cy), 0.0, Vector2(1.4 * breathe, 1.4 / breathe))
		draw_texture_rect(_potato, Rect2(-75.0, -75.0, 150.0, 150.0), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_draw_pistol(Vector2(cx + 122.0, cy + 46.0), -0.66, false)
	_draw_pistol(Vector2(cx - 122.0, cy + 46.0), 0.66, true)


func _draw_pistol(pos: Vector2, rot: float, flip: bool) -> void:
	if _pistol == null:
		return
	var scl := Vector2(-0.66, 0.66) if flip else Vector2(0.66, 0.66)
	draw_set_transform(pos, rot, scl)
	draw_texture_rect(_pistol, Rect2(-100.0, -50.0, 200.0, 100.0), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_main_buttons() -> void:
	for i in MENU_ITEMS.size():
		_draw_menu_button(_buttons[i], String(MENU_ITEMS[i]), _sel == i, 30)
	var hot: bool = _credits_rect.has_point(_mouse)
	var col: Color = Color(1.0, 0.92, 0.78, 0.95) if hot else Color(1.0, 0.9, 0.78, 0.45)
	_text_in(_credits_rect, "制作人名单", 15, col, true)
	if hot:
		draw_line(Vector2(_credits_rect.position.x, _credits_rect.end.y - 2.0),
			Vector2(_credits_rect.end.x, _credits_rect.end.y - 2.0), C_ACCENT, 1.5)


## 模式选择：闯关（完整玩法）/ 疯狂（全武器满级、只升属性、每 5 波 BOSS）。
func _draw_mode() -> void:
	draw_rect(SCREEN_RECT, Color(0.02, 0.018, 0.016, 0.35))
	_draw_menu_button(_mode_back, "← 返回", _mode_back.has_point(_mouse), 18)
	_text(Vector2(0.0, 104.0), "选择模式", 38, C_CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN.x, 8)
	_text(Vector2(0.0, 132.0), "闯关模式是完整玩法；疯狂模式 6 把武器满级、只升属性，难度更高",
		14, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_CENTER, SCREEN.x)

	var defs: Array = [
		{
			"name": "闯关模式",
			"tag": "完整玩法",
			"desc": "按波次推进，边打边捡武器、合成升级。",
			"lines": ["武器 / 道具 / 商店成长", "20 波 · 最终 BOSS", "适合第一次下矿"],
			"color": C_ACCENT,
		},
		{
			"name": "疯狂模式",
			"tag": "挑战",
			"desc": "自选 6 把满级武器，同种武器可叠羁绊。",
			"lines": ["武器页自选 6 把 T4（可重复）", "同种 ≥2 把激活羁绊", "不再获得武器，只升级属性", "移速随波数加快 · 每 5 波 BOSS"],
			"color": C_RED,
		},
	]
	for i in defs.size():
		var r: Rect2 = _mode_cards[i]
		var chosen := i == _mode_index
		var style := _tile_sel_style if chosen else _card_style
		if not chosen and r.has_point(_mouse):
			style = _diff_hover_style
		draw_style_box(style, r.grow(3.0) if chosen else r)
		var d: Dictionary = defs[i]
		var accent: Color = d.color
		_text(Vector2(r.end.x - 100.0, r.position.y + 74.0), "0%d" % (i + 1), 46,
			Color(1, 1, 1, 0.07), HORIZONTAL_ALIGNMENT_LEFT, -1, 4)
		_text(Vector2(r.position.x + 36.0, r.position.y + 64.0), String(d.name), 34, C_CREAM,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 6)
		_text(Vector2(r.position.x + 36.0, r.position.y + 96.0), String(d.tag), 15, accent,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 2)
		_text(Vector2(r.position.x + 36.0, r.position.y + 130.0), String(d.desc), 14,
			Color(1, 1, 1, 0.55))
		var yy: float = r.position.y + 184.0
		for line in d.lines:
			draw_circle(Vector2(r.position.x + 42.0, yy - 5.0), 4.0, accent)
			_text(Vector2(r.position.x + 58.0, yy), String(line), 15,
				Color(0.95, 0.92, 0.86, 0.9))
			yy += 36.0
		if chosen:
			_text(Vector2(r.position.x, r.end.y - 22.0), "已选择", 13, accent,
				HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 2)

	var label := "进入 " + ("疯狂模式" if _mode_index == 1 else "闯关模式")
	_draw_menu_button(_mode_start, label, _mode_start.has_point(_mouse), 24)


## 角色选择：左边角色详情卡、右边纪录 + 开始按钮、底部一排角色格。
func _draw_character() -> void:
	draw_rect(SCREEN_RECT, Color(0.02, 0.018, 0.016, 0.28))
	_draw_menu_button(_char_back, "← 返回", _char_back.has_point(_mouse), 18)
	_text(Vector2(0.0, 104.0), "角色选择", 38, C_CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN.x, 8)
	_text(Vector2(0.0, 130.0), "选一个土豆，带着它的长处和短板下矿", 14, Color(1, 1, 1, 0.45),
		HORIZONTAL_ALIGNMENT_CENTER, SCREEN.x)

	var def: Dictionary = Characters.get_def(_char_index)

	# ---- 左：角色详情 ----
	draw_style_box(_card_style, CHAR_CARD)
	_text(Vector2(CHAR_CARD.position.x, 198.0), String(def.name), 36, C_CREAM,
		HORIZONTAL_ALIGNMENT_CENTER, CHAR_CARD.size.x, 7)
	_text(Vector2(CHAR_CARD.position.x, 226.0), String(def.tag), 15, C_ACCENT,
		HORIZONTAL_ALIGNMENT_CENTER, CHAR_CARD.size.x)
	_text(Vector2(CHAR_CARD.position.x, 250.0), String(def.desc), 13, Color(1, 1, 1, 0.5),
		HORIZONTAL_ALIGNMENT_CENTER, CHAR_CARD.size.x)

	var portrait := Rect2(CHAR_CARD.position.x + 28.0, 264.0, 250.0, 186.0)
	draw_style_box(_track_style, portrait)
	var tex: Texture2D = _char_textures.get(String(def.tex))
	if tex != null:
		draw_texture_rect(tex, Rect2(portrait.get_center() - Vector2(80.0, 80.0), Vector2(160.0, 160.0)), false)

	var y := 292.0
	for feature in def.features:
		draw_circle(Vector2(CHAR_CARD.position.x + 320.0, y - 7.0), 5.0, _tone_color(String(feature.tone)))
		_text(Vector2(CHAR_CARD.position.x + 336.0, y), String(feature.text), 19,
			Color(0.95, 0.92, 0.86, 0.92), HORIZONTAL_ALIGNMENT_LEFT, -1, 4)
		y += 46.0

	# ---- 右：难度 + 纪录 + 开始 ----
	draw_style_box(_card_style, CHAR_INFO)
	if Profile.game_mode == 1:
		_text(Vector2(CHAR_INFO.position.x + 40.0, 172.0), "疯狂模式 · 6 把 T4 武器", 13, C_RED,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 2)
	var diff: Dictionary = Difficulties.get_def(_difficulty)
	_text(Vector2(CHAR_INFO.position.x + 40.0, 196.0), "难度", 26, C_CREAM,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 6)
	draw_rect(Rect2(CHAR_INFO.position.x + 40.0, 208.0, 52.0, 3.0), C_ACCENT)
	for i in _diff_rects.size():
		var r: Rect2 = _diff_rects[i]
		var chosen := i == _difficulty
		var style := _tile_sel_style if chosen else _diff_style
		if not chosen and r.has_point(_mouse):
			style = _diff_hover_style
		draw_style_box(style, r)
		_text_in(r, str(i + 1), 20, Color(0.14, 0.11, 0.08) if chosen else C_CREAM, true)

	_text(Vector2(CHAR_INFO.position.x, 282.0), "难度 %d · %s" % [int(diff.level), String(diff.name)],
		15, C_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, CHAR_INFO.size.x)
	_text(Vector2(CHAR_INFO.position.x, 304.0), String(diff.summary), 12, Color(1, 1, 1, 0.55),
		HORIZONTAL_ALIGNMENT_CENTER, CHAR_INFO.size.x)
	var best := "第 %d 波 / 20" % Profile.best_wave if Profile.best_wave > 0 else "还没开始"
	_text(Vector2(CHAR_INFO.position.x, 334.0), "最高波次  %s" % best, 13, Color(1, 1, 1, 0.55),
		HORIZONTAL_ALIGNMENT_CENTER, CHAR_INFO.size.x)
	_text(Vector2(CHAR_INFO.position.x, 356.0), "通关 %d 次 · 最高等级 Lv.%d" % [Profile.wins, Profile.best_level],
		13, Color(1, 1, 1, 0.55), HORIZONTAL_ALIGNMENT_CENTER, CHAR_INFO.size.x)
	_draw_menu_button(_char_start, "下一步 · 选武器", _char_start.has_point(_mouse), 24)

	# ---- 底部角色格 ----
	for i in _char_rects.size():
		var r := _char_rects[i]
		var selected := i == _char_index
		draw_style_box(_tile_sel_style if selected else _card_style, r.grow(3.0) if selected else r)
		var tile_tex: Texture2D = _char_textures.get(String(Characters.get_def(i).tex))
		if tile_tex != null:
			draw_texture_rect(tile_tex, Rect2(r.position + Vector2(20.0, 16.0), Vector2(86.0, 86.0)), false)
		_text(Vector2(r.position.x, r.end.y + 24.0), String(Characters.get_def(i).name), 13,
			C_ACCENT if selected else Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)


## 武器选择：上方武器详情卡、下方一排图标、底部开始按钮。
func _draw_weapon() -> void:
	draw_rect(SCREEN_RECT, Color(0.02, 0.018, 0.016, 0.28))
	_draw_menu_button(_weapon_back, "← 返回", _weapon_back.has_point(_mouse), 18)
	_text(Vector2(0.0, 104.0), "武器选择", 38, C_CREAM, HORIZONTAL_ALIGNMENT_CENTER, SCREEN.x, 8)
	var char_def: Dictionary = Characters.get_def(_char_index)
	var diff: Dictionary = Difficulties.get_def(_difficulty)
	var tier: int = 4 if Profile.game_mode == 1 else int(char_def.get("tier", 2))
	var mode_tag: String = " · 疯狂模式" if Profile.game_mode == 1 else ""
	_text(Vector2(0.0, 130.0),
		"%s · 难度 %d %s · 开局 Tier %d%s" % [String(char_def.name), int(diff.level), String(diff.name), tier, mode_tag],
		14, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_CENTER, SCREEN.x)

	var kind: String = String(WEAPON_ORDER[_weapon_index])
	var info: Dictionary = _weapon_data.get(kind, {})
	var card := Rect2(300.0, 160.0, 680.0, 240.0)
	draw_style_box(_card_style, card)

	var icon_panel := Rect2(card.position.x + 30.0, card.position.y + 30.0, 170.0, 170.0)
	draw_style_box(_track_style, icon_panel)
	var icon_tex: Texture2D = _weapon_icons.get(kind)
	if icon_tex != null:
		draw_texture_rect(icon_tex, Rect2(icon_panel.get_center() - Vector2(70.0, 70.0), Vector2(140.0, 140.0)), false)

	var tx: float = card.position.x + 230.0
	_text(Vector2(tx, 218.0), String(info.get("name", kind)), 30, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT, -1, 6)
	var tag := "近战" if bool(info.get("melee", false)) else "远程"
	_text(Vector2(tx, 246.0), "%s · Tier %d" % [tag, tier], 15, C_ACCENT)
	var tier_mult: float = float(WeaponScript.TIER_DMG[tier - 1])
	var dmg: int = int(round(float(info.get("damage", 0.0)) * tier_mult))
	_text(Vector2(tx, 286.0), "基础伤害  %d" % dmg, 17, Color(0.95, 0.92, 0.86, 0.9))
	if kind == "boomerang":
		_text(Vector2(tx, 316.0), "同时最多  %d 把在飞" % (2 + tier), 17,
			Color(0.95, 0.92, 0.86, 0.9))
	else:
		_text(Vector2(tx, 316.0), "攻击间隔  %.2f 秒" % float(info.get("interval", 1.0)), 17,
			Color(0.95, 0.92, 0.86, 0.9))
	_text(Vector2(tx, 348.0), "特性  %s" % String(info.get("desc", "")), 14, Color(1, 1, 1, 0.6))
	var crazy := Profile.game_mode == 1
	if crazy:
		_text(Vector2(tx, 366.0), "疯狂模式：自选 6 把 T4（%d/6）· 左键加 / 右键减" % _crazy_picks.size(),
			12, C_RED)
		var parts: Array = []
		for b in Bonds.active(_crazy_picks):
			parts.append(String(b.get("label", "")))
		var bond_text := "同种武器 2 把以上激活羁绊"
		if not parts.is_empty():
			bond_text = " / ".join(parts)
		_text(Vector2(tx, 388.0), "羁绊：" + bond_text, 12, Color(1.0, 0.85, 0.5, 0.95))

	for i in _weapon_tiles.size():
		var r: Rect2 = _weapon_tiles[i]
		var tile_kind := String(WEAPON_ORDER[i])
		var focused := i == _weapon_index
		var count: int = 0
		if crazy:
			for k in _crazy_picks:
				if String(k) == tile_kind:
					count += 1
		var picked := crazy and count > 0
		var style: StyleBoxFlat
		if crazy:
			style = _tile_sel_style if picked else _diff_style
			if not picked and r.has_point(_mouse):
				style = _diff_hover_style
		else:
			style = _tile_sel_style if focused else _diff_style
			if not focused and r.has_point(_mouse):
				style = _diff_hover_style
		draw_style_box(style, r)
		if crazy and focused:
			draw_rect(r.grow(3.0), C_ACCENT, false, 2.0)
		var tex: Texture2D = _weapon_icons.get(tile_kind)
		if tex != null:
			draw_texture_rect(tex, Rect2(r.position + Vector2(12.0, 5.0), Vector2(46.0, 46.0)), false)
		_text_in(Rect2(r.position.x, r.position.y + 50.0, r.size.x, 12.0),
			String(_weapon_data[tile_kind].name), 9,
			C_ACCENT if (picked if crazy else focused) else Color(1, 1, 1, 0.55))
		if picked:
			draw_circle(r.position + Vector2(r.size.x - 12.0, 12.0), 9.0, C_ACCENT)
			_text(Vector2(r.position.x + r.size.x - 21.0, r.position.y + 17.0), "×%d" % count, 10,
				Color(0.14, 0.11, 0.08), HORIZONTAL_ALIGNMENT_CENTER, 18.0, 1)

	var full := (not crazy) or _crazy_picks.size() == 6
	var start_label := "开始游戏" if full else "还需选 %d 把" % (6 - _crazy_picks.size())
	_draw_menu_button(_weapon_start, start_label, _weapon_start.has_point(_mouse) and full, 26)


func _tone_color(tone: String) -> Color:
	match tone:
		"good":
			return Color(0.55, 0.9, 0.55)
		"bad":
			return Color(1.0, 0.45, 0.38)
		_:
			return Color(0.85, 0.8, 0.7)


func _draw_footer() -> void:
	var hint := "方向键选择 · Enter 确认"
	if mode == "character":
		hint = "← → 选角色 · 1–5 选难度 · Enter 下一步"
	elif mode == "weapon":
		hint = "← → 选武器 · 1–9 / 0 / - 直选 · Enter 开始 · Esc 返回"
	elif mode != "main":
		hint = "Esc 返回"
	_text(Vector2(48.0, 694.0), hint, 13, Color(1, 1, 1, 0.34))
	var version := "version %s" % Profile.VERSION
	var vw: float = _font.get_string_size(version, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	_text(Vector2(SCREEN.x - 48.0 - vw, 694.0), version, 15, Color(1, 1, 1, 0.42))


# ---------------- 绘制：控件 ----------------

func _draw_menu_button(r: Rect2, label: String, hot: bool, font_size: int) -> void:
	var rr := r.grow(2.0) if hot else r
	draw_style_box(_btn_hot_style if hot else _btn_style, rr)
	_text_in(rr, label, font_size, C_BTN_TEXT if hot else Color(0.92, 0.89, 0.84), true, 7)

func _draw_panel(r: Rect2, title: String, subtitle: String) -> void:
	draw_rect(SCREEN_RECT, Color(0, 0, 0, 0.7))
	draw_style_box(_panel_style, r)
	_text(Vector2(r.position.x + 56.0, r.position.y + 70.0), title, 34, C_CREAM,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 6)
	var tw: float = _font_cjk.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
	draw_rect(Rect2(r.position.x + 56.0, r.position.y + 84.0, tw, 3.0), C_ACCENT)
	if subtitle != "":
		_text(Vector2(r.position.x + 56.0, r.position.y + 112.0), subtitle, 14, Color(1, 1, 1, 0.45))


func _draw_settings() -> void:
	var p := SETTINGS_PANEL
	_draw_panel(p, "设置", "调整后自动保存")
	_draw_setting_row(Vector2(p.position.x, 300.0), "音乐音量", _music_slider, Profile.music_volume,
		_drag == "music" or _slider_zone(_music_slider).has_point(_mouse))
	_draw_setting_row(Vector2(p.position.x, 376.0), "音效音量", _sfx_slider, Profile.sfx_volume,
		_drag == "sfx" or _slider_zone(_sfx_slider).has_point(_mouse))

	_text(Vector2(p.position.x + 64.0, 458.0), "全屏", 22, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT, -1, 4)
	draw_style_box(_btn_hot_style if Profile.fullscreen else _btn_style, _fullscreen_rect)
	_text_in(_fullscreen_rect, "开" if Profile.fullscreen else "关", 20, C_BTN_TEXT, true, 5)

	_text(Vector2(p.position.x + 450.0, 458.0), "操作模式", 20, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT, -1, 4)
	draw_style_box(_btn_hot_style if Profile.manual_aim else _btn_style, _manual_rect)
	_text_in(_manual_rect, "手动" if Profile.manual_aim else "自动", 20, C_BTN_TEXT, true, 5)

	_text(Vector2(p.position.x + 64.0, 556.0), "F11 也能切换全屏", 13, Color(1, 1, 1, 0.35))
	_text(Vector2(p.position.x + 450.0, 486.0), "手动：鼠标瞄准，左键攻击 / 放置炮台",
		11, Color(1, 1, 1, 0.35))
	_draw_menu_button(_settings_back, "返回", _settings_back.has_point(_mouse), 22)


func _draw_setting_row(origin: Vector2, label: String, track: Rect2, value: float, hot: bool) -> void:
	_text(origin + Vector2(64.0, 8.0), label, 22, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT, -1, 4)
	draw_style_box(_track_style, track)
	var fill_w := maxf(track.size.x * value, 0.0)
	if fill_w > 2.0:
		draw_rect(Rect2(track.position + Vector2(1.0, 1.0), Vector2(fill_w - 2.0, track.size.y - 2.0)),
			Color(0.95, 0.72, 0.31))
	var knob := Vector2(track.position.x + track.size.x * value, track.get_center().y)
	draw_circle(knob + Vector2(0.0, 2.0), 13.0, Color(0, 0, 0, 0.45))
	draw_circle(knob, 12.0, C_ACCENT if hot else Color(0.94, 0.9, 0.83))
	draw_arc(knob, 12.0, 0.0, TAU, 24, Color(0.13, 0.11, 0.09), 2.5, true)
	var pct := "%d%%" % int(round(value * 100.0))
	var pw: float = _font.get_string_size(pct, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	_text(Vector2(SETTINGS_PANEL.position.x + 656.0 - pw, origin.y + 8.0), pct, 20,
		Color(1, 0.9, 0.7), HORIZONTAL_ALIGNMENT_LEFT, -1, 4)


func _draw_progress() -> void:
	var p := PROGRESS_PANEL
	_draw_panel(p, "进度", "只保存在本机 · 记录最好成绩")

	_text(Vector2(p.position.x + 56.0, 240.0), "最佳记录", 16, Color(1, 1, 1, 0.55))
	var best_text := "第 %d 波" % Profile.best_wave if Profile.best_wave > 0 else "还没开始"
	var best_font := _font_for(best_text)
	var bw: float = best_font.get_string_size(best_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x
	_text(Vector2(p.position.x + 56.0, 302.0), best_text, 50, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT, -1, 8)
	_text(Vector2(p.position.x + 56.0 + bw + 18.0, 302.0), "/ 20 波", 20, Color(1, 1, 1, 0.4))

	var bar := Rect2(p.position.x + 56.0, 322.0, 668.0, 18.0)
	draw_style_box(_track_style, bar)
	var frac := clampf(float(Profile.best_wave) / 20.0, 0.0, 1.0)
	if frac > 0.0:
		draw_rect(Rect2(bar.position + Vector2(1.0, 1.0), Vector2((bar.size.x - 2.0) * frac, bar.size.y - 2.0)),
			Color(0.95, 0.72, 0.31))

	var stats: Array = [
		["游玩次数", "%d" % Profile.runs],
		["通关次数", "%d" % Profile.wins],
		["累计击杀", _format_int(Profile.kills)],
		["累计废料", _format_int(Profile.materials)],
	]
	for i in _stat_rects.size():
		var r: Rect2 = _stat_rects[i]
		draw_style_box(_card_style, r)
		_text(Vector2(r.position.x + 24.0, r.position.y + 34.0), String(stats[i][0]), 15, Color(1, 1, 1, 0.5))
		_text(Vector2(r.position.x + 24.0, r.position.y + 70.0), String(stats[i][1]), 34, C_CREAM,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 6)
		if i == 1 and Profile.wins > 0:
			_text(Vector2(r.end.x - 24.0 - 40.0, r.position.y + 34.0), "★", 18, C_ACCENT)

	var reset_hot: bool = _progress_reset.has_point(_mouse)
	draw_style_box(_btn_hot_style if reset_hot else _btn_style, _progress_reset)
	var reset_label := "确认清空？" if _reset_confirm else "重置进度"
	_text_in(_progress_reset, reset_label, 18,
		Color(0.9, 0.55, 0.45) if _reset_confirm else C_BTN_TEXT, true, 5)
	_draw_menu_button(_progress_back, "返回", _progress_back.has_point(_mouse), 20)

	if Profile.runs == 0:
		_text(Vector2(p.position.x + 56.0, 556.0), "先点「开始游戏」打一局，成绩会出现在这里", 14,
			Color(1, 1, 1, 0.32))


func _draw_credits() -> void:
	var p := CREDITS_PANEL
	_draw_panel(p, "制作人名单", "")
	var lines: Array = [
		"游戏   Potatobro · 马铃薯哥们",
		"玩法   复刻《土豆兄弟》",
		"引擎   Godot 4.7",
		"美术   assets/game/sprites",
		"音频   assets/game/audio",
		"字体   Bake Soda",
	]
	var y := 300.0
	for line in lines:
		_text(Vector2(p.position.x + 56.0, y), String(line), 18, Color(0.95, 0.91, 0.84, 0.82))
		y += 30.0
	_draw_menu_button(_credits_back, "返回", _credits_back.has_point(_mouse), 20)


# ---------------- 文字 ----------------

func _font_for(text: String) -> Font:
	for i in text.length():
		if text.unicode_at(i) > 127:
			return _font_cjk
	return _font


func _text(pos: Vector2, s: String, font_size: int, col: Color,
		alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0,
		outline: int = 0) -> void:
	var f := _font_for(s)
	if outline > 0:
		draw_string_outline(f, pos, s, alignment, width, font_size, outline, Color(0.04, 0.03, 0.02, 0.92))
	draw_string(f, pos, s, alignment, width, font_size, col)


func _text_in(r: Rect2, s: String, font_size: int, col: Color,
		bold: bool = false, outline: int = 0) -> void:
	var f: Font = _font_cjk if bold else _font_for(s)
	var baseline: float = r.get_center().y + float(font_size) * 0.36
	if outline > 0:
		draw_string_outline(f, Vector2(r.position.x, baseline), s, HORIZONTAL_ALIGNMENT_CENTER,
			r.size.x, font_size, outline, Color(0.04, 0.03, 0.02, 0.95))
	draw_string(f, Vector2(r.position.x, baseline), s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x,
		font_size, col)


func _format_int(value: int) -> String:
	if value >= 1000000:
		return "%.1fM" % (float(value) / 1000000.0)
	if value >= 10000:
		return "%.1fK" % (float(value) / 1000.0)
	return "%d" % value
