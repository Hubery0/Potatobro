extends Area2D

@export var damage: int = 8
@export var speed: float = 320.0
@export var direction: Vector2 = Vector2.RIGHT
@export var lifetime: float = 4.0
@export var radius: float = 7.0
@export var kind: String = "can"
@export var boomerang: bool = false
@export var out_time: float = 0.55
@export var spin: float = 0.0

var anchor: Node2D = null

const BULLET_ART: Dictionary = {
	"can": {"tex": "res://assets/game/sprites/Projectiles/Projectile_enemy.png", "scale": 0.38},
	"shard": {"tex": "res://assets/game/sprites/Projectiles/Projectile_5.png", "scale": 0.36},
	"shell": {"tex": "res://assets/game/sprites/Weapons/Melee/Weapon_mace.png", "scale": 0.32},
}

var _age: float = 0.0
var _dead: bool = false
var _hit_cd: float = 0.0
var _sprite: Sprite2D = null


func _ready() -> void:
	add_to_group("boss_bullet")
	var shape := CircleShape2D.new()
	shape.radius = radius
	$CollisionShape2D.shape = shape
	body_entered.connect(_on_body_entered)
	rotation = direction.angle()
	if BULLET_ART.has(kind):
		var art: Dictionary = BULLET_ART[kind]
		_sprite = Sprite2D.new()
		_sprite.texture = load(String(art["tex"]))
		_sprite.scale = Vector2.ONE * float(art["scale"])
		if kind == "shard":
			_sprite.modulate = Color(0.6, 0.95, 1.0)
		add_child(_sprite)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_age += delta
	_hit_cd = maxf(_hit_cd - delta, 0.0)
	if _age > lifetime:
		queue_free()
		return

	if boomerang and _age > out_time:
		if not is_instance_valid(anchor):
			queue_free()
			return
		var to: Vector2 = anchor.global_position - global_position
		if to.length() < 46.0:
			queue_free()
			return
		direction = to.normalized()
		rotation = direction.angle()
		global_position += direction * speed * 1.1 * delta
		return

	global_position += direction * speed * delta
	if spin != 0.0:
		rotation += spin * delta
	else:
		rotation = direction.angle()


func _on_body_entered(body: Node) -> void:
	if _dead or _hit_cd > 0.0:
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
		_hit_cd = 0.9
		if not boomerang:
			_dead = true
			queue_free()


func _draw() -> void:
	if _sprite != null:
		return
	draw_circle(Vector2.ZERO, maxf(radius, 4.0), Color(0.9, 0.4, 0.35))
