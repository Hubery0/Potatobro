extends Node2D

const ENEMY_GROUP := "enemies"

const WEAPON_SCRIPTS: Dictionary = {
	"can": preload("res://scripts/weapons/CanWeapon.gd"),
	"bottle": preload("res://scripts/weapons/BottleWeapon.gd"),
	"bone": preload("res://scripts/weapons/FishBoneWeapon.gd"),
	"fork": preload("res://scripts/weapons/ForkWeapon.gd"),
	"net": preload("res://scripts/weapons/NetWeapon.gd"),
	"battery": preload("res://scripts/weapons/BatteryWeapon.gd"),
	"tire": preload("res://scripts/weapons/TireWeapon.gd"),
	"shell": preload("res://scripts/weapons/ShellWeapon.gd"),
	"boomerang": preload("res://scripts/weapons/BoomerangWeapon.gd"),
	"frostbow": preload("res://scripts/weapons/FrostCrossbowWeapon.gd"),
	"flame": preload("res://scripts/weapons/FlameWeapon.gd"),
	"magnet": preload("res://scripts/weapons/MagnetWeapon.gd"),
	"gauntlet": preload("res://scripts/weapons/GauntletWeapon.gd"),
	"daggers": preload("res://scripts/weapons/DaggersWeapon.gd"),
	"poison": preload("res://scripts/weapons/PoisonWeapon.gd"),
	"sentry": preload("res://scripts/weapons/SentryWeapon.gd"),
}

const TRASH_ORDER := ["can", "bottle", "bone", "fork", "net", "battery", "tire", "shell", "boomerang", "frostbow", "flame", "magnet", "gauntlet", "daggers", "poison", "sentry"]

var TRASH_INFO: Dictionary = {
	"can": {"name": "手枪", "color": Color(0.42, 0.68, 0.95)},
	"bottle": {"name": "霰弹枪", "color": Color(0.85, 0.56, 0.3)},
	"bone": {"name": "战斧", "color": Color(0.45, 0.85, 0.7)},
	"fork": {"name": "长剑", "color": Color(0.55, 0.9, 0.9)},
	"net": {"name": "法杖", "color": Color(1.0, 0.8, 0.35)},
	"battery": {"name": "激光枪", "color": Color(0.9, 0.45, 0.65)},
	"tire": {"name": "电锯", "color": Color(0.85, 0.4, 0.35)},
	"shell": {"name": "钉锤", "color": Color(0.8, 0.5, 0.9)},
	"boomerang": {"name": "回旋镖", "color": Color(0.78, 0.8, 0.84)},
	"frostbow": {"name": "冰霜弩", "color": Color(0.55, 0.8, 1.0)},
	"flame": {"name": "火焰喷射器", "color": Color(1.0, 0.55, 0.2)},
	"magnet": {"name": "磁力枪", "color": Color(0.7, 0.55, 1.0)},
	"gauntlet": {"name": "格斗拳套", "color": Color(0.75, 0.3, 0.25)},
	"daggers": {"name": "双持匕首", "color": Color(0.8, 0.85, 0.9)},
	"poison": {"name": "毒液瓶", "color": Color(0.4, 0.85, 0.35)},
	"sentry": {"name": "哨戒炮", "color": Color(0.6, 0.62, 0.68)},
}

var WEAPON_ART: Dictionary = {
	"can": {
		"held": "res://assets/game/sprites/Weapons/Range/WeaponPistol.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_pistol_icon.png",
	},
	"bottle": {
		"held": "res://assets/game/sprites/Weapons/Range/WeaponShotgun.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_shotgun_icon.png",
	},
	"bone": {
		"held": "res://assets/game/sprites/Weapons/Melee/Weapon_axe.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_axe_icon.png",
	},
	"fork": {
		"held": "res://assets/game/sprites/Weapons/Melee/Weapon_sword.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_sword_icon.png",
	},
	"net": {
		"held": "res://assets/game/sprites/Weapons/Melee/Weapon_wand.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_wand_icon.png",
	},
	"battery": {
		"held": "res://assets/game/sprites/Weapons/Range/WeaponLaser.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_laser_icon.png",
	},
	"tire": {
		"held": "res://assets/game/sprites/Weapons/Melee/Weapon_chainsaw.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_chainsaw_icon.png",
	},
	"shell": {
		"held": "res://assets/game/sprites/Weapons/Melee/Weapon_mace.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_mace_icon.png",
	},
	"boomerang": {
		"held": "res://assets/game/sprites/Weapons/Range/WeaponBoomerang.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_boomerang_icon.png",
	},
	"frostbow": {
		"held": "res://assets/game/sprites/Weapons/Range/Weapon_crossbow.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_crossbow_icon.png",
	},
	"flame": {
		"held": "res://assets/game/sprites/Weapons/Range/Weapon_flamethrower.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_flamethrower_icon.png",
	},
	"magnet": {
		"held": "res://assets/game/sprites/Weapons/Range/Weapon_magnetgun.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_magnetgun_icon.png",
	},
	"gauntlet": {
		"held": "res://assets/game/sprites/Weapons/Melee/Weapon_gauntlet.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_gauntlet_icon.png",
	},
	"daggers": {
		"held": "res://assets/game/sprites/Weapons/Melee/Weapon_daggers.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_daggers_icon.png",
	},
	"poison": {
		"held": "res://assets/game/sprites/Weapons/Range/Weapon_poisonbottle.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_poisonbottle_icon.png",
	},
	"sentry": {
		"held": "res://assets/game/sprites/Weapons/Range/Weapon_sentry.png",
		"icon": "res://assets/game/sprites/Weapons/Icons/weapon_sentry_icon.png",
	},
}

signal trash_added(kind: String, result: String)

const MAX_SLOTS: int = 6

@export var refresh_interval: float = 0.5

var player: Node2D = null

## 测试用：设置后固定瞄准点/按住鼠标，避免依赖真实鼠标。
var debug_aim_pos: Vector2 = Vector2.INF
var debug_fire_held: int = -1

var _target: Node2D = null
var _elapsed: float = 0.0
var _aim_point: Node2D = null
var _last_manual: bool = false


func _enter_tree() -> void:
	player = get_parent()


func _ready() -> void:
	_aim_point = Node2D.new()
	_aim_point.name = "ManualAimPoint"
	if is_instance_valid(player):
		# 延迟挂到玩家下面：Main 的 _ready 期间直接 add_child 会撞上“父节点正在装配”
		player.add_child.call_deferred(_aim_point)
		_aim_point.position = Vector2.RIGHT * 120.0
	_last_manual = manual()
	_refresh_target()
	_rearrange()


func _process(delta: float) -> void:
	var now_manual: bool = manual()
	if now_manual != _last_manual:
		# 暂停菜单/设置里切换模式后，立刻换目标，别对着旧目标多打半秒
		_last_manual = now_manual
		_refresh_target()
	if manual() and is_instance_valid(_aim_point):
		_aim_point.global_position = debug_aim_pos if debug_aim_pos != Vector2.INF else get_global_mouse_position()
	_elapsed += delta
	if _elapsed < refresh_interval:
		return
	_elapsed = 0.0
	_refresh_target()


## 是否处于手动模式（设置里开启）。
func manual() -> bool:
	return Profile.manual_aim


## 当前是否按住左键开火；测试可覆盖。
func fire_held() -> bool:
	if debug_fire_held >= 0:
		return debug_fire_held == 1
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)


## 手动模式下的世界坐标瞄准点（鼠标位置）。
func aim_world() -> Vector2:
	if is_instance_valid(_aim_point):
		return _aim_point.global_position
	return _get_origin()


func aim_point() -> Node2D:
	return _aim_point


func get_target() -> Node2D:
	return _target


func get_weapon(kind: String, tier: int = -1) -> Node2D:
	for child in get_children():
		if child is Node2D and child.get("kind") == kind:
			if tier < 0 or int(child.get("tier")) == tier:
				return child
	return null


func add_weapon(kind: String, tier: int = 1) -> String:
	if not WEAPON_SCRIPTS.has(kind):
		return "full"
	var level: int = clampi(tier, 1, 4)
	var same := get_weapon(kind, level)
	if same != null and level < 4:
		same.upgrade()
		return "merged"
	if get_child_count() >= MAX_SLOTS:
		return "full"
	var script: Script = WEAPON_SCRIPTS[kind]
	var weapon: Node2D = script.new()
	weapon.kind = kind
	weapon.tier = level
	add_child(weapon)
	weapon.set_tier(level)
	if weapon.has_method("set_target"):
		weapon.set_target(_target)
	_rearrange()
	return "added"


func can_merge(kind: String, tier: int) -> bool:
	return tier < 4 and get_weapon(kind, tier) != null


func slot_count() -> int:
	return get_child_count()


func has_trash(kind: String) -> bool:
	return get_weapon(kind) != null


func _refresh_target() -> void:
	if manual() and is_instance_valid(_aim_point):
		_target = _aim_point
	else:
		_target = _find_nearest_enemy()
	for weapon in get_children():
		if weapon.has_method("set_target"):
			weapon.set_target(_target)


func _find_nearest_enemy() -> Node2D:
	var origin: Vector2 = _get_origin()
	var nearest: Node2D = null
	var nearest_dist_sq: float = INF
	for node in get_tree().get_nodes_in_group(ENEMY_GROUP):
		var enemy := node as Node2D
		if enemy == null or enemy.is_queued_for_deletion():
			continue
		var dist_sq: float = origin.distance_squared_to(enemy.global_position)
		if dist_sq < nearest_dist_sq:
			nearest_dist_sq = dist_sq
			nearest = enemy
	return nearest


func _get_origin() -> Vector2:
	return player.global_position if is_instance_valid(player) else Vector2.ZERO


func _rearrange() -> void:
	var weapons := get_children()
	var count: int = weapons.size()
	for i in count:
		var weapon := weapons[i]
		if weapon is Node2D:
			var ang: float = -PI * 0.5 + TAU * float(i) / float(maxi(count, 1))
			weapon.position = Vector2.RIGHT.rotated(ang) * 54.0
			weapon.queue_redraw()
