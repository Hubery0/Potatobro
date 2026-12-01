extends "res://scripts/weapons/Weapon.gd"

## 法杖：周身法阵，范围内减速。法阵用贴图绘制，半径和命中半径一起随射程属性缩放。

const AURA_TEX := preload("res://assets/game/sprites/Fx/WandAura.png")

var _aura: Sprite2D = null
var _aura_rot: float = 0.0


func _init() -> void:
	kind = "net"
	display_name = "法杖"
	base_damage = 3.0
	base_interval = 0.5


func _ready() -> void:
	super()
	_aura = Sprite2D.new()
	_aura.name = "WandAura"
	_aura.texture = AURA_TEX
	# 法阵是地面效果：玩家 z=3，法阵 z=0，会压在敌人下面
	_aura.z_index = 0
	_aura.z_as_relative = false
	_aura.modulate = Color(0.85, 1.0, 0.85, 0.85)
	_aura.visible = false
	_aura_rot = randf() * TAU
	tree_exiting.connect(_free_aura)


func _free_aura() -> void:
	if is_instance_valid(_aura):
		_aura.queue_free()
	_aura = null


func _process(delta: float) -> void:
	super(delta)
	if not is_instance_valid(_aura):
		return
	if not _aura.is_inside_tree():
		# Main 的 _ready 期间不能直接 add_child，等第一帧再挂到场景里
		var world := _world()
		if world == null:
			return
		world.add_child(_aura)
	if not is_instance_valid(player):
		_aura.visible = false
		return
	var r: float = _radius()
	_aura_rot += delta * 0.35
	_aura.global_position = player.global_position
	var s: float = (r * 2.0) / float(AURA_TEX.get_width())
	_aura.scale = Vector2(s, s) * (1.0 + sin(_aura_rot * 2.0) * 0.008)
	_aura.rotation = _aura_rot
	_aura.visible = true


func _attack() -> void:
	var center: Vector2 = player.global_position
	var r: float = _radius()
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		var to: Vector2 = node.global_position - center
		if to.length() > r:
			continue
		var hit := roll_hit()
		node.take_damage(int(hit.damage), hit.crit)
		if node.has_method("apply_slow"):
			node.apply_slow(0.3, 0.6)
		if tier >= 3 and node.has_method("apply_knockback") and to.length() > 1.0:
			node.apply_knockback(-to.normalized() * 10.0)


func _radius() -> float:
	return (215.0 if tier >= 3 else 135.0) * range_mult()


func _draw_icon(s: float) -> void:
	var col := Color(0.55, 0.8, 0.62)
	draw_arc(Vector2.ZERO, 6.0 * s, 0.0, TAU, 16, col, 1.5, true)
	draw_line(Vector2(-6.0 * s, 0.0), Vector2(6.0 * s, 0.0), col, 1.0, true)
	draw_line(Vector2(0.0, -6.0 * s), Vector2(0.0, 6.0 * s), col, 1.0, true)
