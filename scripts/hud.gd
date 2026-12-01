extends CanvasLayer
## HUD: vidas, progreso, guayabas, gemas, tiempo, pausa con menú, avisos tipo "píldora",
## pantallas de resultado y controles táctiles (solo en pantallas táctiles o con --touch).

const Icon := preload("res://scripts/hud_icon.gd")
const TouchVisual := preload("res://scripts/touch_visual.gd")
const UI := preload("res://scripts/ui_kit.gd")

const MAX_HEARTS := 3
const TITLE_SCENE := "res://scenes/title.tscn"

var hearts: Array[Icon] = []
var lives_panel: Control
var progress: ProgressBar
var coin_label: Label
var coin_total: Label
var gem_label: Label
var time_label: Label
var toasts: VBoxContainer
var overlay: ColorRect
var pause_box: Control
var result_box: Control
var pause_button: Button
var pause_icon: Icon
var root: Control

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(root)

	_build_lives()
	_build_counters()
	_build_toasts()
	_build_overlay()
	_build_touch()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause") and not result_box.visible:
		toggle_pause()

# --- API pública ---

func set_stats(lives: int, coins: int, coin_max: int, gems: int) -> void:
	for i in hearts.size():
		hearts[i].kind = "heart" if i < lives else "heart_empty"
	if coin_label.text != str(coins):
		coin_label.text = str(coins)
		_punch(coin_label)
	coin_total.text = "/%d" % coin_max
	if gem_label.text != str(gems):
		gem_label.text = str(gems)
		_punch(gem_label)

func set_progress(value: float) -> void:
	progress.value = value

func set_time(seconds: float) -> void:
	time_label.text = _fmt_time(seconds)

func hurt_feedback() -> void:
	var tw := lives_panel.create_tween()
	for k in 4:
		tw.tween_property(lives_panel, "position:x", 8.0 + (4.0 if k % 2 == 0 else -4.0), 0.04)
	tw.tween_property(lives_panel, "position:x", 8.0, 0.04)

func toast(text: String, icon: String = "leaf", duration: float = 2.2) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UI.style(14, UI.DARK))
	pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hb := _hbox(6)
	pc.add_child(hb)
	hb.add_child(_icon(icon, 12))
	hb.add_child(UI.label(text, 10, Color(0.95, 0.97, 0.93)))
	if icon == "leaf":
		hb.add_child(_icon("dot", 5))
	toasts.add_child(pc)
	pc.modulate.a = 0.0
	pc.scale = Vector2(0.8, 0.8)
	var tw := pc.create_tween().set_parallel()
	tw.tween_property(pc, "modulate:a", 1.0, 0.25)
	tw.tween_property(pc, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(duration)
	tw.chain().tween_property(pc, "modulate:a", 0.0, 0.4)
	tw.chain().tween_callback(pc.queue_free)

func toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	Audio.sfx("pause", 0.0)
	overlay.visible = paused
	pause_box.visible = paused
	pause_icon.kind = "play" if paused else "pause"
	if paused:
		_pop_in(pause_box)
		(pause_box.find_child("Continuar", true, false) as Button).grab_focus()

## Muestra el panel de resultado. stars < 0 oculta las estrellas.
func show_result(title: String, lines: Array, stars: int, primary: String, on_primary: Callable) -> void:
	get_tree().paused = true
	pause_button.visible = false
	overlay.visible = true
	for c in result_box.get_children():
		c.queue_free()
	var panel := _card(result_box)
	var vb := panel.get_child(0) as VBoxContainer
	var t := UI.label(title, 24, UI.GOLD, 10, Color("3a1f05"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	if stars >= 0:
		var row := _hbox(8)
		vb.add_child(row)
		for i in 3:
			var st := _icon("star" if i < stars else "star_empty", 26)
			st.pivot_offset = Vector2(13, 13)
			st.scale = Vector2.ZERO
			row.add_child(st)
			var tw := st.create_tween()
			tw.tween_interval(0.25 + i * 0.2)
			tw.tween_property(st, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for line in lines:
		var l := UI.label(str(line), 11, Color(0.92, 0.97, 0.94))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(l)
	var buttons := _hbox(10)
	vb.add_child(buttons)
	var b1 := UI.button(primary, true)
	b1.pressed.connect(on_primary)
	buttons.add_child(b1)
	var b2 := UI.button("Niveles", false, 90)
	b2.pressed.connect(func() -> void: Fader.go("res://scenes/levels.tscn"))
	buttons.add_child(b2)
	result_box.visible = true
	_pop_in(result_box)
	b1.grab_focus()

# --- Construcción ---

func _build_lives() -> void:
	var hb := _panel(root)
	lives_panel = hb.get_parent() as Control
	lives_panel.position = Vector2(8, 8)
	hb.add_child(_icon("badge", 20))
	for i in MAX_HEARTS:
		var h := _icon("heart", 13)
		hearts.append(h)
		hb.add_child(h)

	progress = ProgressBar.new()
	progress.show_percentage = false
	progress.min_value = 0.0
	progress.max_value = 1.0
	progress.step = 0.001
	progress.position = Vector2(12, 40)
	progress.size = Vector2(88, 5)
	progress.custom_minimum_size = Vector2(88, 5)
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := UI.style(3, Color(0, 0, 0, 0.55))
	bg.content_margin_top = 0
	bg.content_margin_bottom = 0
	var fill := UI.style(3, Color("3ddc97"))
	fill.content_margin_top = 0
	fill.content_margin_bottom = 0
	progress.add_theme_stylebox_override("background", bg)
	progress.add_theme_stylebox_override("fill", fill)
	root.add_child(progress)

func _build_counters() -> void:
	var row := _hbox(8)
	row.position = Vector2(0, 8)
	row.size = Vector2(640, 28)
	root.add_child(row)

	var coins := _panel(row)
	coins.add_child(_icon("guayaba", 18))
	coin_label = UI.label("0", 17, Color.WHITE)
	coins.add_child(coin_label)
	coin_total = UI.label("/0", 9, Color(1, 1, 1, 0.55))
	coins.add_child(coin_total)

	var gems := _panel(row)
	gems.add_child(_icon("gem", 18))
	gem_label = UI.label("0", 17, Color("4fe0b0"))
	gems.add_child(gem_label)

	var clock := _panel(row)
	clock.add_child(_icon("clock", 14))
	time_label = UI.label("0:00", 12, Color(1, 1, 1, 0.9))
	clock.add_child(time_label)

	pause_button = Button.new()
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.position = Vector2(602, 8)
	pause_button.custom_minimum_size = Vector2(30, 28)
	pause_button.size = Vector2(30, 28)
	pause_button.pivot_offset = Vector2(15, 14)
	pause_button.add_theme_stylebox_override("normal", UI.style(10, UI.DARK))
	pause_button.add_theme_stylebox_override("hover", UI.style(10, Color(0.1, 0.32, 0.22, 0.95), UI.GREEN, 1))
	pause_button.add_theme_stylebox_override("pressed", UI.style(10, Color(0.12, 0.4, 0.28, 0.95), UI.GREEN, 1))
	pause_button.pressed.connect(toggle_pause)
	pause_button.mouse_entered.connect(func() -> void: pause_button.create_tween().tween_property(pause_button, "scale", Vector2(1.1, 1.1), 0.1))
	pause_button.mouse_exited.connect(func() -> void: pause_button.create_tween().tween_property(pause_button, "scale", Vector2.ONE, 0.1))
	root.add_child(pause_button)
	pause_icon = _icon("pause", 12)
	pause_icon.position = Vector2(9, 8)
	pause_icon.size = Vector2(12, 12)
	pause_button.add_child(pause_icon)

func _build_toasts() -> void:
	toasts = VBoxContainer.new()
	toasts.position = Vector2(0, 96)
	toasts.size = Vector2(640, 120)
	toasts.add_theme_constant_override("separation", 6)
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(toasts)

func _build_overlay() -> void:
	overlay = ColorRect.new()
	overlay.color = Color(0.02, 0.06, 0.04, 0.6)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	root.add_child(overlay)

	pause_box = _center_box()
	var card := _card(pause_box)
	var vb := card.get_child(0) as VBoxContainer
	var t := UI.label("PAUSA", 26, Color.WHITE, 10)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	var cont := UI.button("Continuar", true, 150)
	cont.name = "Continuar"
	cont.pressed.connect(toggle_pause)
	vb.add_child(cont)
	var again := UI.button("Reiniciar nivel", false, 150)
	again.pressed.connect(func() -> void: Fader.reload())
	vb.add_child(again)
	var menu := UI.button("Menú principal", false, 150)
	menu.pressed.connect(func() -> void: Fader.go(TITLE_SCENE))
	vb.add_child(menu)
	var hint := UI.label("Esc / P continuar  ·  C / Tab cambia personaje", 8, Color(1, 1, 1, 0.6))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(hint)

	result_box = _center_box()

func _center_box() -> Control:
	var box := CenterContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.visible = false
	root.add_child(box)
	return box

func _card(parent: Control) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := UI.style(18, Color(0.04, 0.11, 0.08, 0.95), Color(0.18, 0.83, 0.6, 0.5), 2)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	sb.shadow_color = Color(0, 0, 0, 0.4)
	sb.shadow_size = 8
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	pc.add_child(vb)
	return pc

func _pop_in(c: Control) -> void:
	c.pivot_offset = Vector2(320, 180)
	c.scale = Vector2(0.85, 0.85)
	c.modulate.a = 0.0
	var tw := c.create_tween().set_parallel()
	tw.tween_property(c, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "modulate:a", 1.0, 0.2)

func _build_touch() -> void:
	var forced := OS.get_cmdline_user_args().has("--touch")
	if not (DisplayServer.is_touchscreen_available() or forced):
		return
	var holder := Node2D.new()
	holder.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(holder)
	var pad := TouchVisual.new()
	pad.kind = "pad"
	pad.radius = 50.0
	pad.position = Vector2(78, 300)
	holder.add_child(pad)
	_touch_button(holder, "move_left", Vector2(50, 300), 20.0, "<", Color("1d3a2c", 0.6))
	_touch_button(holder, "move_right", Vector2(106, 300), 20.0, ">", Color("1d3a2c", 0.6))
	_touch_button(holder, "switch_character", Vector2(528, 318), 20.0, "CAMBIAR", Color("f5a524"))
	_touch_button(holder, "jump", Vector2(592, 298), 28.0, "SALTO", UI.GREEN)

func _touch_button(parent: Node, action: String, pos: Vector2, r: float, text: String, color: Color) -> void:
	var b := TouchScreenButton.new()
	b.action = action
	var s := CircleShape2D.new()
	s.radius = r
	b.shape = s
	b.passby_press = action.begins_with("move")
	b.position = pos
	parent.add_child(b)
	var v := TouchVisual.new()
	v.radius = r
	v.text = text
	v.color = color
	b.add_child(v)

# --- Ayudas ---

func _hbox(sep: int) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", sep)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return hb

func _panel(parent: Control) -> HBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UI.style(12, UI.DARK))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(pc)
	var hb := _hbox(5)
	pc.add_child(hb)
	return hb

func _icon(kind: String, px: float) -> Icon:
	var i := Icon.new()
	i.kind = kind
	i.custom_minimum_size = Vector2(px, px)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i

func _punch(l: Label) -> void:
	l.pivot_offset = l.size / 2.0
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2(1.3, 1.3), 0.06)
	tw.tween_property(l, "scale", Vector2.ONE, 0.12)

static func _fmt_time(seconds: float) -> String:
	var s := int(seconds)
	return "%d:%02d" % [s / 60, s % 60]
