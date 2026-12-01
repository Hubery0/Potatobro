extends Node2D

const ENEMY := preload("res://scenes/Enemy.tscn")
const BOSS := preload("res://scenes/Boss.tscn")
const PICKUP := preload("res://scenes/Pickup.tscn")
const SPAWN_MARK := preload("res://scenes/SpawnMark.tscn")
const FX := preload("res://scenes/Fx.tscn")

const PLAY_BOUNDS := Rect2(48.0, 72.0, 1504.0, 756.0)
const MAX_WAVE := 20
const BOSS_WAVE := 20
const BOSS_HP := 4500

const MENU_SCENE := "res://scenes/Menu.tscn"

## 怪物素材目录：把新的 PNG 丢进来就会自动登记，见 _register_extra_enemies()。
const ENEMY_DIR := "res://assets/game/sprites/Enemies/"
## 自动登记的新怪按这个高度缩放（像素），想更大/更小改这里。
const EXTRA_ENEMY_HEIGHT := 66.0

## 地图：每局开局随机抽一张（尽量不和上一局重复）。
const MAP_PATHS: Array = [
	"res://assets/game/sprites/Maps/Arena_1.png",
	"res://assets/game/sprites/Maps/Arena_2.png",
]

## 地图装饰物：开局随机撒在场地里，纯装饰、不挡路。
const DECOR_PATHS: Array = [
	"res://assets/game/sprites/Decor/Rubble.png",
	"res://assets/game/sprites/Decor/Stone.png",
	"res://assets/game/sprites/Decor/Bones.png",
]
## 三种装饰的抽取权重：小碎石多、石块次之、枯骨少。
const DECOR_WEIGHTS: Array = [5, 3, 2]
## 每种装饰的显示缩放范围（碎石 / 石块 / 枯骨）；石块原来太大，收得最多。
const DECOR_SCALES: Array = [
	Vector2(0.3, 0.46),
	Vector2(0.26, 0.4),
	Vector2(0.36, 0.52),
]
const DECOR_MIN := 8
const DECOR_MAX := 12

const Characters := preload("res://scripts/data/Characters.gd")
const Bonds := preload("res://scripts/data/Bonds.gd")
const Difficulties := preload("res://scripts/data/Difficulties.gd")

## 刷怪表：tex 是贴图路径；hp / speed / dmg 是相对基础值的倍率；
## radius 是碰撞半径；scale 是贴图缩放（素材统一 150×150）。
## weight = 刷怪权重，min_wave = 从第几波开始出现。
## anim 是跑动动作：hop 跳多高、rate 步频、squash 挤压幅度、sway 摇摆、float 悬浮高度。
## 想精确调数值就照格式加一条；文件名不要和已有素材重复。
const ENEMY_VARIANTS: Array = [
	{"name": "杂兵", "tex": "res://assets/game/sprites/Enemies/Enemy_1.png", "hp": 1.0, "speed": 1.0, "dmg": 1.0, "radius": 14.0, "scale": 0.45, "weight": 26, "min_wave": 1,
		"anim": {"hop": 4.5, "rate": 1.0, "squash": 1.0, "sway": 0.04}},
	{"name": "骷髅", "tex": "res://assets/game/sprites/Enemies/Enemy_2.png", "hp": 0.7, "speed": 1.35, "dmg": 0.8, "radius": 12.0, "scale": 0.42, "weight": 30, "min_wave": 3,
		"anim": {"hop": 6.0, "rate": 1.35, "squash": 1.2, "sway": 0.07}},
	{"name": "角鬼", "tex": "res://assets/game/sprites/Enemies/Enemy_3.png", "hp": 0.9, "speed": 1.15, "dmg": 1.0, "radius": 14.0, "scale": 0.46, "weight": 20, "min_wave": 5,
		"anim": {"hop": 5.0, "rate": 1.15, "squash": 1.05, "sway": 0.05}},
	{"name": "喇叭", "tex": "res://assets/game/sprites/Enemies/Enemy_4.png", "hp": 1.8, "speed": 0.8, "dmg": 1.2, "radius": 18.0, "scale": 0.56, "weight": 12, "min_wave": 8,
		"anim": {"hop": 3.5, "rate": 0.8, "squash": 1.15, "sway": 0.03}},
	{"name": "重装", "tex": "res://assets/game/sprites/Enemies/Enemy_5.png", "hp": 2.4, "speed": 0.7, "dmg": 1.4, "radius": 20.0, "scale": 0.62, "weight": 12, "min_wave": 6,
		"anim": {"hop": 3.0, "rate": 0.7, "squash": 1.2, "sway": 0.025}},
	# ---- 新加的 4 种 ----
	{"name": "史莱姆", "tex": "res://assets/game/sprites/Enemies/Enemy_7.png", "hp": 0.55, "speed": 1.5, "dmg": 0.75, "radius": 11.0, "scale": 0.4, "weight": 18, "min_wave": 2,
		"anim": {"hop": 7.5, "rate": 1.55, "squash": 1.6, "sway": 0.02}},
	{"name": "独眼触手", "tex": "res://assets/game/sprites/Enemies/Enemy_6.png", "hp": 1.3, "speed": 0.95, "dmg": 1.05, "radius": 16.0, "scale": 0.58, "weight": 12, "min_wave": 5,
		"anim": {"hop": 3.0, "rate": 0.85, "squash": 0.8, "sway": 0.09, "float": 4.0},
		"ranged": {"cooldown": 3.8, "range": 380.0, "speed": 215.0, "prefer": 220.0, "windup": 0.68, "damage_mult": 0.7}},
	{"name": "眼魔", "tex": "res://assets/game/sprites/Enemies/Enemy_9.png", "hp": 2.0, "speed": 0.75, "dmg": 1.25, "radius": 19.0, "scale": 0.6, "weight": 10, "min_wave": 8,
		"anim": {"hop": 5.0, "rate": 0.9, "squash": 1.25, "sway": 0.05},
		"ranged": {"cooldown": 2.9, "range": 430.0, "speed": 245.0, "prefer": 250.0, "windup": 0.5, "damage_mult": 0.8}},
	{"name": "角魔", "tex": "res://assets/game/sprites/Enemies/Enemy_8.png", "hp": 3.0, "speed": 0.62, "dmg": 1.6, "radius": 22.0, "scale": 0.64, "weight": 8, "min_wave": 11,
		"anim": {"hop": 3.5, "rate": 0.65, "squash": 1.3, "sway": 0.03}},
]

## 自动扫描到的额外怪物（见 _register_extra_enemies）。
var extra_enemies: Array = []

const ICON_DIR := "res://assets/game/sprites/Upgrades/"

var ITEMS: Array = [
	{"id": "plate", "name": "生锈铁皮", "desc": "+2 护甲", "price": 14, "color": Color(0.62, 0.35, 0.25), "stats": {"armor": 2.0}, "icon": ICON_DIR + "4.png"},
	{"id": "weed", "name": "海藻", "desc": "+10% 攻速", "price": 14, "color": Color(0.35, 0.68, 0.42), "stats": {"attack_speed": 0.1}, "icon": ICON_DIR + "8.png"},
	{"id": "battery", "name": "旧电池", "desc": "+12% 伤害", "price": 16, "color": Color(0.42, 0.68, 0.95), "stats": {"damage": 0.12}, "icon": ICON_DIR + "11.png"},
	{"id": "charm", "name": "贝壳护符", "desc": "+15 最大生命", "price": 13, "color": Color(0.98, 0.76, 0.45), "stats": {"max_hp": 15.0}, "icon": ICON_DIR + "13.png"},
	{"id": "straw", "name": "吸管", "desc": "+0.4 生命回复/秒", "price": 13, "color": Color(0.85, 0.55, 0.7), "stats": {"regen": 0.4}, "icon": ICON_DIR + "13.png"},
	{"id": "magnet", "name": "磁铁", "desc": "+30 拾取范围", "price": 10, "color": Color(0.6, 0.6, 0.66), "stats": {"pickup": 30.0}, "icon": ICON_DIR + "8.png"},
	{"id": "cap", "name": "幸运瓶盖", "desc": "+8 幸运", "price": 12, "color": Color(1.0, 0.84, 0.3), "stats": {"luck": 8.0}, "icon": ICON_DIR + "1.png"},
	{"id": "slipper", "name": "人字拖", "desc": "+8% 移速", "price": 12, "color": Color(0.4, 0.72, 0.8), "stats": {"move_speed": 0.08}, "icon": ICON_DIR + "8.png"},
	{"id": "lens", "name": "碎镜片", "desc": "+5% 暴击", "price": 15, "color": Color(0.7, 0.85, 0.9), "stats": {"crit": 0.05}, "icon": ICON_DIR + "3.png"},
	{"id": "hook", "name": "鱼钩", "desc": "+10% 射程", "price": 12, "color": Color(0.75, 0.7, 0.55), "stats": {"range": 0.1}, "icon": ICON_DIR + "10.png"},
]

var UPGRADES: Array = [
	{"name": "生命上限", "desc": "+15 最大生命", "key": "max_hp", "value": 15.0, "icon": ICON_DIR + "13.png"},
	{"name": "伤害", "desc": "+10% 伤害", "key": "damage", "value": 0.1, "icon": ICON_DIR + "9.png"},
	{"name": "攻击速度", "desc": "+10% 攻速", "key": "attack_speed", "value": 0.1, "icon": ICON_DIR + "11.png"},
	{"name": "移动速度", "desc": "+8% 移速", "key": "move_speed", "value": 0.08, "icon": ICON_DIR + "8.png"},
	{"name": "射程", "desc": "+8% 射程", "key": "range", "value": 0.08, "icon": ICON_DIR + "2.png"},
	{"name": "暴击", "desc": "+5% 暴击", "key": "crit", "value": 0.05, "icon": ICON_DIR + "3.png"},
	{"name": "护甲", "desc": "+1 护甲", "key": "armor", "value": 1.0, "icon": ICON_DIR + "4.png"},
	{"name": "闪避", "desc": "+4% 闪避", "key": "dodge", "value": 0.04, "icon": ICON_DIR + "8.png"},
	{"name": "幸运", "desc": "+6 幸运", "key": "luck", "value": 6.0, "icon": ICON_DIR + "7.png"},
	{"name": "收获", "desc": "+3 每波废料", "key": "harvesting", "value": 3.0, "icon": ICON_DIR + "1.png"},
	{"name": "生命回复", "desc": "+0.30/秒", "key": "regen", "value": 0.3, "icon": ICON_DIR + "13.png"},
	{"name": "拾取范围", "desc": "+25 拾取范围", "key": "pickup", "value": 25.0, "icon": ICON_DIR + "8.png"},
]

var phase: String = "wave"
var wave: int = 1
var wave_left: float = 20.0
var wave_total: float = 20.0
var materials: int = 20
var level: int = 1
var xp: int = 0
var xp_next: int = 10
var pending_levels: int = 0
var kills: int = 0
var boss: Node2D = null
var toast_text: String = ""
var toast_time: float = 0.0
var debug_trace: bool = false
var auto_mode: bool = false
var fast_mode: bool = false

var _spawn_cd: float = 0.0
var _spawn_interval: float = 1.5
var _offers: Array = []
var _reroll_cost: int = 2
var _reroll_count: int = 0
var _choices: Array = []
var _shop_after_wave: bool = false
var _debug_xp: int = 0
var _debug_rich: bool = false
var _sfx: Dictionary = {}
var _sfx_cd: Dictionary = {}
var _music: AudioStreamPlayer = null
var _last_offer_kind: String = ""

# 角色（见 scripts/data/Characters.gd）
var char_def: Dictionary = {}
var _price_mult: float = 1.0
var _materials_seen: int = 0
var _material_damage_stacks: int = 0

# 难度（见 scripts/data/Difficulties.gd）
var difficulty_def: Dictionary = {}
var _difficulty: int = 1

# 模式：0 闯关，1 疯狂（自选 6 把满级武器、同种羁绊、每 5 波 BOSS）
var crazy_mode: bool = false
## 疯狂模式激活的羁绊（HUD 显示）。
var bonds: Array = []

# 本局地图
var map_index: int = 0
var _debug_map: int = -1

# 下一波预览（HUD 读取）
var next_wave_info: Dictionary = {}

# 打击感：顿帧 / 震屏节流
var _hitstop_until: int = 0
var _feel_cd: float = 0.0

@onready var player: CharacterBody2D = $Player
@onready var hud: Control = $HUD/HUDControl

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	Engine.time_scale = 1.0
	add_to_group("main")
	player.arena_bounds = PLAY_BOUNDS
	player.died.connect(_on_player_died)
	_build_walls()
	_setup_audio()
	_parse_args()
	crazy_mode = int(Profile.game_mode) == 1
	_apply_character()
	_apply_difficulty()
	if _debug_rich:
		materials += 200
	_apply_map()
	_scatter_decorations()
	_register_extra_enemies()

	hud.setup(player, self)
	hud.shop_buy.connect(_on_shop_buy)
	hud.shop_reroll.connect(_on_shop_reroll)
	hud.shop_next.connect(_on_shop_next)
	hud.levelup_pick.connect(_on_levelup_pick)
	hud.back_to_menu.connect(_back_to_menu)
	hud.pause_restart.connect(_restart_run)
	hud.pause_quit.connect(_back_to_menu)
	hud.auto_mode = auto_mode

	var mgr: Node = player.get_node("WeaponManager")
	var start_kind: String = String(char_def.weapon)
	var chosen_weapon: String = String(Profile.selected_weapon)
	if chosen_weapon != "" and mgr.WEAPON_SCRIPTS.has(chosen_weapon):
		start_kind = chosen_weapon
	if crazy_mode:
		# 疯狂模式：玩家自选的 6 把（可重复），全部 T4
		var picks: Array = []
		for k in Profile.crazy_weapons:
			var kind := String(k)
			if mgr.WEAPON_SCRIPTS.has(kind) and picks.size() < 6:
				picks.append(kind)
		if picks.size() < 6:
			# 旧存档/直接调试：用所选武器 + 随机补满，保证 6 把
			if not picks.has(start_kind):
				picks.append(start_kind)
			var pool: Array = mgr.TRASH_ORDER.duplicate()
			pool.shuffle()
			for k in pool:
				if picks.size() >= 6:
					break
				var kind := String(k)
				if not picks.has(kind):
					picks.append(kind)
		for k in picks.slice(0, 6):
			mgr.add_weapon(String(k), 4)
		# 同种武器 2 把以上激活羁绊，属性直接加到玩家身上
		bonds = Bonds.active(picks)
		for b in bonds:
			player.apply_stat(String(b.get("stat", "damage")), float(b.get("value", 0.0)))
	else:
		mgr.add_weapon(start_kind, int(char_def.tier))
	_start_wave()
	if _debug_xp > 0:
		_add_xp(_debug_xp)


## 套用「角色选择」里选的角色：贴图、初始生命/废料、属性、开局武器、商店价格。
func _apply_character() -> void:
	char_def = Characters.get_def(Profile.selected_character)
	var visual := player.get_node_or_null("Visual/Sprite") as Sprite2D
	if visual != null:
		var tex := load(String(char_def.tex)) as Texture2D
		if tex != null:
			visual.texture = tex
	player.max_hp = int(char_def.get("hp", 120))
	player.hp = player.max_hp
	materials = int(char_def.get("materials", 20))
	player.apply_stats(char_def.get("mods", {}))
	player.passive = String(char_def.get("passive", ""))
	_price_mult = float(char_def.get("price_mult", 1.0))
	if debug_trace:
		print("[run] character=", char_def.get("name"), " hp=", player.max_hp,
			" materials=", materials, " weapon=", char_def.get("weapon"), " T", char_def.get("tier"))


## 套用「角色选择」里选的难度：刷怪、伤害、掉落、Boss 血量。
func _apply_difficulty() -> void:
	_difficulty = clampi(Profile.selected_difficulty, 0, Difficulties.count() - 1)
	difficulty_def = Difficulties.get_def(_difficulty).duplicate(true)
	if crazy_mode:
		# 疯狂模式在所选难度上再抬一大档；6 把 T4 武器需要更硬的怪
		difficulty_def["enemy_hp"] = float(difficulty_def.get("enemy_hp", 1.0)) * 2.4
		difficulty_def["enemy_dmg"] = float(difficulty_def.get("enemy_dmg", 1.0)) * 1.6
		difficulty_def["enemy_speed"] = float(difficulty_def.get("enemy_speed", 1.0)) * 1.1
		difficulty_def["spawn_rate"] = float(difficulty_def.get("spawn_rate", 1.0)) * 0.5
		difficulty_def["reward"] = float(difficulty_def.get("reward", 1.0)) * 1.25
		difficulty_def["boss_hp"] = float(difficulty_def.get("boss_hp", 1.0)) * 1.6
	if debug_trace:
		print("[run] difficulty=", difficulty_def.get("level"), " ", difficulty_def.get("name"),
			" crazy=", crazy_mode)


## 随机挑一张地图铺满 1600×900 的场地，并记住上一局用的那张。
func _apply_map() -> void:
	map_index = _pick_map()
	var field := get_node_or_null("Field") as Sprite2D
	if field != null:
		var tex := load(String(MAP_PATHS[map_index])) as Texture2D
		if tex != null:
			field.texture = tex
			field.centered = true
			field.position = PLAY_BOUNDS.get_center()
			field.scale = Vector2.ONE
			field.modulate = Color(1.16, 1.14, 1.1)
	Profile.last_map = map_index
	if debug_trace:
		print("[run] map=", String(MAP_PATHS[map_index]).get_file())


func _pick_map() -> int:
	if _debug_map >= 0:
		return clampi(_debug_map, 0, MAP_PATHS.size() - 1)
	var index: int = _rng.randi_range(0, MAP_PATHS.size() - 1)
	# 两张图时避免连续两局一样，换另一张
	if MAP_PATHS.size() > 1 and index == Profile.last_map:
		index = (index + 1) % MAP_PATHS.size()
	return index


## 开局撒装饰物：碎石/石块/枯骨，纯装饰，不加碰撞。
func _scatter_decorations() -> void:
	var layer := get_node_or_null("Decorations") as Node2D
	if layer == null:
		return
	for child in layer.get_children():
		child.queue_free()
	var textures: Array = []
	var total_weight: int = 0
	for i in DECOR_PATHS.size():
		var tex := load(String(DECOR_PATHS[i])) as Texture2D
		if tex == null:
			continue
		var weight: int = int(DECOR_WEIGHTS[i]) if i < DECOR_WEIGHTS.size() else 1
		var size_range: Vector2 = DECOR_SCALES[i] if i < DECOR_SCALES.size() else Vector2(0.35, 0.55)
		textures.append({"tex": tex, "weight": weight, "scales": size_range})
		total_weight += weight
	if textures.is_empty() or total_weight <= 0:
		return

	var center := PLAY_BOUNDS.get_center()
	var points: Array = []
	var target: int = _rng.randi_range(DECOR_MIN, DECOR_MAX)
	var attempts: int = 0
	while points.size() < target and attempts < 500:
		attempts += 1
		var pos := Vector2(
			_rng.randf_range(PLAY_BOUNDS.position.x + 20.0, PLAY_BOUNDS.end.x - 20.0),
			_rng.randf_range(PLAY_BOUNDS.position.y + 20.0, PLAY_BOUNDS.end.y - 20.0))
		# 别压住玩家出生点，也别跟别的装饰挤在一起
		if pos.distance_to(center) < 150.0:
			continue
		var too_close := false
		for other in points:
			if pos.distance_to(other) < 100.0:
				too_close = true
				break
		if too_close:
			continue
		points.append(pos)

		var sprite := Sprite2D.new()
		var roll: int = _rng.randi_range(1, total_weight)
		var chosen: Dictionary = textures[0]
		for choice in textures:
			roll -= int(choice.weight)
			if roll <= 0:
				chosen = choice
				break
		sprite.texture = chosen.tex
		sprite.position = pos
		sprite.rotation = _rng.randf_range(-0.12, 0.12)
		var size_range: Vector2 = chosen.scales
		var sc := _rng.randf_range(size_range.x, size_range.y)
		sprite.scale = Vector2(sc, sc)
		sprite.flip_h = _rng.randf() < 0.5
		sprite.modulate = Color(0.86, 0.84, 0.8, 1.0)
		layer.add_child(sprite)
	if debug_trace:
		print("[run] decorations=", points.size())


func _process(delta: float) -> void:
	# 顿帧结束就恢复正常速度（用真实时间，不受 time_scale 影响）
	if _hitstop_until > 0 and Time.get_ticks_msec() >= _hitstop_until:
		_hitstop_until = 0
		Engine.time_scale = 1.0
	_feel_cd = maxf(_feel_cd - delta, 0.0)
	for key in _sfx_cd.keys():
		_sfx_cd[key] = maxf(float(_sfx_cd[key]) - delta, 0.0)
	if toast_time > 0.0:
		toast_time = maxf(toast_time - delta, 0.0)
	if phase != "wave":
		return

	if not _is_boss_wave(wave):
		wave_left -= delta
		_spawn_cd -= delta
		if _spawn_cd <= 0.0:
			_spawn_cd = _spawn_interval
			_spawn_pack()
		if wave_left <= 0.0:
			_end_wave()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R and (phase == "dead" or phase == "won"):
			get_tree().reload_current_scene()
		elif event.keycode == KEY_ESCAPE and (phase == "dead" or phase == "won"):
			_back_to_menu()


func _back_to_menu() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)


func _restart_run() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	get_tree().reload_current_scene()


# ---------------- 打击感 ----------------

## 短暂放慢游戏时间（顿帧）。
func hitstop(duration: float, scale: float = 0.1) -> void:
	if duration <= 0.0:
		return
	_hitstop_until = maxi(_hitstop_until, Time.get_ticks_msec() + int(duration * 1000.0))
	Engine.time_scale = minf(Engine.time_scale, scale)


func shake(power: float, duration: float = 0.2) -> void:
	if is_instance_valid(player):
		player.shake(power, duration)


## 命中反馈：暴击/击杀时轻微顿帧 + 震屏（带节流，避免狂闪）。
func feel_hit(crit: bool, killed: bool) -> void:
	if _feel_cd > 0.0 or (not crit and not killed):
		return
	_feel_cd = 0.09
	hitstop(0.035 if crit else 0.025, 0.12)
	shake(2.4 if crit else 1.6, 0.12)


## 玩家受伤：更明显的顿帧 + 红屏 + 震屏。
func feel_player_hurt() -> void:
	hitstop(0.06, 0.05)
	shake(7.0, 0.3)
	if hud != null and hud.has_method("hurt_flash"):
		hud.call("hurt_flash")


# ---------------- 波次 ----------------

## 这一波是不是 BOSS 波：闯关模式只有第 20 波；疯狂模式每 5 波一个。
func _is_boss_wave(w: int) -> bool:
	if crazy_mode:
		return w > 0 and w % 5 == 0
	return w >= BOSS_WAVE


func _start_wave() -> void:
	phase = "wave"
	boss = null
	wave = clampi(wave, 1, MAX_WAVE)
	wave_total = 75.0 if _is_boss_wave(wave) else minf(20.0 + float(wave - 1) * 1.5, 40.0)
	if fast_mode:
		wave_total = 2.5
	wave_left = wave_total
	_spawn_cd = 0.6
	_spawn_interval = maxf(0.55, 1.7 - float(wave) * 0.05) * float(difficulty_def.get("spawn_rate", 1.0))
	_clear_field()
	if _is_boss_wave(wave):
		_spawn_boss()
	hud.close_panels()
	get_tree().paused = false
	_toast("第 %d 波" % wave)
	_update_wave_preview()
	if debug_trace:
		print("[run] wave ", wave, " time=", wave_total)


## 算出下一波能刷到的怪，给 HUD 做预览。
func _update_wave_preview() -> void:
	if _is_boss_wave(wave):
		next_wave_info = {}
		return
	var next_wave: int = wave + 1
	var pool: Array = []
	for variant in ENEMY_VARIANTS:
		if int(variant.get("min_wave", 1)) <= next_wave:
			pool.append(variant)
	pool.sort_custom(func(a, b): return int(a.get("weight", 0)) > int(b.get("weight", 0)))
	next_wave_info = {
		"wave": next_wave,
		"enemies": pool.slice(0, 4),
		"more": maxi(pool.size() - 4, 0),
		"boss": _is_boss_wave(next_wave),
	}


func _spawn_pack() -> void:
	if _enemy_count() >= 24:
		return
	var count: int = 1 + int(wave / 10)
	for i in count:
		_queue_spawn(_edge_point())


## 先在目标点闪一个红色 ×，闪烁几次后才真正刷怪。
func _queue_spawn(pos: Vector2) -> void:
	var mark: Node2D = SPAWN_MARK.instantiate()
	mark.position = pos
	mark.delay = 0.5 + _rng.randf() * 0.2
	mark.finished.connect(_on_spawn_mark_done.bind(pos))
	add_child(mark)


func _on_spawn_mark_done(pos: Vector2) -> void:
	if phase != "wave":
		return
	_spawn_flash(pos)
	_spawn_enemy(pos)


func _spawn_flash(pos: Vector2) -> void:
	var fx: Node2D = FX.instantiate()
	fx.mode = "ring"
	fx.radius = 34.0
	fx.color = Color(1.0, 0.42, 0.28, 0.9)
	fx.line_width = 3.0
	fx.duration = 0.24
	add_child(fx)
	fx.global_position = pos


## 疯狂模式的怪物移速随波数持续加快（闯关模式保持不变）。
func _enemy_wave_speed(w: int) -> float:
	if not crazy_mode:
		return 1.0
	return 1.0 + 0.03 * float(maxi(w - 1, 0))


func _spawn_enemy(pos: Vector2) -> void:
	var variant: Dictionary = _pick_variant()
	var e: Node2D = ENEMY.instantiate()
	var hp_mult: float = float(difficulty_def.get("enemy_hp", 1.0))
	var speed_mult: float = float(difficulty_def.get("enemy_speed", 1.0))
	var dmg_mult: float = float(difficulty_def.get("enemy_dmg", 1.0))
	var base_hp: float = 14.0 + float(wave) * 5.5 + pow(float(wave), 1.3) * 1.2
	var hp: int = maxi(int(base_hp * float(variant.hp) * hp_mult), 1)
	e.max_hp = hp
	e.hp = hp
	var base_speed: float = 55.0 + float(wave) * (2.8 if crazy_mode else 2.2)
	if not crazy_mode:
		base_speed = minf(base_speed, 95.0)
	e.speed = base_speed * float(variant.speed) * speed_mult * _enemy_wave_speed(wave)
	e.contact_damage = int(round(float(mini(4 + int(float(wave) * 0.7), 15))
		* float(variant.dmg) * dmg_mult))
	var anim: Dictionary = variant.get("anim", {})
	e.anim_hop = float(anim.get("hop", 4.5))
	e.anim_rate = float(anim.get("rate", 1.0))
	e.anim_squash = float(anim.get("squash", 1.0))
	e.anim_sway = float(anim.get("sway", 0.04))
	e.anim_float = float(anim.get("float", 0.0))
	var sprite := e.get_node_or_null("Sprite") as Sprite2D
	if sprite != null:
		sprite.texture = load(String(variant.tex))
		sprite.scale = Vector2(float(variant.scale), float(variant.scale))
	var cs := e.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs != null:
		var shape := CircleShape2D.new()
		shape.radius = float(variant.radius)
		cs.shape = shape
	var shadow := e.get_node_or_null("Shadow") as Sprite2D
	if shadow != null:
		var k: float = float(variant.scale) / 0.45
		shadow.scale = Vector2(0.24 * k, 0.24 * k)
		shadow.position.y = 16.0 * k
	# ---- 远程怪：红色光球 ----
	var ranged: Dictionary = variant.get("ranged", {})
	e.shot_enabled = not ranged.is_empty()
	if e.shot_enabled:
		var contact_base: int = mini(4 + int(float(wave) * 0.7), 15)
		e.shot_cooldown = float(ranged.get("cooldown", 3.0))
		e.shot_range = float(ranged.get("range", 420.0))
		e.shot_speed = float(ranged.get("speed", 240.0))
		e.shot_windup = float(ranged.get("windup", 0.5))
		e.prefer_distance = float(ranged.get("prefer", 240.0))
		e.shot_damage = maxi(int(round(float(contact_base) * float(variant.dmg)
			* float(ranged.get("damage_mult", 0.8)) * dmg_mult)), 3)
	add_child(e)
	e.global_position = pos
	e.died.connect(_on_enemy_died.bind(e.global_position))


## 按 weight 权重随机：只从当前波次已解锁的怪里挑。
func _pick_variant() -> Dictionary:
	var pool: Array = []
	var total: int = 0
	for variant in _variant_pool():
		if wave >= int(variant.get("min_wave", 1)):
			pool.append(variant)
			total += int(variant.get("weight", 10))
	if pool.is_empty():
		return ENEMY_VARIANTS[0]
	var roll: int = _rng.randi_range(1, total)
	for variant in pool:
		roll -= int(variant.get("weight", 10))
		if roll <= 0:
			return variant
	return pool[pool.size() - 1]


func _variant_pool() -> Array:
	if extra_enemies.is_empty():
		return ENEMY_VARIANTS
	var all: Array = ENEMY_VARIANTS.duplicate()
	all.append_array(extra_enemies)
	return all


## 扫描 Enemies 目录：没写进 ENEMY_VARIANTS 的 PNG 自动加进刷怪池。
## 这样把新贴图丢进文件夹就能刷出来；想精确调数值再往 ENEMY_VARIANTS 里加一条。
func _register_extra_enemies() -> void:
	extra_enemies.clear()
	var files := DirAccess.get_files_at(ENEMY_DIR)
	if files.is_empty():
		return
	var used := {}
	for variant in ENEMY_VARIANTS:
		used[String(variant.tex).get_file()] = true
	for raw in files:
		var file := String(raw)
		if not file.to_lower().ends_with(".png") or file.begins_with("."):
			continue
		if used.has(file) or file.to_lower().begins_with("boss"):
			continue
		var path := ENEMY_DIR + file
		if not ResourceLoader.exists(path):
			push_warning("怪物素材还没被 Godot 导入，打开一次编辑器即可：%s" % path)
			continue
		var tex := load(path) as Texture2D
		if tex == null:
			continue
		var art_scale: float = EXTRA_ENEMY_HEIGHT / maxf(float(tex.get_height()), 1.0)
		extra_enemies.append({
			"name": file.get_basename(),
			"tex": path,
			"hp": 1.0,
			"speed": 1.0,
			"dmg": 1.0,
			"radius": 14.0 * (art_scale / 0.45),
			"scale": art_scale,
			"weight": 8,
			"min_wave": 1,
			"anim": {"hop": 4.5, "rate": 1.0, "squash": 1.0, "sway": 0.04},
		})
		print("[enemy] 自动登记新怪物素材：", file, "（默认数值，可在 ENEMY_VARIANTS 里调）")


func _on_enemy_died(pos: Vector2) -> void:
	kills += 1
	var base_count: int = 2
	if wave >= 8:
		base_count = 3
	if wave >= 14:
		base_count = 4
	var count: int = maxi(int(round(float(base_count) * float(difficulty_def.get("reward", 1.0)))), 1)
	for i in count:
		var offset := Vector2(_rng.randf_range(-10.0, 10.0), _rng.randf_range(-10.0, 10.0))
		call_deferred("_spawn_material", pos + offset)


func _spawn_material(pos: Vector2) -> void:
	var p: Node2D = PICKUP.instantiate()
	p.kind = "material"
	p.value = 1
	add_child(p)
	p.global_position = pos


func _end_wave() -> void:
	phase = "shop"
	_clear_enemies()
	_auto_collect()
	if pending_levels > 0:
		_show_levelup(true)
	else:
		_open_shop()
	if debug_trace:
		print("[run] wave ", wave, " end, materials=", materials, " level=", level)


func _auto_collect() -> void:
	for node in get_tree().get_nodes_in_group("pickup"):
		if not is_instance_valid(node):
			continue
		if String(node.get("kind")) == "material":
			on_material(int(node.get("value")))
			node.queue_free()


# ---------------- 经验与升级 ----------------

func on_material(value: int) -> void:
	materials += value
	_add_xp(value)
	# 节俭者被动：每收集 25 废料 +1% 伤害
	if String(char_def.get("passive", "")) == "materials_damage":
		_materials_seen += value
		while _materials_seen >= (_material_damage_stacks + 1) * 25:
			_material_damage_stacks += 1
			player.apply_stat("damage", 0.01)


func _add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_next:
		xp -= xp_next
		level += 1
		xp_next = 10 + level * 7
		pending_levels += 1
	if pending_levels > 0 and phase == "wave":
		_show_levelup(false)


func _show_levelup(after_wave: bool) -> void:
	phase = "levelup"
	_shop_after_wave = after_wave
	_choices = _roll_upgrades()
	hud.open_levelup(_choices, level)
	get_tree().paused = true
	if debug_trace:
		print("[run] level up to ", level, " choices=", _choices.size())


func _roll_upgrades() -> Array:
	var pool: Array = UPGRADES.duplicate()
	pool.shuffle()
	return pool.slice(0, 3)


func _on_levelup_pick(index: int) -> void:
	if phase != "levelup" or index < 0 or index >= _choices.size():
		return
	var pick: Dictionary = _choices[index]
	player.apply_stat(String(pick.key), float(pick.value))
	pending_levels = maxi(pending_levels - 1, 0)
	if pending_levels > 0:
		_choices = _roll_upgrades()
		hud.open_levelup(_choices, level)
		return
	hud.close_panels()
	if _shop_after_wave:
		_open_shop()
	else:
		phase = "wave"
		get_tree().paused = false


# ---------------- 商店 ----------------

func _open_shop() -> void:
	phase = "shop"
	_shop_after_wave = false
	materials += int(player.harvesting)
	_reroll_count = 0
	_reroll_cost = 2
	_offers = _roll_offers()
	hud.open_shop(_offers, _reroll_cost, wave)
	get_tree().paused = true
	if debug_trace:
		print("[run] shop open, materials=", materials, " offers=", _offers.size())


func _roll_offers() -> Array:
	var offers: Array = []
	for i in 4:
		offers.append(_make_offer())
	return offers


func _make_offer() -> Dictionary:
	if crazy_mode:
		# 疯狂模式不再出售武器，只卖属性和回复
		if _rng.randf() < 0.78:
			return _make_item_offer()
		return _make_heal_offer()
	var roll: float = _rng.randf()
	if roll < 0.62:
		return _make_weapon_offer()
	elif roll < 0.92:
		return _make_item_offer()
	return _make_heal_offer()


func _make_weapon_offer() -> Dictionary:
	var mgr: Node = player.get_node("WeaponManager")
	var kinds: Array = mgr.TRASH_ORDER
	var kind: String = String(kinds[_rng.randi_range(0, kinds.size() - 1)])
	var max_tier: int = mini(4, 1 + int(wave / 5))
	var tier: int = _rng.randi_range(1, max_tier)
	var info: Dictionary = mgr.TRASH_INFO[kind]
	var price: int = int(round(float(5 + tier * 4 + wave) * _price_mult))
	var desc := "武器"
	if mgr.can_merge(kind, tier):
		desc = "合成 → Tier %d" % (tier + 1)
	elif mgr.slot_count() >= 6:
		desc = "武器格已满"
	var art: Dictionary = mgr.WEAPON_ART[kind]
	return {
		"type": "weapon",
		"kind": kind,
		"tier": tier,
		"name": String(info.name),
		"desc": desc,
		"price": price,
		"color": info.color,
		"icon": String(art["icon"]),
		"stats": {},
		"sold": false,
	}


func _make_item_offer() -> Dictionary:
	var item: Dictionary = ITEMS[_rng.randi_range(0, ITEMS.size() - 1)]
	return {
		"type": "item",
		"id": String(item.id),
		"name": String(item.name),
		"desc": String(item.desc),
		"price": int(round(float(int(item.price) + int(wave / 3)) * _price_mult)),
		"color": item.color,
		"icon": String(item.get("icon", "")),
		"stats": item.stats.duplicate(),
		"sold": false,
	}


func _make_heal_offer() -> Dictionary:
	return {
		"type": "heal",
		"name": "热汤罐头",
		"desc": "回复 40 生命",
		"price": int(round(float(7 + wave) * _price_mult)),
		"color": Color(0.85, 0.4, 0.3),
		"icon": ICON_DIR + "13.png",
		"stats": {},
		"sold": false,
	}


func _on_shop_buy(index: int) -> void:
	if phase != "shop" or index < 0 or index >= _offers.size():
		return
	var offer: Dictionary = _offers[index]
	if bool(offer.sold) or materials < int(offer.price):
		return
	var price: int = int(offer.price)
	match String(offer.type):
		"weapon":
			var mgr: Node = player.get_node("WeaponManager")
			var res: String = mgr.add_weapon(String(offer.kind), int(offer.tier))
			if res == "full":
				_toast("武器格已满")
				return
			materials -= price
			offer.sold = true
			if res == "merged":
				_toast("合成 Tier %d" % (int(offer.tier) + 1))
		"item":
			player.apply_stats(offer.stats)
			materials -= price
			offer.sold = true
		"heal":
			player.heal(40)
			materials -= price
			offer.sold = true
	_offers[index] = offer
	hud.refresh_shop(_offers, _reroll_cost, wave)
	if debug_trace:
		print("[run] buy ", offer.type, " ", offer.name, " -> materials=", materials)


func _on_shop_reroll() -> void:
	if phase != "shop" or materials < _reroll_cost:
		return
	materials -= _reroll_cost
	_reroll_count += 1
	_reroll_cost = 2 + _reroll_count
	_offers = _roll_offers()
	hud.refresh_shop(_offers, _reroll_cost, wave)


func _on_shop_next() -> void:
	if phase != "shop":
		return
	wave += 1
	hud.close_panels()
	get_tree().paused = false
	_start_wave()


# ---------------- Boss / 结束 ----------------

func _spawn_boss() -> void:
	if crazy_mode and wave < MAX_WAVE:
		_toast("BOSS 波：废料王")
	else:
		_toast("最终 BOSS：废料王")
	var mark: Node2D = SPAWN_MARK.instantiate()
	mark.position = Vector2(1000.0, 300.0)
	mark.delay = 1.1
	mark.mark_scale = 1.4
	mark.finished.connect(_spawn_boss_now.bind(Vector2(1000.0, 300.0)))
	add_child(mark)
	if debug_trace:
		print("[run] boss spawn mark")


func _spawn_boss_now(pos: Vector2) -> void:
	if phase != "wave":
		return
	var b: Node2D = BOSS.instantiate()
	var wave_scale: float = 1.0
	if crazy_mode and wave < MAX_WAVE:
		# 5/10/15 波的 BOSS 血量逐级抬高，20 波回到完整血量
		wave_scale = 0.35 + 0.15 * float(wave / 5 - 1)
	b.max_hp = int(round(float(BOSS_HP) * float(difficulty_def.get("boss_hp", 1.0)) * wave_scale))
	b.hp = b.max_hp
	b.arena_bounds = PLAY_BOUNDS
	b.player = player
	add_child(b)
	b.global_position = pos
	b.died.connect(_on_boss_died)
	boss = b
	_spawn_flash(pos)
	if debug_trace:
		print("[run] boss spawned hp=", b.hp)


func _on_boss_died() -> void:
	if crazy_mode and wave < MAX_WAVE:
		# 疯狂模式的 5/10/15 波 BOSS 只是关底，打完进商店继续
		boss = null
		hitstop(0.08, 0.1)
		shake(6.0, 0.3)
		_end_wave()
		return
	phase = "won"
	boss = null
	_clear_enemies()
	hitstop(0.12, 0.05)
	shake(10.0, 0.5)
	hud.close_panels()
	get_tree().paused = false
	_record_run(true)


func _on_player_died() -> void:
	phase = "dead"
	Engine.time_scale = 1.0
	_clear_enemies()
	hud.close_panels()
	get_tree().paused = false
	_record_run(false)


## 把本局成绩写进 Profile（菜单「进度」面板显示）。
func _record_run(won: bool) -> void:
	if not is_instance_valid(Profile):
		return
	Profile.record_run(wave, level, won, kills, materials)


func _clear_enemies() -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(node) and node != boss:
			node.queue_free()
	for node in get_tree().get_nodes_in_group("spawn_mark"):
		if is_instance_valid(node):
			node.queue_free()
	for node in get_tree().get_nodes_in_group("enemy_orb"):
		if is_instance_valid(node):
			node.queue_free()
	for child in get_children():
		if child.is_in_group("boss_bullet") or child.is_in_group("telegraph"):
			child.queue_free()


func _clear_field() -> void:
	_clear_enemies()
	for node in get_tree().get_nodes_in_group("pickup"):
		if is_instance_valid(node):
			node.queue_free()


func _enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemies").size()


func _toast(text: String) -> void:
	toast_text = text
	toast_time = 1.6


func _setup_audio() -> void:
	_music = AudioStreamPlayer.new()
	_music.stream = load("res://assets/game/audio/Bg Music.mp3")
	var music_stream := _music.stream
	if music_stream is AudioStreamMP3:
		music_stream.loop = true
	_music.bus = Profile.BUS_MUSIC
	_music.volume_db = -18.0
	add_child(_music)
	_music.play()

	var entries := [
		["shot", "res://assets/game/audio/ShotgunFire.wav", -12.0],
		["hit", "res://assets/game/audio/EnemyHit.wav", -16.0],
		["punch", "res://assets/game/audio/Punch.mp3", -12.0],
	]
	for entry in entries:
		var p := AudioStreamPlayer.new()
		p.stream = load(String(entry[1]))
		p.bus = Profile.BUS_SFX
		p.volume_db = float(entry[2])
		add_child(p)
		_sfx[String(entry[0])] = p


func play_sfx(sfx_name: String) -> void:
	if float(_sfx_cd.get(sfx_name, 0.0)) > 0.0:
		return
	_sfx_cd[sfx_name] = 0.06
	var p = _sfx.get(sfx_name)
	if p is AudioStreamPlayer:
		p.play()


# ---------------- 场地 ----------------

func _build_walls() -> void:
	var rects := [
		Rect2(0.0, 0.0, 1600.0, 42.0),
		Rect2(0.0, 858.0, 1600.0, 42.0),
		Rect2(0.0, 0.0, 42.0, 900.0),
		Rect2(1558.0, 0.0, 42.0, 900.0),
	]
	for r in rects:
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = r.size
		shape.shape = rect
		shape.position = r.position + r.size * 0.5
		body.add_child(shape)
		add_child(body)


func _edge_point() -> Vector2:
	for attempt in 24:
		var side: int = _rng.randi_range(0, 3)
		var p := Vector2.ZERO
		match side:
			0:
				p = Vector2(_rng.randf_range(90.0, 1510.0), _rng.randf_range(80.0, 130.0))
			1:
				p = Vector2(_rng.randf_range(90.0, 1510.0), _rng.randf_range(770.0, 820.0))
			2:
				p = Vector2(_rng.randf_range(80.0, 130.0), _rng.randf_range(90.0, 810.0))
			_:
				p = Vector2(_rng.randf_range(1470.0, 1520.0), _rng.randf_range(90.0, 810.0))
		if p.distance_to(player.global_position) > 320.0:
			return p
	return Vector2(800.0, 110.0)


# ---------------- 调试 ----------------

func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	var i: int = 0
	while i < args.size():
		var arg: String = args[i]
		match arg:
			"--boss":
				wave = BOSS_WAVE
			"--rich":
				_debug_rich = true
			"--fast":
				fast_mode = true
			"--auto":
				auto_mode = true
			"--invincible":
				player.debug_invincible = true
			"--trace":
				debug_trace = true
			"--char":
				i += 1
				if i < args.size():
					Profile.selected_character = clampi(int(args[i]) - 1, 0, Characters.count() - 1)
			"--diff":
				i += 1
				if i < args.size():
					Profile.selected_difficulty = clampi(int(args[i]) - 1, 0, Difficulties.count() - 1)
			"--map":
				i += 1
				if i < args.size():
					_debug_map = clampi(int(args[i]) - 1, 0, MAP_PATHS.size() - 1)
			"--xp":
				i += 1
				if i < args.size():
					_debug_xp = int(args[i])
			"--wave":
				i += 1
				if i < args.size():
					wave = clampi(int(args[i]), 1, MAX_WAVE)
		i += 1
