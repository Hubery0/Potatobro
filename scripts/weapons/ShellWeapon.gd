extends "res://scripts/weapons/Weapon.gd"

var _angle: float = 0.0
var _hit_cd: Dictionary = {}
var _orbs: Array[Sprite2D] = []


func _init() -> void:
	kind = "shell"
	display_name = "钉锤"
	base_damage = 8.0
	base_interval = 999.0


func _ready() -> void:
	super()
	set_process(false)
	var tex := load("res://assets/game/sprites/Weapons/Melee/Weapon_mace.png") as Texture2D
	if tex != null:
		for i in 4:
			var orb := Sprite2D.new()
			orb.texture = tex
			orb.scale = Vector2(0.22, 0.22)
			orb.visible = false
			add_child(orb)
			_orbs.append(orb)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	_angle += delta * TAU * 2.0
	var positions: Array[Vector2] = _shell_positions()
	for i in _orbs.size():
		var orb: Sprite2D = _orbs[i]
		orb.visible = i < positions.size()
		if orb.visible:
			orb.position = positions[i] - global_position
			orb.rotation += delta * 9.0
	for pos in positions:
		for node in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(node) or not (node is Node2D):
				continue
			if node.global_position.distance_to(pos) > 26.0:
				continue
			var id: int = node.get_instance_id()
			if _hit_cd.has(id) and float(_hit_cd[id]) > 0.0:
				continue
			_hit_cd[id] = 0.6
			var hit := roll_hit()
			node.take_damage(int(hit.damage), hit.crit)
			if tier >= 3 and node.has_method("apply_knockback"):
				node.apply_knockback((node.global_position - pos).normalized() * 55.0)
	for k in _hit_cd.keys():
		_hit_cd[k] = maxf(float(_hit_cd[k]) - delta, 0.0)


func _shell_positions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var c: Vector2 = player.global_position
	var mult: float = range_mult()
	if tier >= 3:
		out.append(c + Vector2.RIGHT.rotated(_angle) * 56.0 * mult)
		out.append(c + Vector2.RIGHT.rotated(_angle + PI) * 56.0 * mult)
		out.append(c + Vector2.RIGHT.rotated(_angle + PI * 0.5) * 78.0 * mult)
		out.append(c + Vector2.RIGHT.rotated(_angle + PI * 1.5) * 78.0 * mult)
	else:
		out.append(c + Vector2.RIGHT.rotated(_angle) * 56.0 * mult)
		out.append(c + Vector2.RIGHT.rotated(_angle + PI) * 56.0 * mult)
	return out


func _draw_icon(s: float) -> void:
	draw_circle(Vector2.ZERO, 6.0 * s, Color(0.98, 0.76, 0.45))
	draw_arc(Vector2.ZERO, 4.0 * s, 0.0, TAU, 12, Color(0.85, 0.55, 0.3), 1.5, true)
