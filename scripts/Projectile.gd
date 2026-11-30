extends Area2D

const FX := preload("res://scenes/Fx.tscn")
const POISON_POOL := preload("res://scenes/PoisonPool.tscn")

const PROJ_ART: Dictionary = {
	"can": {"tex": "res://assets/game/sprites/Projectiles/Projectile_1.png", "scale": 0.32},
	"bottle": {"tex": "res://assets/game/sprites/Projectiles/Projectile_2.png", "scale": 0.36},
	"bone": {"tex": "res://assets/game/sprites/Weapons/Melee/Weapon_axe.png", "scale": 0.3},
	"tire": {"tex": "res://assets/game/sprites/Weapons/Melee/Weapon_chainsaw.png", "scale": 0.45},
	"shard": {"tex": "res://assets/game/sprites/Projectiles/Projectile_5.png", "scale": 0.32},
	"boomerang": {"tex": "res://assets/game/sprites/Weapons/Range/WeaponBoomerang.png", "scale": 0.2},
	"ice": {"tex": "res://assets/game/sprites/Projectiles/Projectile_ice.png", "scale": 0.32},
	"poisonbottle": {"tex": "res://assets/game/sprites/Projectiles/PoisonBottle.png", "scale": 0.6},
	"sentry": {"tex": "res://assets/game/sprites/Projectiles/SentryBullet.png", "scale": 0.3},
}

@export var damage: int = 6
@export var speed: float = 600.0
@export var direction: Vector2 = Vector2.RIGHT
@export var lifetime: float = 3.0
@export var pierce: int = 0
@export var radius: float = 6.0
@export var kind: String = "can"
@export var boomerang: bool = false
@export var return_after: float = 0.35
@export var explode_radius: float = 0.0
@export var bounces: int = 0
@export var bounds: Rect2 = Rect2(0.0, 0.0, 1600.0, 900.0)
@export var knockback: float = 0.0
@export var spin: float = 0.0
@export var crit: bool = false
@export var art_scale: float = 0.0
@export var return_speed: float = 0.0
@export var slow_percent: float = 0.0
@export var slow_duration: float = 0.0
@export var frost: int = 0
@export var freeze_duration: float = 1.2
@export var pool_radius: float = 0.0
@export var pool_damage: int = 0
@export var pool_duration: float = 3.0

var _age: float = 0.0
var _returning: bool = false
var _dead: bool = false
var _hit_ids: Dictionary = {}
var _sprite: Sprite2D = null
var _pool_spawned: bool = false


func _ready() -> void:
	var shape := CircleShape2D.new()
	shape.radius = radius
	$CollisionShape2D.shape = shape
	body_entered.connect(_on_hit_node)
	area_entered.connect(_on_hit_node)
	rotation = direction.angle()
	if kind == "boomerang":
		add_to_group("boomerang_proj")
	if kind == "sentry":
		add_to_group("sentry_bullet")
	if PROJ_ART.has(kind):
		var art: Dictionary = PROJ_ART[kind]
		_sprite = Sprite2D.new()
		_sprite.texture = load(String(art["tex"]))
		var sc: float = art_scale if art_scale > 0.0 else float(art["scale"])
		_sprite.scale = Vector2(sc, sc)
		add_child(_sprite)
		if kind == "shard":
			_sprite.modulate = Color(0.6, 0.95, 1.0)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_age += delta
	if _age >= lifetime:
		_finish()
		return

	if boomerang:
		if not _returning and _age >= return_after:
			_returning = true
			# 回旋镖回程时允许再次命中同一只怪
			if kind == "boomerang":
				_hit_ids.clear()
		if _returning:
			var p := get_tree().get_first_node_in_group("player") as Node2D
			if p == null:
				_finish()
				return
			var to := p.global_position - global_position
			if to.length() < 26.0:
				_finish()
				return
			direction = to.normalized()
			if spin != 0.0:
				rotation += spin * delta
			else:
				rotation = direction.angle()
			var back_speed: float = return_speed if return_speed > 0.0 else speed * 1.15
			global_position += direction * back_speed * delta
			return

	global_position += direction * speed * delta
	if spin != 0.0:
		rotation += spin * delta
	else:
		rotation = direction.angle()

	if bounces > 0:
		var g: Rect2 = bounds.grow(-radius)
		if global_position.x < g.position.x:
			global_position.x = g.position.x
			direction.x = absf(direction.x)
			bounces -= 1
		elif global_position.x > g.end.x:
			global_position.x = g.end.x
			direction.x = -absf(direction.x)
			bounces -= 1
		if global_position.y < g.position.y:
			global_position.y = g.position.y
			direction.y = absf(direction.y)
			bounces -= 1
		elif global_position.y > g.end.y:
			global_position.y = g.end.y
			direction.y = -absf(direction.y)
			bounces -= 1
		if bounces < 0:
			_finish()
			return
	elif not bounds.grow(24.0).has_point(global_position):
		_finish()
		return


func _on_hit_node(node: Node) -> void:
	if _dead or node == null:
		return
	if node.is_in_group("enemies") and node.has_method("take_damage"):
		var id: int = node.get_instance_id()
		if _hit_ids.has(id):
			return
		_hit_ids[id] = true
		if explode_radius > 0.0:
			_finish()
			return
		node.take_damage(damage, crit)
		if slow_percent > 0.0 and node.has_method("apply_slow"):
			node.apply_slow(slow_percent, slow_duration)
		if frost > 0 and node.has_method("apply_frost"):
			node.apply_frost(frost, freeze_duration)
		if knockback > 0.0 and node.has_method("apply_knockback"):
			node.apply_knockback(direction * knockback)
		if pierce > 0:
			pierce -= 1
		else:
			_finish()
	elif node is StaticBody2D:
		_finish()


func _finish() -> void:
	if _dead:
		return
	_dead = true
	if explode_radius > 0.0:
		_explode()
	if pool_radius > 0.0 and not _pool_spawned:
		_spawn_pool()
	queue_free()


func _spawn_pool() -> void:
	if not is_inside_tree():
		return
	var parent := get_parent()
	if parent == null:
		return
	_pool_spawned = true
	var pool: Node2D = POISON_POOL.instantiate()
	pool.radius = pool_radius
	pool.damage = pool_damage
	pool.duration = pool_duration
	parent.add_child(pool)
	pool.global_position = global_position


func _explode() -> void:
	var fx: Node2D = FX.instantiate()
	fx.mode = "ring"
	fx.radius = explode_radius
	fx.color = Color(0.55, 0.9, 1.0, 0.9)
	fx.line_width = 5.0
	fx.duration = 0.28
	get_parent().add_child(fx)
	fx.global_position = global_position
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node):
			continue
		if node is Node2D and node.global_position.distance_to(global_position) <= explode_radius + 12.0:
			if node.has_method("take_damage"):
				node.take_damage(damage, crit)


func _draw() -> void:
	if _sprite != null:
		return
	draw_circle(Vector2.ZERO, maxf(radius, 4.0), Color(0.9, 0.62, 0.3))
