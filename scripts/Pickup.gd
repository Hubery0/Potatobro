extends Area2D

const ICON_PATHS: Dictionary = {
	"material": "res://assets/game/sprites/Gold/gold_1.png",
	"coin": "res://assets/game/sprites/Gold/gold_2.png",
}

const COLORS: Dictionary = {
	"material": Color(0.8, 0.82, 0.86),
	"coin": Color(1.0, 0.84, 0.3),
}

var kind: String = "material"
var value: int = 1

var _time: float = 0.0
var _magnet: bool = false
var _sprite: Sprite2D = null


func _ready() -> void:
	add_to_group("pickup")
	body_entered.connect(_on_body_entered)
	_sprite = get_node_or_null("Sprite") as Sprite2D
	if _sprite != null and ICON_PATHS.has(kind):
		_sprite.texture = load(ICON_PATHS[kind])
		var sc: float = 0.42 if kind == "material" else 0.5
		_sprite.scale = Vector2(sc, sc)
	_time = randf() * TAU
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if is_instance_valid(player):
		var radius: float = float(player.get("pickup_radius"))
		if global_position.distance_to(player.global_position) < radius:
			_magnet = true
		if _magnet:
			global_position = global_position.move_toward(player.global_position, 320.0 * delta)
	if _sprite != null:
		_sprite.position.y = sin(_time * 3.0) * 3.0
	queue_redraw()


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	var main := get_tree().get_first_node_in_group("main")
	if main == null:
		main = get_tree().current_scene
	if kind == "coin":
		body.heal(5)
	elif main != null and main.has_method("on_material"):
		main.on_material(value)
		var popup := get_tree().get_first_node_in_group("damage_popup")
		if popup != null and popup.has_method("pop_gold"):
			popup.call("pop_gold", global_position + Vector2(0.0, -18.0), value)
	queue_free()


func _draw() -> void:
	var base: Color = COLORS.get(kind, Color.WHITE)
	var bob: float = sin(_time * 3.0) * 3.0
	draw_circle(Vector2(0, 4 + bob), 17.0, Color(base.r, base.g, base.b, 0.14))
	draw_arc(Vector2(0, 4 + bob), 17.0, 0.0, TAU, 24, Color(base.r, base.g, base.b, 0.35), 1.5, true)
