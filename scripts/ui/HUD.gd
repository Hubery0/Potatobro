extends Control

signal shop_buy(index: int)
signal shop_reroll
signal shop_next
signal levelup_pick(index: int)
signal back_to_menu
signal pause_restart
signal pause_quit

var player: Node2D = null
var main: Node2D = null
var font: Font

var mode: String = "none"
var offers: Array = []
var choices: Array = []
var reroll_cost: int = 2
var wave: int = 1
var level: int = 1
var auto_mode: bool = false

var _tex_cache: Dictionary = {}
var _shop_rects: Array[Rect2] = []
var _level_rects: Array[Rect2] = []
var _reroll_rect := Rect2()
var _next_rect := Rect2()
var _menu_rect := Rect2(520.0, 404.0, 240.0, 56.0)
var _pause_resume_rect := Rect2(470.0, 320.0, 340.0, 52.0)
var _pause_restart_rect := Rect2(470.0, 386.0, 340.0, 52.0)
var _pause_quit_rect := Rect2(470.0, 452.0, 340.0, 52.0)
var _pause_auto_rect := Rect2(600.0, 516.0, 110.0, 38.0)
var _pause_manual_rect := Rect2(720.0, 516.0, 110.0, 38.0)
var _hover: Vector2 = Vector2.ZERO
var _auto_cd: float = 0.0
var _hurt_flash: float = 0.0
var _ui_sfx: AudioStreamPlayer = null

var _card_style: StyleBoxFlat
var _card_hover: StyleBoxFlat
var _slot_style: StyleBoxFlat
var _btn_style: StyleBoxFlat
var _btn_hover: StyleBoxFlat
var _panel_style: StyleBoxFlat


func _ready() -> void:
	var sys := SystemFont.new()
	sys.font_names = PackedStringArray([
		"Microsoft YaHei", "Microsoft YaHei UI", "SimHei", "Noto Sans CJK SC", "sans-serif"
	])
	var baked := load("res://assets/game/font/Bake Soda.otf") as FontFile
	if baked != null:
		baked.fallbacks = [sys]
		font = baked
	else:
		font = sys
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 10
	_card_style = _style(Color(0.09, 0.07, 0.06, 0.94), Color(0.36, 0.3, 0.24), 12)
	_card_hover = _style(Color(0.14, 0.11, 0.08, 0.96), Color(1.0, 0.8, 0.45), 12)
	_slot_style = _style(Color(0.08, 0.07, 0.06, 0.55), Color(0.3, 0.26, 0.2), 8)
	_btn_style = _style(Color(0.16, 0.13, 0.1, 0.95), Color(0.45, 0.36, 0.26), 8)
	_btn_hover = _style(Color(0.3, 0.22, 0.12, 0.98), Color(1.0, 0.82, 0.45), 8)
	_panel_style = _style(Color(0.06, 0.05, 0.04, 0.75), Color(0.34, 0.28, 0.22, 0.7), 10)
	_ui_sfx = AudioStreamPlayer.new()
	_ui_sfx.stream = load("res://assets/game/audio/UI Pop.mp3")
	_ui_sfx.bus = Profile.BUS_SFX
	_ui_sfx.volume_db = -10.0
	add_child(_ui_sfx)


func _click() -> void:
	if _ui_sfx != null:
		_ui_sfx.play()


func _style(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	return s


func setup(p: Node2D, m: Node2D) -> void:
	player = p
	main = m


func open_shop(offer_list: Array, reroll: int, wave_num: int) -> void:
	mode = "shop"
	offers = offer_list
	reroll_cost = reroll
	wave = wave_num
	_auto_cd = 0.25
	queue_redraw()


func refresh_shop(offer_list: Array, reroll: int, wave_num: int) -> void:
	open_shop(offer_list, reroll, wave_num)


func open_levelup(choice_list: Array, lv: int) -> void:
	mode = "levelup"
	choices = choice_list
	level = lv
	_auto_cd = 0.2
	queue_redraw()


func close_panels() -> void:
	if mode == "pause":
		get_tree().paused = false
	mode = "none"
	offers = []
	choices = []
	queue_redraw()


func pause_game() -> void:
	if mode != "none" or main == null or String(main.phase) != "wave":
		return
	mode = "pause"
	get_tree().paused = true
	_click()
	queue_redraw()


func resume() -> void:
	if mode != "pause":
		return
	mode = "none"
	get_tree().paused = false
	_click()
	queue_redraw()


func _restart_run() -> void:
	if mode != "pause":
		return
	get_tree().paused = false
	_click()
	pause_restart.emit()


func _quit_run() -> void:
	if mode != "pause":
		return
	get_tree().paused = false
	_click()
	pause_quit.emit()


func hurt_flash() -> void:
	_hurt_flash = 1.0
	queue_redraw()


func _process(delta: float) -> void:
	if player == null or main == null:
		return
	_hover = get_local_mouse_position()
	_hurt_flash = maxf(_hurt_flash - delta * 4.0, 0.0)

	if auto_mode and mode != "none":
		_auto_cd -= delta
		if _auto_cd <= 0.0:
			_auto_cd = 0.35
			if mode == "levelup":
				levelup_pick.emit(0)
			elif mode == "shop":
				var bought: bool = false
				for i in offers.size():
					var offer: Dictionary = offers[i]
					if not bool(offer.sold) and int(main.materials) >= int(offer.price):
						shop_buy.emit(i)
						bought = true
						break
				if not bought:
					shop_next.emit()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var pos: Vector2 = event.position
	if mode == "none":
		var ended: bool = String(main.phase) == "dead" or String(main.phase) == "won"
		if ended and _menu_rect.has_point(pos):
			_click()
			back_to_menu.emit()
			accept_event()
		return
	if mode == "shop":
		for i in _shop_rects.size():
			if _shop_rects[i].has_point(pos):
				_click()
				shop_buy.emit(i)
				accept_event()
				return
		if _reroll_rect.has_point(pos):
			_click()
			shop_reroll.emit()
			accept_event()
			return
		if _next_rect.has_point(pos):
			_click()
			shop_next.emit()
			accept_event()
	elif mode == "levelup":
		for i in _level_rects.size():
			if _level_rects[i].has_point(pos):
				_click()
				levelup_pick.emit(i)
				accept_event()
				return
	elif mode == "pause":
		if _pause_auto_rect.has_point(pos):
			Profile.manual_aim = false
			Profile.save_profile()
			_click()
			accept_event()
		elif _pause_manual_rect.has_point(pos):
			Profile.manual_aim = true
			Profile.save_profile()
			_click()
			accept_event()
		elif _pause_resume_rect.has_point(pos):
			resume()
			accept_event()
		elif _pause_restart_rect.has_point(pos):
			_restart_run()
			accept_event()
		elif _pause_quit_rect.has_point(pos):
			_quit_run()
			accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var key := event as InputEventKey
	if key.keycode != KEY_ESCAPE:
		return
	if mode == "pause":
		resume()
		accept_event()
	elif mode == "none" and main != null and String(main.phase) == "wave":
		pause_game()
		accept_event()


# ---------------- 基础绘制 ----------------

func _tex(path: String) -> Texture2D:
	if path == "":
		return null
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path)
	return _tex_cache[path]


func _text(pos: Vector2, s: String, size: int = 14, col: Color = Color.WHITE) -> void:
	draw_string_outline(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(0.08, 0.06, 0.04, 0.85))
	draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _text_center(y: float, s: String, size: int, col: Color) -> void:
	draw_string_outline(font, Vector2(0.0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, size, 5, Color(0.06, 0.04, 0.03, 0.85))
	draw_string(font, Vector2(0.0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, size, col)


func _text_in(rect: Rect2, y: float, s: String, size: int, col: Color) -> void:
	draw_string_outline(font, Vector2(rect.position.x, y), s, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, 4, Color(0.05, 0.04, 0.03, 0.8))
	draw_string(font, Vector2(rect.position.x, y), s, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, col)


func _fmt_time(t: float) -> String:
	var sec: int = maxi(int(ceil(t)), 0)
	return "%02d:%02d" % [sec / 60, sec % 60]


## 带正负号的百分比：+5% / -8% / +0%。
func _signed(value: int) -> String:
	return ("+%d%%" % value) if value >= 0 else ("%d%%" % value)


# ---------------- 主绘制 ----------------

func _draw() -> void:
	if player == null or main == null:
		return
	_draw_low_hp()
	_draw_status()
	_draw_hurt_flash()
	if mode == "pause":
		_draw_pause()
		return
	if mode == "none":
		_draw_boss_bar()
		if String(main.phase) == "dead" or String(main.phase) == "won":
			_draw_end()
		_draw_toast()
	else:
		draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0, 0, 0, 0.68))
		_draw_boss_bar()
		if mode == "shop":
			_draw_shop()
		elif mode == "levelup":
			_draw_levelup()
	if mode == "none" and Profile.manual_aim:
		_draw_manual_ui()


## 手动模式：鼠标处画准星，底部提示。
func _draw_manual_ui() -> void:
	var m: Vector2 = get_viewport().get_mouse_position()
	var col := Color(1.0, 0.9, 0.6, 0.75)
	draw_arc(m, 9.0, 0.0, TAU, 20, col, 1.5, true)
	draw_line(m + Vector2(-15.0, 0.0), m + Vector2(-7.0, 0.0), col, 1.5, true)
	draw_line(m + Vector2(7.0, 0.0), m + Vector2(15.0, 0.0), col, 1.5, true)
	draw_line(m + Vector2(0.0, -15.0), m + Vector2(0.0, -7.0), col, 1.5, true)
	draw_line(m + Vector2(0.0, 7.0), m + Vector2(0.0, 15.0), col, 1.5, true)


func _draw_status() -> void:
	draw_style_box(_panel_style, Rect2(16.0, 12.0, 300.0, 96.0))
	draw_style_box(_panel_style, Rect2(1056.0, 10.0, 208.0, 78.0))
	if mode == "none":
		draw_style_box(_panel_style, Rect2(552.0, 4.0, 176.0, 94.0))

	var hp: int = int(player.get("hp"))
	var max_hp: int = int(player.get("max_hp"))
	var frac: float = clampf(float(hp) / float(maxi(max_hp, 1)), 0.0, 1.0)

	draw_rect(Rect2(24.0, 20.0, 280.0, 18.0), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(26.0, 22.0, 276.0 * frac, 14.0), Color(0.86, 0.32, 0.28))
	_text(Vector2(24.0, 56.0), "HP %d / %d" % [hp, max_hp], 13, Color(1, 0.95, 0.9))

	if mode == "none":
		_text_center(40.0, "第 %d 波" % int(main.wave), 26, Color(1, 0.92, 0.75))
		var crazy_boss: bool = bool(main.get("crazy_mode")) and int(main.wave) % 5 == 0
		if int(main.wave) >= 20:
			_text_center(68.0, "FINAL BOSS", 17, Color(1, 0.5, 0.35))
		elif crazy_boss:
			_text_center(68.0, "BOSS 波", 17, Color(1, 0.5, 0.35))
		else:
			_text_center(68.0, _fmt_time(float(main.wave_left)), 17, Color(1, 0.9, 0.8))
		var diff: Dictionary = main.get("difficulty_def")
		if diff != null and not diff.is_empty():
			var crazy: bool = bool(main.get("crazy_mode"))
			var mode_tag: String = " · 疯狂模式" if crazy else ""
			_text_center(90.0, "难度 %d · %s%s" % [int(diff.get("level", 1)), String(diff.get("name", "")), mode_tag],
				12, Color(1, 0.5, 0.4, 0.95) if crazy else Color(1, 0.82, 0.55, 0.85))
		if int(main.wave) < 20:
			_draw_wave_preview()

	var mat_tex := _tex("res://assets/game/sprites/Gold/gold_1.png")
	if mat_tex != null:
		draw_texture_rect(mat_tex, Rect2(1072.0, 20.0, 24.0, 24.0), false)
	_text(Vector2(1102.0, 40.0), "%d" % int(main.materials), 20, Color(1, 0.92, 0.7))

	_text(Vector2(1072.0, 76.0), "Lv.%d" % int(main.level), 14, Color(1, 1, 1, 0.9))
	draw_rect(Rect2(1114.0, 66.0, 136.0, 9.0), Color(0, 0, 0, 0.5))
	var xp_frac: float = clampf(float(main.xp) / float(maxi(int(main.xp_next), 1)), 0.0, 1.0)
	draw_rect(Rect2(1115.0, 67.0, 134.0 * xp_frac, 7.0), Color(0.55, 0.85, 0.55))

	var dmg: int = int(round(float(player.get("bonus_damage")) * 100.0))
	var aspd: int = int(round(float(player.get("bonus_attack_speed")) * 100.0))
	var rng: int = int(round(float(player.get("bonus_range")) * 100.0))
	var armor_v: int = int(player.get("armor"))
	var dodge_v: int = int(round(float(player.get("dodge")) * 100.0))
	var crit_v: int = int(round(float(player.get("crit_chance")) * 100.0))
	_text(Vector2(24.0, 78.0), "伤害 %s   攻速 %s   射程 %s" % [_signed(dmg), _signed(aspd), _signed(rng)],
		12, Color(1, 1, 1, 0.75))
	_text(Vector2(24.0, 96.0), "护甲 %d   闪避 %s   暴击 %d%%" % [armor_v, _signed(dodge_v), crit_v],
		12, Color(1, 1, 1, 0.75))

	var mgr: Node = player.get_node_or_null("WeaponManager")
	var weapons: Array = mgr.get_children() if mgr != null else []
	for i in 6:
		var r := Rect2(24.0 + float(i) * 52.0, 586.0, 44.0, 44.0)
		draw_style_box(_slot_style, r)
		if i < weapons.size():
			var w: Node = weapons[i]
			var kind: String = String(w.get("kind"))
			var art: Dictionary = mgr.WEAPON_ART
			var tex := _tex(String(art[kind]["icon"]))
			if tex != null:
				draw_texture_rect(tex, Rect2(r.position + Vector2(8.0, 5.0), Vector2(28.0, 28.0)), false)
			_text(Vector2(r.position.x + 5.0, r.end.y - 4.0), "T%d" % int(w.get("tier")), 10, Color(1, 0.9, 0.6))

	var bonds: Array = main.get("bonds")
	if bonds != null and not bonds.is_empty():
		var by := 574.0
		for b in bonds.slice(0, 3):
			_text(Vector2(24.0, by), "羁绊 %s %d · %s" % [String(b.get("name", "")), int(b.get("count", 0)),
				String(b.get("text", ""))], 11, Color(0.72, 0.9, 1.0, 0.9))
			by -= 14.0


## 下一波预览：能刷到的怪 + 数量，Boss 波提前预警。
func _draw_wave_preview() -> void:
	var info: Dictionary = main.get("next_wave_info")
	if info == null or info.is_empty():
		return
	var panel := Rect2(330.0, 4.0, 210.0, 94.0)
	draw_style_box(_panel_style, panel)
	_text(Vector2(panel.position.x + 12.0, 22.0), "下一波 · 第 %d 波" % int(info.get("wave", 0)),
		12, Color(1.0, 0.9, 0.72, 0.9))
	if bool(info.get("boss", false)):
		var boss_tex := _tex("res://assets/game/sprites/Enemies/Enemy_5.png")
		if boss_tex != null:
			draw_texture_rect(boss_tex, Rect2(panel.position.x + 12.0, 30.0, 34.0, 34.0), false)
		_text(Vector2(panel.position.x + 56.0, 52.0), "最终 BOSS", 16, Color(1.0, 0.5, 0.35))
		_text(Vector2(panel.position.x + 56.0, 72.0), "准备一下", 11, Color(1, 1, 1, 0.5))
		return
	var enemies: Array = info.get("enemies", [])
	for i in enemies.size():
		var variant: Dictionary = enemies[i]
		var tex := _tex(String(variant.get("tex", "")))
		var x: float = panel.position.x + 12.0 + float(i) * 48.0
		draw_style_box(_slot_style, Rect2(x, 28.0, 34.0, 34.0))
		if tex != null:
			draw_texture_rect(tex, Rect2(x + 2.0, 30.0, 30.0, 30.0), false)
		_text_in(Rect2(x - 7.0, 66.0, 48.0, 12.0), 76.0, String(variant.get("name", "")), 9,
			Color(1, 1, 1, 0.6))
	var more: int = int(info.get("more", 0))
	if more > 0:
		_text(Vector2(panel.end.x - 30.0, 22.0), "+%d" % more, 10, Color(1, 1, 1, 0.45))


func _draw_hurt_flash() -> void:
	if _hurt_flash <= 0.0:
		return
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.75, 0.08, 0.04, 0.24 * _hurt_flash))


## 低血量时四周泛红，越危险越明显。
func _draw_low_hp() -> void:
	var hp: int = int(player.get("hp"))
	var max_hp: int = int(player.get("max_hp"))
	if hp <= 0 or max_hp <= 0:
		return
	var frac: float = float(hp) / float(max_hp)
	if frac >= 0.3:
		return
	var k: float = clampf((0.3 - frac) / 0.3, 0.0, 1.0)
	var pulse: float = 0.55 + 0.45 * sin(Time.get_ticks_msec() * 0.006)
	var a: float = (0.10 + 0.12 * pulse) * k
	var edge: float = 84.0
	var c := Color(0.7, 0.05, 0.03, a)
	var ct := Color(0.7, 0.05, 0.03, 0.0)
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(1280, 0), Vector2(1280, edge), Vector2(0, edge)]),
		PackedColorArray([c, c, ct, ct]))
	draw_polygon(PackedVector2Array([Vector2(0, 720 - edge), Vector2(1280, 720 - edge), Vector2(1280, 720), Vector2(0, 720)]),
		PackedColorArray([ct, ct, c, c]))
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(edge, 0), Vector2(edge, 720), Vector2(0, 720)]),
		PackedColorArray([c, ct, ct, c]))
	draw_polygon(PackedVector2Array([Vector2(1280 - edge, 0), Vector2(1280, 0), Vector2(1280, 720), Vector2(1280 - edge, 720)]),
		PackedColorArray([ct, c, c, ct]))


func _draw_pause() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0, 0, 0, 0.6))
	var panel := Rect2(430.0, 170.0, 420.0, 470.0)
	draw_style_box(_panel_style, panel)
	draw_string_outline(font, Vector2(430.0, 240.0), "已暂停", HORIZONTAL_ALIGNMENT_CENTER, 420.0,
		36, 7, Color(0.05, 0.04, 0.03, 0.9))
	draw_string(font, Vector2(430.0, 240.0), "已暂停", HORIZONTAL_ALIGNMENT_CENTER, 420.0, 36,
		Color(0.97, 0.92, 0.8))
	draw_string(font, Vector2(430.0, 272.0),
		"第 %d 波 · Lv.%d · 废料 %d · 击杀 %d" % [int(main.wave), int(main.level),
		int(main.materials), int(main.kills)], HORIZONTAL_ALIGNMENT_CENTER, 420.0, 14,
		Color(1, 1, 1, 0.6))
	draw_rect(Rect2(470.0, 292.0, 340.0, 2.0), Color(1, 0.82, 0.5, 0.25))
	_draw_ui_button(_pause_resume_rect, "继续游戏", _pause_resume_rect.has_point(_hover))
	_draw_ui_button(_pause_restart_rect, "重新开始", _pause_restart_rect.has_point(_hover))
	_draw_ui_button(_pause_quit_rect, "返回主菜单", _pause_quit_rect.has_point(_hover))
	_text(Vector2(470.0, 541.0), "操作模式", 16, Color(0.95, 0.9, 0.82))
	draw_style_box(_btn_hover if not Profile.manual_aim else _btn_style, _pause_auto_rect)
	_text_in(_pause_auto_rect, 541.0, "自动", 17, Color(0.95, 0.9, 0.82))
	draw_style_box(_btn_hover if Profile.manual_aim else _btn_style, _pause_manual_rect)
	_text_in(_pause_manual_rect, 541.0, "手动", 17, Color(0.95, 0.9, 0.82))
	_text_in(Rect2(430.0, 604.0, 420.0, 20.0), 618.0, "Esc 继续", 12, Color(1, 1, 1, 0.4))


func _draw_ui_button(r: Rect2, label: String, hot: bool) -> void:
	draw_style_box(_btn_hover if hot else _btn_style, r)
	_text_in(r, r.position.y + 33.0, label, 20, Color(0.95, 0.9, 0.82))


func _draw_boss_bar() -> void:
	var b := get_tree().get_first_node_in_group("boss")
	if b == null or not is_instance_valid(b) or not b.visible:
		return
	var frac: float = clampf(float(b.get("hp")) / float(maxi(int(b.get("max_hp")), 1)), 0.0, 1.0)
	var bar := Rect2(340.0, 668.0, 600.0, 14.0)
	draw_rect(bar.grow(3.0), Color(0, 0, 0, 0.55))
	draw_rect(bar, Color(0.2, 0.08, 0.08, 0.9))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), Color(0.86, 0.3, 0.24))
	for m in [0.65, 0.3]:
		var x: float = bar.position.x + bar.size.x * float(m)
		draw_line(Vector2(x, bar.position.y), Vector2(x, bar.end.y), Color(1, 1, 1, 0.6), 1.0)
	draw_rect(Rect2(336.0, 636.0, 220.0, 26.0), Color(0, 0, 0, 0.32))
	_text(Vector2(340.0, 656.0), "废料王 · %s" % String(b.get_phase_label()), 15, Color(1, 0.9, 0.75))


func _draw_toast() -> void:
	if float(main.toast_time) <= 0.0:
		return
	var t: String = String(main.toast_text)
	if t == "":
		return
	var a: float = clampf(float(main.toast_time) / 0.5, 0.0, 1.0)
	_text_center(560.0, t, 22, Color(1.0, 0.95, 0.8, a))


func _draw_end() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0, 0, 0, 0.66))
	var won: bool = String(main.phase) == "won"
	_text_center(276.0, "第一关通过！" if won else "被冲走了", 46, Color(1.0, 0.9, 0.7))
	_text_center(330.0, "第 %d 波 · 等级 %d · 击杀 %d" % [int(main.wave), int(main.level), int(main.kills)], 18, Color(1, 1, 1, 0.75))
	_draw_button(_menu_rect, "返回主菜单", true)
	_text_center(496.0, "按 R 重开 · 按 Esc 返回主菜单", 14, Color(1, 1, 1, 0.5))


# ---------------- 商店 ----------------

func _draw_shop() -> void:
	_text_center(56.0, "垃圾商店 · 第 %d 波结束" % int(wave), 28, Color(1, 0.9, 0.7))
	_text_center(86.0, "废料 %d" % int(main.materials), 16, Color(1, 0.9, 0.65))

	_shop_rects.clear()
	for i in 4:
		var r := Rect2(110.0 + float(i) * 270.0, 112.0, 250.0, 320.0)
		_shop_rects.append(r)
		_draw_offer_card(r, offers[i] if i < offers.size() else {})

	_reroll_rect = Rect2(400.0, 470.0, 200.0, 48.0)
	_next_rect = Rect2(680.0, 470.0, 200.0, 48.0)
	_draw_button(_reroll_rect, "刷新 (%d)" % int(reroll_cost), int(main.materials) >= int(reroll_cost))
	_draw_button(_next_rect, "下一波", true)

	_text_center(700.0, "点击卡牌购买 · 同名同 Tier 自动合成 · R 仅失败/通关后可用", 12, Color(1, 1, 1, 0.4))


func _rarity_color(offer: Dictionary) -> Color:
	if String(offer.get("type", "")) == "weapon":
		match int(offer.get("tier", 1)):
			2:
				return Color(0.45, 0.85, 0.4)
			3:
				return Color(0.4, 0.65, 1.0)
			4:
				return Color(0.8, 0.5, 1.0)
		return Color(0.78, 0.78, 0.78)
	if String(offer.get("type", "")) == "heal":
		return Color(0.8, 0.8, 0.8)
	var price: int = int(offer.get("price", 0))
	if price < 16:
		return Color(0.78, 0.78, 0.78)
	if price < 20:
		return Color(0.45, 0.85, 0.4)
	return Color(0.4, 0.65, 1.0)


func _draw_offer_card(r: Rect2, offer: Dictionary) -> void:
	var sold: bool = bool(offer.get("sold", false))
	var hover: bool = r.has_point(_hover) and not sold
	draw_style_box(_card_hover if hover else _card_style, r)
	if offer.is_empty():
		return

	var rarity: Color = _rarity_color(offer)
	draw_rect(Rect2(r.position + Vector2(3.0, 3.0), r.size - Vector2(6.0, 6.0)), rarity, false, 3.0)

	var color: Color = offer.get("color", Color.WHITE)
	var icon := _tex(String(offer.get("icon", "")))
	if icon != null:
		draw_texture_rect(icon, Rect2(r.position + Vector2(93.0, 20.0), Vector2(64.0, 64.0)), false)
	else:
		draw_circle(r.position + Vector2(125.0, 52.0), 30.0, color)
		draw_string(font, Vector2(r.position.x, r.position.y + 62.0), String(offer.name).substr(0, 1),
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 26, Color(1, 1, 1, 0.95))

	_text_in(r, r.position.y + 116.0, String(offer.name), 20, Color(1, 0.93, 0.8))
	var sub: String = ""
	if String(offer.type) == "weapon":
		sub = "Tier %d" % int(offer.tier)
	_text_in(r, r.position.y + 142.0, sub, 13, Color(1, 0.8, 0.5))
	_text_in(r, r.position.y + 176.0, String(offer.desc), 14, Color(1, 1, 1, 0.8))

	var price: int = int(offer.price)
	var affordable: bool = int(main.materials) >= price
	var price_col := Color(1, 0.85, 0.45) if affordable else Color(1, 0.4, 0.35)
	_text_in(r, r.position.y + 222.0, "废料 %d" % price, 18, price_col)

	var button := Rect2(r.position.x + 20.0, r.position.y + 240.0, r.size.x - 40.0, 44.0)
	var label := "购买"
	var enabled: bool = true
	if sold:
		label = "已售出"
		enabled = false
	elif not affordable:
		label = "废料不足"
		enabled = false
	elif String(offer.type) == "weapon" and String(offer.desc) == "武器格已满":
		label = "格满"
		enabled = false
	elif String(offer.type) == "weapon" and String(offer.desc).begins_with("合成"):
		label = "合成"
	draw_style_box(_btn_hover if button.has_point(_hover) and enabled else _btn_style, button)
	_text_in(button, button.position.y + 29.0, label, 17,
		Color(1, 0.92, 0.7) if enabled else Color(1, 1, 1, 0.35))


func _draw_button(r: Rect2, label: String, enabled: bool) -> void:
	var hover: bool = r.has_point(_hover) and enabled
	draw_style_box(_btn_hover if hover else _btn_style, r)
	_text_in(r, r.position.y + 31.0, label, 18,
		Color(1, 0.92, 0.7) if enabled else Color(1, 1, 1, 0.35))


# ---------------- 升级 ----------------

func _draw_levelup() -> void:
	_text_center(112.0, "升级！Lv.%d" % int(level), 32, Color(1, 0.92, 0.7))
	_text_center(146.0, "选择一项强化", 15, Color(1, 1, 1, 0.6))

	_level_rects.clear()
	for i in 3:
		var r := Rect2(160.0 + float(i) * 330.0, 200.0, 300.0, 300.0)
		_level_rects.append(r)
		draw_style_box(_card_hover if r.has_point(_hover) else _card_style, r)
		if i < choices.size():
			var c: Dictionary = choices[i]
			var icon := _tex(String(c.get("icon", "")))
			if icon != null:
				draw_texture_rect(icon, Rect2(r.position + Vector2(120.0, 14.0), Vector2(60.0, 60.0)), false)
			_text_in(r, r.position.y + 110.0, String(c.name), 22, Color(1, 0.9, 0.7))
			_text_in(r, r.position.y + 182.0, _upgrade_value(c), 36, Color(1, 0.85, 0.5))
			_text_in(r, r.position.y + 232.0, String(c.desc), 15, Color(1, 1, 1, 0.75))
			_text_in(r, r.position.y + 274.0, "点击选择", 13, Color(1, 1, 1, 0.4))


func _upgrade_value(c: Dictionary) -> String:
	var key: String = String(c.key)
	var v: float = float(c.value)
	match key:
		"max_hp", "armor", "luck", "harvesting", "pickup":
			return "+%d" % int(round(v))
		"regen":
			return "+%.2f" % v
		_:
			return "+%d%%" % int(round(v * 100.0))
