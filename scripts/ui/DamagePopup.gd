extends Node2D

## 战斗飘字：伤害数字（白）/ 暴击（红）/ 拾取金币（黄）。
##
## 挂在 Main.tscn 里并加入 "damage_popup" 组，Enemy / Boss / Pickup 通过组找到它：
##   var popup := get_tree().get_first_node_in_group("damage_popup")
##   popup.call("pop_damage", global_position, amount, crit)
##
## 每个数字：随机左右偏移、向上飘 46px、渐隐；暴击字号更大、开头有一个放大弹跳。

const LIFETIME := 0.85
const RISE := 46.0
const MAX_ITEMS := 80

const COLOR_NORMAL := Color(1.0, 0.98, 0.94)
const COLOR_CRIT := Color(1.0, 0.27, 0.2)
const COLOR_GOLD := Color(1.0, 0.84, 0.3)
const COLOR_BURN := Color(1.0, 0.55, 0.16)
const COLOR_POISON := Color(0.5, 1.0, 0.42)

var _items: Array = []
var _font: Font


func _ready() -> void:
	add_to_group("damage_popup")
	z_index = 12
	# 商店/升级面板暂停游戏时也让数字继续飘完，别冻在画面上
	process_mode = Node.PROCESS_MODE_ALWAYS
	var sys := SystemFont.new()
	sys.font_names = PackedStringArray([
		"Microsoft YaHei", "Microsoft YaHei UI", "SimHei", "Noto Sans CJK SC", "sans-serif"
	])
	var baked := load("res://assets/game/font/Bake Soda.otf") as FontFile
	if baked != null:
		baked.fallbacks = [sys]
		_font = baked
	else:
		_font = sys


## 命中敌人：白色普通伤害 / 红色暴击。
func pop_damage(pos: Vector2, amount: int, crit: bool) -> void:
	var color := COLOR_CRIT if crit else COLOR_NORMAL
	var font_size := 34 if crit else 24
	_push(pos + Vector2(randf_range(-7.0, 7.0), randf_range(-3.0, 3.0)),
		str(maxi(amount, 0)), color, font_size, crit)


## 拾取金币：黄色 +数量。
func pop_gold(pos: Vector2, amount: int) -> void:
	_push(pos + Vector2(randf_range(-6.0, 6.0), 0.0), "+%d" % maxi(amount, 0), COLOR_GOLD, 21, false)


## 燃烧跳伤：橙色小字，和普通伤害区分开。
func pop_burn(pos: Vector2, amount: int) -> void:
	_push(pos + Vector2(randf_range(-5.0, 5.0), 0.0), str(maxi(amount, 0)), COLOR_BURN, 16, false)


## 毒池跳伤：绿色小字。
func pop_poison(pos: Vector2, amount: int) -> void:
	_push(pos + Vector2(randf_range(-5.0, 5.0), 0.0), str(maxi(amount, 0)), COLOR_POISON, 16, false)


func _push(pos: Vector2, text: String, color: Color, font_size: int, crit: bool) -> void:
	# 同一位置短时间内连续跳字时往上叠（最多叠 3 层），避免叠成一团
	var stacks: int = 0
	for item in _items:
		if stacks >= 3:
			break
		if float(item["age"]) < 0.24 and Vector2(item["pos"]).distance_to(pos) < 34.0:
			stacks += 1
			pos.y -= 21.0
	_items.append({
		"pos": pos,
		"text": text,
		"color": color,
		"size": font_size,
		"age": 0.0,
		"crit": crit,
		"drift": randf_range(-16.0, 16.0),
	})
	while _items.size() > MAX_ITEMS:
		_items.pop_front()
	queue_redraw()


func _process(delta: float) -> void:
	if _items.is_empty():
		return
	var alive: Array = []
	for item in _items:
		item["age"] = float(item["age"]) + delta
		if float(item["age"]) < LIFETIME:
			alive.append(item)
	_items = alive
	queue_redraw()


func _draw() -> void:
	if _font == null or _items.is_empty():
		return
	for item in _items:
		var age: float = float(item["age"])
		var t: float = clampf(age / LIFETIME, 0.0, 1.0)
		var alpha: float = 1.0 - t * t
		if alpha <= 0.01:
			continue
		var rise: float = RISE * (1.0 - pow(1.0 - t, 2.0))
		var pos: Vector2 = Vector2(item["pos"]) + Vector2(float(item["drift"]) * t, -rise)
		var font_size: int = int(item["size"])
		var col: Color = item["color"]
		col.a = alpha
		var pop: float = 1.0
		if bool(item["crit"]):
			pop = 1.0 + 0.5 * clampf(1.0 - age / 0.16, 0.0, 1.0)
		else:
			pop = 1.0 + 0.12 * clampf(1.0 - age / 0.12, 0.0, 1.0)
		var text := String(item["text"])
		var w: float = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_set_transform(pos, 0.0, Vector2(pop, pop))
		draw_string_outline(_font, Vector2(-w * 0.5, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			font_size, 5, Color(0.03, 0.02, 0.015, alpha * 0.9))
		draw_string(_font, Vector2(-w * 0.5, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			font_size, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
