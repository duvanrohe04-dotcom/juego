extends RefCounted
## Estilos compartidos de la interfaz (título, HUD, pausa y resultados).

const GREEN := Color("2fd39a")
const DARK := Color(0.04, 0.10, 0.07, 0.85)
const GOLD := Color("ffcc33")

static var _font: SystemFont

static func font() -> SystemFont:
	if _font == null:
		_font = SystemFont.new()
		_font.font_names = PackedStringArray(["Segoe UI Black", "Segoe UI", "Roboto", "Arial"])
		_font.font_weight = 800
	return _font

static func style(radius: int, color: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	return sb

static func label(text: String, size: int, color: Color, outline: int = 0, outline_color: Color = Color(0.05, 0.1, 0.06)) -> Label:
	var l := Label.new()
	l.text = text
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	l.add_theme_constant_override("shadow_offset_y", 2 if size > 20 else 1)
	if outline > 0:
		l.add_theme_constant_override("outline_size", outline)
		l.add_theme_color_override("font_outline_color", outline_color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func button(text: String, primary: bool, width: float = 120.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 30)
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", 13)
	var base := GREEN if primary else Color(0.06, 0.14, 0.10, 0.92)
	var txt := Color("08281c") if primary else Color.WHITE
	for st in ["normal", "hover", "pressed"]:
		var c := base
		if st == "hover":
			c = base.lightened(0.15)
		elif st == "pressed":
			c = base.darkened(0.15)
		var sb := style(15, c, GREEN if not primary else base.darkened(0.35), 0 if primary else 1)
		if primary:
			sb.border_width_bottom = 3
			sb.border_color = base.darkened(0.35)
		b.add_theme_stylebox_override(st, sb)
	var focus := style(15, Color(0, 0, 0, 0), Color.WHITE, 2)
	focus.draw_center = false
	b.add_theme_stylebox_override("focus", focus)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, txt)
	# Animación suave: crece al pasar el mouse o al enfocarlo con teclado
	var grow := func(on: bool) -> void:
		b.pivot_offset = b.size / 2.0
		b.create_tween().tween_property(b, "scale", Vector2(1.07, 1.07) if on else Vector2.ONE, 0.1)
	b.mouse_entered.connect(grow.bind(true))
	b.mouse_exited.connect(grow.bind(false))
	b.focus_entered.connect(grow.bind(true))
	b.focus_exited.connect(grow.bind(false))
	b.mouse_entered.connect(func() -> void: Audio.sfx("ui_move", 0.02))
	b.pressed.connect(func() -> void: Audio.sfx("ui_select", 0.02))
	return b

## Fondo animado + filtro + capa de interfaz para las pantallas de menú. Devuelve el Control raíz.
static func menu_scene(owner: Node2D) -> Control:
	var cam := Camera2D.new()
	cam.position = Vector2(320, 180)
	owner.add_child(cam)
	owner.add_child(load("res://scripts/forest_bg.gd").new())
	var ground = load("res://scenes/platform.tscn").instantiate()
	ground.size = Vector2(720, 40)
	ground.position = Vector2(320, 360)
	owner.add_child(ground)
	owner.add_child(load("res://scripts/post_fx.gd").new())
	var ui := CanvasLayer.new()
	ui.layer = 10
	owner.add_child(ui)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	return root

static func card(parent: Control, pos: Vector2, size: Vector2, alpha: float = 0.9) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := style(16, Color(0.04, 0.11, 0.08, alpha), Color(0.18, 0.83, 0.6, 0.45), 2)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 6
	pc.add_theme_stylebox_override("panel", sb)
	pc.position = pos
	pc.custom_minimum_size = size
	parent.add_child(pc)
	return pc

static func centered(text: String, size: int, color: Color, pos: Vector2, width: float = 640.0, outline: int = 5) -> Label:
	var l := label(text, size, color, outline)
	l.position = pos
	l.size = Vector2(width, size + 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

## Control que muestra un personaje animado (para tarjetas y menús)
static func character_preview(look: String, px_scale: float, state: String = "idle") -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(16 * px_scale, 36 * px_scale)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art = load("res://scripts/character_art.gd").new()
	art.look = look
	art.state = state
	art.scale = Vector2(px_scale, px_scale)
	art.position = Vector2(8 * px_scale, 35 * px_scale)
	holder.add_child(art)
	return holder
