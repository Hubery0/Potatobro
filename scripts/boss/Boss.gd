extends CharacterBody2D

signal phase_changed(num: int, label: String)
signal died

const BULLET := preload("res://scenes/BossBullet.tscn")
const TELE := preload("res://scenes/Telegraph.tscn")
const ENEMY := preload("res://scenes/Enemy.tscn")
const PICKUP := preload("res://scenes/Pickup.tscn")
const FX := preload("res://scenes/Fx.tscn")

const TEX_P1 := preload("res://assets/game/sprites/Enemies/Enemy_5.png")
const TEX_P2 := preload("res://assets/game/sprites/Enemies/Enemy_3.png")
const TEX_P3 := preload("res://assets/game/sprites/Enemies/Enemy_2.png")

const C_CAN := Color(0.98, 0.82, 0.25, 0.5)
const C_COIN := Color(1.0, 0.88, 0.35, 0.5)
const C_GLASS := Color(0.45, 0.9, 1.0, 0.45)
const C_SODA := Color(0.35, 0.95, 0.65, 0.4)
const C_ELEC := Color(0.7, 0.45, 1.0, 0.5)
const C_CHARGE := Color(1.0, 0.3, 0.25, 0.45)
const C_CLAW := Color(1.0, 0.6, 0.2, 0.5)
const C_BOOM := Color(1.0, 0.55, 0.2, 0.45)
const C_COLLAPSE := Color(0.8, 0.4, 0.2, 0.45)

@export var max_hp: int = 3000
@export var arena_bounds: Rect2 = Rect2(48.0, 72.0, 1504.0, 756.0)

var hp: int = 3000
var phase: int = 1
var player: Node2D = null
var debug_turbo: bool = false
var debug_trace: bool = false

var _busy: bool = false
var _dead: bool = false
var _transitioning: bool = false
var _invuln: float = 0.0
var _stun: float = 0.0
var _attack_cd: float = 2.5
var _last_attack: String = ""
var _t: float = 0.0
var _hit_flash: float = 0.0
var _facing: Vector2 = Vector2.LEFT
var _jet_on: bool = false
var _jet_angle: float = 0.0
var _sprite: Sprite2D = null
var _base_scale := Vector2.ONE


func _ready() -> void:
	add_to_group("boss")
	add_to_group("enemies")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	hp = max_hp
	player = get_tree().get_first_node_in_group("player")
	_sprite = get_node_or_null("Sprite") as Sprite2D
	if _sprite != null:
		_sprite.texture = TEX_P1
		_base_scale = _sprite.scale
	queue_redraw()


func _physics_process(delta: float) -> void:
	_t += delta
	_hit_flash = maxf(_hit_flash - delta, 0.0)
	queue_redraw()
	if _sprite != null:
		_sprite.position.y = sin(_t * 2.2) * 4.0
		var breathe: float = sin(_t * 2.2) * 0.012
		_sprite.scale = Vector2(_base_scale.x * (1.0 + breathe), _base_scale.y * (1.0 - breathe))
		if _hit_flash > 0.0:
			_sprite.modulate = Color(1.8, 1.8, 1.8)
		elif _stun > 0.0:
			_sprite.modulate = Color(0.8, 0.85, 1.0)
		else:
			_sprite.modulate = Color.WHITE
	if _dead:
		return
	if _invuln > 0.0:
		_invuln -= delta
	if _stun > 0.0:
		_stun -= delta
		velocity = Vector2.ZERO
		if _stun <= 0.0:
			_attack_cd = 1.0
		return
	if _busy or _transitioning:
		return
	if not _player_alive():
		velocity = Vector2.ZERO
		return

	var to_p: Vector2 = player.global_position - global_position
	var dist: float = to_p.length()
	if dist > 1.0:
		_facing = to_p / dist
	if dist > 250.0:
		velocity = _facing * _speed()
	elif dist < 140.0:
		velocity = -_facing * _speed() * 0.6
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	_attack_cd -= delta
	if _attack_cd <= 0.0 and global_position.distance_to(player.global_position) < 720.0:
		_run_attack()


func get_phase_label() -> String:
	match phase:
		1:
			return "苏醒"
		2:
			return "暴走"
		_:
			return "崩坏"


func _speed() -> float:
	match phase:
		1:
			return 40.0
		2:
			return 70.0
		_:
			return 90.0


func _attack_interval() -> float:
	var base: float = 3.2
	if phase == 2:
		base = 2.6
	elif phase >= 3:
		base = 2.2
	if debug_turbo:
		base *= 0.4
	return base


func _attack_pool() -> Array:
	match phase:
		1:
			return ["can_volley", "coin_rain", "restock"]
		2:
			return ["glass_burst", "soda_jet", "puddle_shock", "charge", "can_volley"]
		_:
			return ["triple_claw", "boomerang", "collapse", "charge"]


func _player_alive() -> bool:
	if not is_instance_valid(player):
		return false
	return int(player.get("hp")) > 0


func _stop() -> bool:
	return _dead or _transitioning


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _run_attack() -> void:
	_busy = true
	velocity = Vector2.ZERO
	var pool: Array = _attack_pool()
	if phase == 1 and _player_alive() and global_position.distance_to(player.global_position) < 175.0:
		pool.append("claw")
	var pick: String = String(pool.pick_random())
	if pick == _last_attack and pool.size() > 1:
		pool.erase(pick)
		pick = String(pool.pick_random())
	_last_attack = pick
	if debug_trace:
		print("[boss] attack=", pick, " phase=", phase, " hp=", hp)
	match pick:
		"can_volley":
			await _atk_can_volley()
		"coin_rain":
			await _atk_coin_rain()
		"restock":
			await _atk_restock()
		"claw":
			await _atk_claw()
		"glass_burst":
			await _atk_glass_burst()
		"soda_jet":
			await _atk_soda_jet()
		"puddle_shock":
			await _atk_puddle_shock()
		"charge":
			await _atk_charge()
		"triple_claw":
			await _atk_triple_claw()
		"boomerang":
			await _atk_boomerang()
		"collapse":
			await _atk_collapse()
	_busy = false
	_attack_cd = _attack_interval()


# ---------------- 阶段一 ----------------

func _atk_can_volley() -> void:
	if not _player_alive():
		return
	var origin: Vector2 = _muzzle()
	var aim: Vector2 = (player.global_position - origin).normalized()
	_facing = aim
	var base_angle: float = aim.angle()
	for i in 3:
		var a: float = base_angle + deg_to_rad((float(i) - 1.0) * 12.0)
		_tele_line(origin, a, 0.8, C_CAN, 640.0, 46.0)
	await _wait(0.85)
	if _stop():
		return
	for _volley in 2:
		for i in 3:
			var a: float = base_angle + deg_to_rad((float(i) - 1.0) * 12.0)
			_spawn_bullet(origin, Vector2.RIGHT.rotated(a), 320.0, 8, "can")
		await _wait(0.32)
		if _stop():
			return
	await _wait(0.45)


func _atk_coin_rain() -> void:
	if not _player_alive():
		return
	var base: Vector2 = player.global_position
	var centers: Array[Vector2] = []
	for i in 4:
		var ang: float = randf() * TAU
		var c: Vector2 = _clamp_to_arena(base + Vector2.RIGHT.rotated(ang) * randf_range(95.0, 150.0))
		centers.append(c)
		_tele_circle(c, 55.0, 1.0, C_COIN)
	await _wait(1.05)
	if _stop():
		return
	for c in centers:
		_fx_ring(c, 55.0, Color(1.0, 0.85, 0.3, 0.9), 0.3)
		if _player_alive() and player.global_position.distance_to(c) <= 67.0:
			player.take_damage(10)
		_spawn_coin(c)
	await _wait(0.45)


func _atk_restock() -> void:
	_shake(1.2)
	await _wait(1.2)
	if _stop():
		return
	var minions: int = 0
	for node in get_tree().get_nodes_in_group("enemies"):
		if node != self and not node.is_in_group("boss"):
			minions += 1
	if minions >= 4:
		return
	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var pos: Vector2 = _clamp_to_arena(global_position + Vector2(side * 95.0, 50.0))
		_spawn_minion(pos)
	await _wait(0.6)


func _atk_claw() -> void:
	if not _player_alive():
		return
	var aim: Vector2 = (player.global_position - global_position).normalized()
	_facing = aim
	_tele_cone(global_position, aim.angle(), 0.5, C_CLAW, 165.0, 100.0)
	await _wait(0.5)
	if _stop():
		return
	_cone_hit(aim.angle(), 165.0, 100.0, 12)
	await _wait(0.5)


# ---------------- 阶段二 ----------------

func _atk_glass_burst() -> void:
	_tele_ring(global_position, 640.0, 130.0, 1.0, C_GLASS)
	await _wait(1.0)
	if _stop():
		return
	for i in 8:
		var a: float = TAU * float(i) / 8.0
		for j in 2:
			var aa: float = a + deg_to_rad(-4.0 + float(j) * 8.0)
			var pos: Vector2 = global_position + Vector2.RIGHT.rotated(aa) * 140.0
			_spawn_bullet(pos, Vector2.RIGHT.rotated(aa), 260.0, 6, "shard")
	_fx_ring(global_position, 140.0, Color(0.55, 0.95, 1.0, 0.8), 0.35)
	await _wait(0.8)


func _atk_soda_jet() -> void:
	var base_angle: float = randf() * TAU
	_jet_angle = base_angle
	for i in 3:
		_tele_cone(global_position, base_angle + TAU * float(i) / 3.0, 1.2, C_SODA, 300.0, 60.0)
	await _wait(1.2)
	if _stop():
		return
	_jet_on = true
	var t: float = 0.0
	var tick: float = 0.0
	while t < 2.5:
		if _stop():
			break
		t += get_physics_process_delta_time()
		tick += get_physics_process_delta_time()
		_jet_angle = base_angle + deg_to_rad(45.0) * t
		if tick >= 0.5:
			tick = 0.0
			_jet_damage()
		await get_tree().physics_frame
	_jet_on = false
	await _wait(0.5)


func _atk_puddle_shock() -> void:
	if not _player_alive():
		return
	var spots: Array[Vector2] = []
	for i in 3:
		var p: Vector2 = _clamp_to_arena(player.global_position + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(50.0, 150.0))
		spots.append(p)
		_tele_circle(p, 70.0, 2.0, C_ELEC)
	await _wait(2.0)
	if _stop():
		return
	for p in spots:
		_fx_ring(p, 70.0, Color(0.7, 0.5, 1.0, 0.9), 0.3)
		if _player_alive() and player.global_position.distance_to(p) <= 82.0:
			player.take_damage(8)
			player.apply_slow(0.4, 0.8)
	await _wait(0.4)


func _atk_charge() -> void:
	if not _player_alive():
		return
	var aim: Vector2 = (player.global_position - global_position).normalized()
	_facing = aim
	_tele_line(global_position, aim.angle(), 0.9, C_CHARGE, 700.0, 120.0)
	_shake(0.9)
	await _wait(0.9)
	if _stop():
		return
	var t: float = 0.0
	var hit_player: bool = false
	while t < 1.4:
		if _stop():
			break
		velocity = aim * 480.0
		move_and_slide()
		var hit_wall: bool = false
		for i in get_slide_collision_count():
			var col = get_slide_collision(i).get_collider()
			if col is StaticBody2D:
				hit_wall = true
		if hit_wall:
			velocity = Vector2.ZERO
			_stun = 2.5
			_shake(0.5)
			_fx_ring(global_position, 100.0, Color(1.0, 0.7, 0.3, 0.9), 0.35)
			break
		if not hit_player and _player_alive() and player.global_position.distance_to(global_position) < 150.0:
			player.take_damage(14)
			hit_player = true
		t += get_physics_process_delta_time()
		await get_tree().physics_frame
	velocity = Vector2.ZERO
	if _stun <= 0.0:
		await _wait(0.4)


# ---------------- 阶段三 ----------------

func _atk_triple_claw() -> void:
	for i in 3:
		if _stop():
			return
		if not _player_alive():
			return
		var aim: Vector2 = (player.global_position - global_position).normalized()
		_facing = aim
		_tele_cone(global_position, aim.angle(), 0.45, C_CLAW, 165.0, 90.0)
		await _wait(0.45)
		if _stop():
			return
		_cone_hit(aim.angle(), 165.0, 90.0, 10)
		await _wait(0.18)
	await _wait(0.4)


func _atk_boomerang() -> void:
	if not _player_alive():
		return
	var aim: Vector2 = (player.global_position - global_position).normalized()
	_facing = aim
	_tele_cone(global_position, aim.angle(), 0.8, C_BOOM, 360.0, 70.0)
	await _wait(0.8)
	if _stop():
		return
	for i in 3:
		var a: float = deg_to_rad((float(i) - 1.0) * 20.0)
		var b := _spawn_bullet(global_position, aim.rotated(a), 300.0, 12, "shell", {
			"boomerang": true,
			"out_time": 0.55,
			"lifetime": 3.0,
			"spin": 6.0,
		})
		b.anchor = self
	await _wait(1.5)


func _atk_collapse() -> void:
	for i in 5:
		if _stop():
			return
		var p: Vector2 = _clamp_to_arena(player.global_position + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(30.0, 170.0))
		_tele_circle(p, 80.0, 1.2, C_COLLAPSE)
		get_tree().create_timer(1.2, false).timeout.connect(_collapse_hit.bind(p))
		await _wait(0.45)
	await _wait(1.0)


func _collapse_hit(p: Vector2) -> void:
	if not is_instance_valid(self) or _dead:
		return
	_fx_ring(p, 80.0, Color(0.9, 0.5, 0.25, 0.85), 0.35)
	if _player_alive() and player.global_position.distance_to(p) <= 92.0:
		player.take_damage(14)


# ---------------- 伤害与阶段 ----------------

func take_damage(amount: int, crit: bool = false) -> void:
	if _dead or _invuln > 0.0:
		return
	var mult: float = 1.0
	if phase >= 3:
		mult *= 1.25
	if _stun > 0.0:
		mult *= 1.3
	var dealt: int = int(round(float(amount) * mult))
	hp = maxi(hp - dealt, 0)
	_hit_flash = 0.08
	var scene := get_tree().current_scene
	if scene != null and scene.has_method("play_sfx"):
		scene.call("play_sfx", "hit")
	var popup := get_tree().get_first_node_in_group("damage_popup")
	if popup != null and popup.has_method("pop_damage"):
		var spread := Vector2(randf_range(-76.0, 76.0), randf_range(-104.0, -46.0))
		popup.call("pop_damage", global_position + spread, dealt, crit)
	if crit:
		var m := get_tree().get_first_node_in_group("main")
		if m != null and m.has_method("feel_hit"):
			m.call("feel_hit", true, false)
	if hp <= 0:
		_die()
		return
	if phase == 1 and hp <= int(float(max_hp) * 0.65):
		_transition(2)
	elif phase == 2 and hp <= int(float(max_hp) * 0.30):
		_transition(3)


func _transition(to_phase: int) -> void:
	if _transitioning or _dead:
		return
	_transitioning = true
	_invuln = 2.2
	_busy = false
	_hit_flash = 0.0
	_jet_on = false
	_stun = 0.0
	_clear_hazards()
	_clear_minions()
	phase = to_phase
	_set_phase_texture()
	phase_changed.emit(phase, get_phase_label())
	_fx_ring(global_position, 170.0, Color(1.0, 0.75, 0.3, 0.85), 0.5)
	_shake(0.7)
	await _wait(1.5)
	_transitioning = false
	_attack_cd = 1.0
	_invuln = 0.6
	queue_redraw()


func _die() -> void:
	_dead = true
	_busy = false
	_jet_on = false
	_stun = 0.0
	remove_from_group("boss")
	remove_from_group("enemies")
	_clear_hazards()
	var cs := get_node_or_null("CollisionShape2D")
	if cs != null:
		cs.set_deferred("disabled", true)
	_fx_ring(global_position, 240.0, Color(1.0, 0.6, 0.2, 0.9), 0.8)
	for i in 5:
		var off: Vector2 = Vector2.RIGHT.rotated(TAU * float(i) / 5.0) * 60.0
		_fx_ring(global_position + off, 70.0, Color(1.0, 0.8, 0.4, 0.8), 0.5)
	_shake(1.0)
	died.emit()
	await _wait(1.0)
	hide()


# ---------------- 工具 ----------------

func _muzzle() -> Vector2:
	return global_position + _facing * 100.0


func _clamp_to_arena(p: Vector2) -> Vector2:
	return p.clamp(arena_bounds.position + Vector2(90.0, 90.0), arena_bounds.end - Vector2(90.0, 90.0))


func _spawn_bullet(pos: Vector2, dir: Vector2, spd: float, dmg: int, kind: String, opts: Dictionary = {}) -> Node2D:
	var b := BULLET.instantiate() as Node2D
	b.damage = dmg
	b.speed = spd
	b.direction = dir.normalized()
	b.kind = kind
	for key in opts:
		b.set(key, opts[key])
	get_parent().add_child(b)
	b.global_position = pos
	return b


func _spawn_minion(pos: Vector2) -> void:
	var e := ENEMY.instantiate() as Node2D
	e.hp = 12
	e.max_hp = 12
	e.speed = 60.0
	e.contact_damage = 8
	get_parent().add_child(e)
	e.global_position = pos


func _spawn_coin(pos: Vector2) -> void:
	var c := PICKUP.instantiate() as Node2D
	c.kind = "coin"
	get_parent().add_child(c)
	c.global_position = pos


func _tele_circle(pos: Vector2, r: float, dur: float, col: Color) -> void:
	var t := TELE.instantiate() as Node2D
	t.shape = "circle"
	t.radius = r
	t.duration = dur
	t.color = col
	get_parent().add_child(t)
	t.global_position = pos


func _tele_ring(center: Vector2, outer: float, inner: float, dur: float, col: Color) -> void:
	var t := TELE.instantiate() as Node2D
	t.shape = "ring"
	t.radius = outer
	t.inner_radius = inner
	t.duration = dur
	t.color = col
	get_parent().add_child(t)
	t.global_position = center


func _tele_line(origin: Vector2, angle: float, dur: float, col: Color, len: float, w: float) -> void:
	var t := TELE.instantiate() as Node2D
	t.shape = "line"
	t.length = len
	t.width = w
	t.duration = dur
	t.color = col
	t.rotation = angle
	get_parent().add_child(t)
	t.global_position = origin


func _tele_cone(origin: Vector2, angle: float, dur: float, col: Color, r: float, spread_deg: float) -> void:
	var t := TELE.instantiate() as Node2D
	t.shape = "cone"
	t.radius = r
	t.spread = spread_deg
	t.duration = dur
	t.color = col
	t.rotation = angle
	get_parent().add_child(t)
	t.global_position = origin


func _cone_hit(angle: float, reach: float, spread_deg: float, dmg: int) -> void:
	if not _player_alive():
		return
	var to: Vector2 = player.global_position - global_position
	if to.length() > reach + 16.0:
		return
	var diff: float = absf(rad_to_deg(wrapf(to.angle() - angle, -PI, PI)))
	if diff <= spread_deg * 0.5:
		player.take_damage(dmg)


func _jet_damage() -> void:
	if not _player_alive():
		return
	var to: Vector2 = player.global_position - global_position
	var dist: float = to.length()
	if dist > 300.0 or dist < 1.0:
		return
	var a: float = to.angle()
	for i in 3:
		var ja: float = _jet_angle + TAU * float(i) / 3.0
		if absf(rad_to_deg(wrapf(a - ja, -PI, PI))) <= 30.0:
			player.take_damage(4)
			return


func _fx_ring(pos: Vector2, r: float, col: Color, dur: float) -> void:
	var fx := FX.instantiate() as Node2D
	fx.mode = "ring"
	fx.radius = r
	fx.color = col
	fx.line_width = 6.0
	fx.duration = dur
	get_parent().add_child(fx)
	fx.global_position = pos


func _shake(power: float) -> void:
	if is_instance_valid(player) and player.has_method("shake"):
		player.shake(power)


func _set_phase_texture() -> void:
	if _sprite == null:
		return
	match phase:
		1:
			_sprite.texture = TEX_P1
		2:
			_sprite.texture = TEX_P2
		_:
			_sprite.texture = TEX_P3


func _clear_minions() -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		if node != self and is_instance_valid(node):
			node.queue_free()


func _clear_hazards() -> void:
	var parent := get_parent()
	if parent == null:
		return
	for child in parent.get_children():
		if child.is_in_group("boss_bullet") or child.is_in_group("telegraph"):
			child.queue_free()


# ---------------- 绘制 ----------------

func _draw() -> void:
	if _jet_on:
		for i in 3:
			var a: float = _jet_angle + TAU * float(i) / 3.0
			var pts := PackedVector2Array()
			pts.append(Vector2.ZERO)
			for k in 13:
				var aa: float = a - deg_to_rad(30.0) + deg_to_rad(60.0) * float(k) / 12.0
				pts.append(Vector2.RIGHT.rotated(aa) * 300.0)
			draw_colored_polygon(pts, Color(0.35, 0.95, 0.65, 0.16))
			draw_arc(Vector2.ZERO, 300.0, a - deg_to_rad(30.0), a + deg_to_rad(30.0), 16, Color(0.4, 1.0, 0.7, 0.5), 2.0, true)

	if _stun > 0.0:
		for i in 3:
			var a: float = _t * 4.0 + TAU * float(i) / 3.0
			draw_circle(Vector2(cos(a) * 30.0, -82.0 + sin(a) * 8.0), 5.0, Color(1.0, 0.9, 0.3, 0.9))
