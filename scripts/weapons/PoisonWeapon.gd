extends "res://scripts/weapons/Weapon.gd"

## 毒液瓶：投掷毒瓶，落地留下毒池，持续伤害并轻微减速。


func _init() -> void:
	kind = "poison"
	display_name = "毒液瓶"
	base_damage = 6.0
	base_interval = 1.7


func _attack() -> void:
	var hit := roll_hit()
	_spawn_shot(_muzzle(), _aim(), 520.0, int(hit.damage), "poisonbottle", {
		"pierce": 0,
		"radius": 10.0,
		"lifetime": 0.9,
		"spin": 8.0,
		"pool_radius": (60.0 + 4.0 * float(tier)) * range_mult(),
		"pool_damage": 2 + tier,
		"pool_duration": 3.0,
		"crit": hit.crit,
	})


func _draw_icon(s: float) -> void:
	draw_circle(Vector2(0.0, 1.0 * s), 5.5 * s, Color(0.35, 0.7, 0.3))
	draw_rect(Rect2(-2.0 * s, -7.0 * s, 4.0 * s, 4.0 * s), Color(0.55, 0.35, 0.2))
