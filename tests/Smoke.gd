extends Node2D

## 无头冒烟测试：装满 6 件三级武器，观察 Boss 三个阶段的全部招式。

var boss: Node2D = null
var _t: float = 0.0


func _ready() -> void:
	Profile.manual_aim = false
	Profile.game_mode = 0
	var player := load("res://scenes/Player.tscn").instantiate() as Node2D
	add_child(player)
	player.global_position = Vector2(800.0, 620.0)
	player.set("debug_invincible", true)
	var mgr := player.get_node("WeaponManager")
	for kind in ["can", "bottle", "fork", "shell", "tire", "battery"]:
		mgr.add_weapon(kind, 3)
	boss = load("res://scenes/Boss.tscn").instantiate() as Node2D
	boss.player = player
	boss.debug_turbo = true
	boss.debug_trace = true
	boss.arena_bounds = Rect2(48.0, 72.0, 1504.0, 756.0)
	add_child(boss)
	boss.global_position = Vector2(800.0, 260.0)
	boss.phase_changed.connect(_on_phase)
	boss.died.connect(_on_died)
	print("[smoke] start")


func _on_phase(num: int, label: String) -> void:
	print("[smoke] phase ", num, " ", label)


func _on_died() -> void:
	print("[smoke] boss died")


func _process(delta: float) -> void:
	_t += delta
	if _t > 2.0:
		_t = 0.0
		if boss != null and is_instance_valid(boss):
			print("[smoke] hp=", boss.get("hp"), " phase=", boss.get("phase"), " enemies=", get_tree().get_nodes_in_group("enemies").size())
