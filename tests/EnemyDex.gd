extends Control

## 怪物图鉴截图：把 ENEMY_VARIANTS 里的怪排成一张图，方便看新素材/调数值。
##
##   godot --path . res://tests/EnemyDex.tscn
##   godot --path . res://tests/EnemyDex.tscn -- --out "D:/shots"
##
## 默认写到 res://docs/enemies.png。

const MainScript := preload("res://scripts/Main.gd")

var out_dir: String = "res://docs"
var _items: Array = []
var _textures: Dictionary = {}
var _font_cjk: Font
var _card: StyleBoxFlat


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_parse_args()
	_font_cjk = SystemFont.new()
	_font_cjk.font_names = PackedStringArray([
		"Microsoft YaHei", "Microsoft YaHei UI", "SimHei", "Noto Sans CJK SC", "sans-serif"
	])
	_font_cjk.font_weight = 700
	_card = StyleBoxFlat.new()
	_card.bg_color = Color(0.15, 0.135, 0.12, 1.0)
	_card.border_color = Color(0.34, 0.29, 0.24, 0.9)
	_card.set_border_width_all(2)
	_card.set_corner_radius_all(14)
	_items = MainScript.ENEMY_VARIANTS
	for variant in _items:
		var path := String(variant.tex)
		_textures[path] = load(path)
	for i in 30:
		queue_redraw()
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path := out_dir.path_join("enemies.png")
	if out_dir.begins_with("res://"):
		path = ProjectSettings.globalize_path(path)
	var err := img.save_png(path)
	if err != OK:
		push_warning("截图写入失败：%s（错误码 %d），可以加 -- --out <可写目录>" % [path, err])
	print("[dex] ", path, " ", img.get_size(), " err=", err)
	get_tree().quit()


func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	var i: int = 0
	while i < args.size():
		if String(args[i]) == "--out" and i + 1 < args.size():
			out_dir = String(args[i + 1])
			i += 2
			continue
		i += 1


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.075, 0.068, 0.06))
	for i in 6:
		draw_circle(Vector2(140 + i * 220, 120 + (i % 2) * 420), 240.0, Color(0.11, 0.1, 0.09, 0.35))
	_text_center(82.0, "怪物图鉴 · %d 种" % _items.size(), 40, Color(0.96, 0.93, 0.87))
	_text_center(112.0, "weight 是刷怪权重，min_wave 是出场波次；数值倍率见 Main.ENEMY_VARIANTS", 15,
		Color(1, 1, 1, 0.45))

	var cols := 5
	var cell_w := 228.0
	var cell_h := 252.0
	var gap := 14.0
	var x0: float = (1280.0 - (cell_w * cols + gap * (cols - 1))) * 0.5
	for i in _items.size():
		var variant: Dictionary = _items[i]
		var col := i % cols
		var row := i / cols
		var r := Rect2(x0 + float(col) * (cell_w + gap), 150.0 + float(row) * (cell_h + gap), cell_w, cell_h)
		draw_style_box(_card, r)

		var tex: Texture2D = _textures.get(String(variant.tex))
		if tex != null:
			var size := Vector2(128.0, 128.0)
			draw_texture_rect(tex, Rect2(r.get_center() - Vector2(size.x * 0.5, 128.0), size), false)

		_text_center_in(r, r.position.y + 172.0, String(variant.get("name", "?")), 22,
			Color(0.98, 0.94, 0.86))
		var ranged_tag := " · 远程" if variant.has("ranged") else ""
		_text_center_in(r, r.position.y + 200.0,
			"第 %d 波起 · 权重 %d%s" % [int(variant.get("min_wave", 1)), int(variant.get("weight", 10)), ranged_tag],
			13, Color(1, 1, 1, 0.5))
		_text_center_in(r, r.position.y + 222.0,
			"血 ×%.2f  速 ×%.2f  伤 ×%.2f" % [float(variant.hp), float(variant.speed), float(variant.dmg)],
			13, Color(1, 0.85, 0.55, 0.75))


func _text_center(y: float, s: String, font_size: int, col: Color) -> void:
	draw_string(_font_cjk, Vector2(0.0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, font_size, col)


func _text_center_in(r: Rect2, y: float, s: String, font_size: int, col: Color) -> void:
	draw_string(_font_cjk, Vector2(r.position.x, y), s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, font_size, col)
