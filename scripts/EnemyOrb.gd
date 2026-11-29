extends Area2D

## 远程怪物的红色光球：直线飞行，碰到玩家扣血，出界/超时消失。

const FX := preload("res://scenes/Fx.tscn")

@export var damage: int = 8
@export var speed: float = 240.0
@export var direction: Vector2 = Vector2.RIGHT
@export var lifetime: float = 4.0
@export var radius: float = 9.0
@export var bounds: Rect2 = Rect2(20.0, 20.0, 1560.0, 860.0)

var _age: float = 0.0
var _dead: bool = false


func _ready() -> void:
	add_to_group("enemy_orb")
	z_index = 5
	var shape := CircleShape2D.new()
	shape.radius = radius
	var collision := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision != null:
		collision.shape = shape
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_age += delta
	global_position += direction * speed * delta
	if _age >= lifetime or not bounds.has_point(global_position):
		_dead = true
		queue_free()
		return
	queue_redraw()


func _on_body_entered(body: Node) -> void:
	if _dead:
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
		_burst()
		_dead = true
		queue_free()


func _burst() -> void:
	var fx: Node2D = FX.instantiate()
	fx.mode = "ring"
	fx.radius = 26.0
	fx.color = Color(1.0, 0.35, 0.25, 0.9)
	fx.line_width = 3.0
	fx.duration = 0.22
	var world := get_parent()
	if world != null:
		world.add_child(fx)
		fx.global_position = global_position


func _draw() -> void:
	var pulse: float = 1.0 + sin(_age * 22.0) * 0.08
	# 外层光晕
	draw_circle(Vector2.ZERO, 18.0 * pulse, Color(1.0, 0.15, 0.1, 0.12))
	draw_circle(Vector2.ZERO, 12.0 * pulse, Color(1.0, 0.22, 0.12, 0.3))
	# 球体 + 高光
	draw_circle(Vector2.ZERO, 7.5 * pulse, Color(1.0, 0.38, 0.26, 0.95))
	draw_circle(Vector2(-1.2, -1.8), 3.0, Color(1.0, 0.9, 0.8, 1.0))
	# 拖尾
	var back := -direction * 10.0
	draw_circle(back, 4.5, Color(1.0, 0.25, 0.15, 0.3))
	draw_circle(back * 1.9, 3.0, Color(1.0, 0.2, 0.12, 0.14))
