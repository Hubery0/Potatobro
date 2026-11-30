extends "res://scripts/weapons/Weapon.gd"

## 回旋镖：一次最多 N 把在飞，去程和回程都带伤害，空中高速旋转。
## 升级：在飞数量 +1、镖体变大、伤害变高。
## 适合速度流：镖会追着玩家回来，边跑边打出成片的回程伤害。

const OUT_SPEED := 300.0
const BACK_SPEED := 340.0
const MAX_RANGE := 460.0

var _in_flight: int = 0


func _init() -> void:
	kind = "boomerang"
	display_name = "回旋镖"
	base_damage = 9.0
	base_interval = 0.22


## T1 三把，之后每级 +1。
func _capacity() -> int:
	return 2 + tier


func _ready_to_fire() -> bool:
	if manual():
		return _can_manual_fire() and _in_flight < _capacity()
	if not is_instance_valid(player) or not is_instance_valid(target):
		return false
	if _in_flight >= _capacity():
		return false
	return player.global_position.distance_to(target.global_position) <= MAX_RANGE


func _attack() -> void:
	var aim: Vector2 = _aim()
	var hit := roll_hit()
	# 多把同时在飞时稍微散开，避免完全叠在一起
	var offset := deg_to_rad(randf_range(-9.0, 9.0))
	var proj: Node2D = _spawn_shot(_muzzle(), aim.rotated(offset), OUT_SPEED, int(hit.damage), "boomerang", {
		"boomerang": true,
		"return_after": 0.8 + 0.06 * float(tier),
		"return_speed": BACK_SPEED,
		"pierce": 9999,
		"radius": 20.0 + 3.0 * float(tier),
		"art_scale": 0.17 + 0.02 * float(tier),
		"spin": 20.0,
		"lifetime": 3.5,
		"crit": hit.crit,
		"bounds": player.arena_bounds,
	})
	_in_flight += 1
	if proj != null:
		proj.tree_exited.connect(_on_proj_gone)


func _on_proj_gone() -> void:
	_in_flight = maxi(_in_flight - 1, 0)
