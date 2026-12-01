extends Node2D
## Login local: elegir un perfil existente o crear uno nuevo (nombre + personaje).

const UI := preload("res://scripts/ui_kit.gd")
const InputSetup := preload("res://scripts/input_setup.gd")

var root: Control
var list_box: HBoxContainer
var create_panel: Control
var name_edit: LineEdit
var error_label: Label
var pick_row: HBoxContainer
var picked := "tomas"
var time := 0.0
var logo: Label

func _ready() -> void:
	InputSetup.setup()
	Audio.play_music("menu")
	root = UI.menu_scene(self)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.06, 0.04, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)

	logo = UI.centered("RAÍCES", 40, UI.GOLD, Vector2(0, 8), 640, 12)
	logo.add_theme_color_override("font_outline_color", Color("3a1f05"))
	logo.pivot_offset = Vector2(320, 25)
	root.add_child(logo)
	root.add_child(UI.centered("LA SELVA PERDIDA", 11, Color.WHITE, Vector2(0, 56)))
	root.add_child(UI.centered("¿Quién va a jugar?", 15, Color("dff7e8"), Vector2(0, 80)))

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(20, 108)
	scroll.size = Vector2(600, 190)
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var center := CenterContainer.new()
	center.custom_minimum_size = Vector2(600, 185)
	scroll.add_child(center)
	list_box = HBoxContainer.new()
	list_box.add_theme_constant_override("separation", 10)
	center.add_child(list_box)

	root.add_child(UI.centered("Tu progreso se guarda automáticamente en este equipo", 8, Color(1, 1, 1, 0.7), Vector2(0, 334)))
	_build_create_panel()
	_refresh()
	if Game.profile_names().is_empty():
		_open_create()

func _process(delta: float) -> void:
	time += delta
	logo.rotation = sin(time * 1.3) * 0.02

func _refresh() -> void:
	for c in list_box.get_children():
		c.queue_free()
	for n in Game.profile_names():
		list_box.add_child(_profile_card(n))
	list_box.add_child(_new_card())

func _card_shell(highlight: bool) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := UI.style(14, Color(0.04, 0.11, 0.08, 0.92), UI.GOLD if highlight else Color(0.18, 0.83, 0.6, 0.45), 2)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 5
	pc.add_theme_stylebox_override("panel", sb)
	pc.custom_minimum_size = Vector2(104, 176)
	return pc

func _profile_card(n: String) -> Control:
	var p := Game.get_profile(n)
	var look: String = p.get("character", "tomas")
	var pc := _card_shell(n == Game.data["last"])
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 3)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(vb)
	var prev := UI.character_preview(look, 1.9, "idle")
	prev.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(prev)
	var nl := UI.label(n, 12, Color.WHITE, 4)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(nl)
	var info := UI.label("★ %d   ·   Nivel %d" % [Game.total_stars(p), int(p.get("unlocked", 1))], 9, UI.GOLD)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(info)
	var play := UI.button("Jugar", true, 80)
	play.custom_minimum_size = Vector2(80, 24)
	play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play.pressed.connect(_login.bind(n))
	vb.add_child(play)
	var del := UI.button("Borrar", false, 60)
	del.custom_minimum_size = Vector2(60, 18)
	del.add_theme_font_size_override("font_size", 8)
	del.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	del.pressed.connect(func() -> void:
		if del.text == "Borrar":
			del.text = "¿Seguro?"
		else:
			Game.delete_profile(n)
			_refresh())
	vb.add_child(del)
	# El personaje corre cuando pasas el mouse por la tarjeta
	pc.mouse_entered.connect(func() -> void: prev.get_child(0).state = "run")
	pc.mouse_exited.connect(func() -> void: prev.get_child(0).state = "idle")
	if n == Game.data["last"]:
		play.call_deferred("grab_focus")
	return pc

func _new_card() -> Control:
	var pc := _card_shell(false)
	var b := Button.new()
	b.flat = true
	b.text = "+\nNuevo\njugador"
	b.add_theme_font_override("font", UI.font())
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", Color("dff7e8"))
	b.add_theme_color_override("font_hover_color", UI.GOLD)
	b.pressed.connect(_open_create)
	b.pressed.connect(func() -> void: Audio.sfx("ui_select"))
	pc.add_child(b)
	return pc

func _build_create_panel() -> void:
	create_panel = CenterContainer.new()
	create_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	create_panel.visible = false
	root.add_child(create_panel)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	create_panel.add_child(dim)
	var card := UI.card(create_panel, Vector2.ZERO, Vector2(380, 0), 0.97)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	card.add_child(vb)
	var t := UI.label("NUEVO JUGADOR", 18, UI.GOLD, 6, Color("3a1f05"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Escribe tu nombre"
	name_edit.max_length = 14
	name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_edit.add_theme_font_override("font", UI.font())
	name_edit.add_theme_font_size_override("font_size", 14)
	name_edit.add_theme_stylebox_override("normal", UI.style(10, Color(1, 1, 1, 0.1), Color(1, 1, 1, 0.3), 1))
	name_edit.add_theme_stylebox_override("focus", UI.style(10, Color(1, 1, 1, 0.15), UI.GREEN, 2))
	name_edit.text_submitted.connect(func(_t: String) -> void: _create())
	vb.add_child(name_edit)
	var sub := UI.label("Elige tu personaje", 10, Color(1, 1, 1, 0.8))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(sub)
	pick_row = HBoxContainer.new()
	pick_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pick_row.add_theme_constant_override("separation", 8)
	vb.add_child(pick_row)
	for c in Game.CHARACTERS:
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(70, 92)
		var inner := VBoxContainer.new()
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(inner)
		var prev := UI.character_preview(c, 1.5, "idle")
		prev.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		inner.add_child(prev)
		var nm := UI.label(Game.NAMES[c], 10, Color.WHITE, 3)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inner.add_child(nm)
		slot.set_meta("look", c)
		slot.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed:
				picked = c
				Audio.sfx("ui_move")
				_update_picks())
		pick_row.add_child(slot)
	error_label = UI.label("", 9, Color("ff8a8a"))
	error_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(error_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	vb.add_child(row)
	var ok := UI.button("Crear y jugar", true, 130)
	ok.pressed.connect(_create)
	row.add_child(ok)
	var cancel := UI.button("Cancelar", false, 90)
	cancel.pressed.connect(func() -> void: create_panel.visible = false)
	row.add_child(cancel)
	_update_picks()

func _update_picks() -> void:
	for slot in pick_row.get_children():
		var on: bool = slot.get_meta("look") == picked
		slot.add_theme_stylebox_override("panel", UI.style(12, Color(1, 1, 1, 0.16) if on else Color(1, 1, 1, 0.04), UI.GOLD if on else Color(1, 1, 1, 0.15), 2))
		var art = slot.get_child(0).get_child(0).get_child(0)
		art.state = "run" if on else "idle"

func _open_create() -> void:
	create_panel.visible = true
	error_label.text = ""
	name_edit.text = ""
	name_edit.grab_focus()

func _create() -> void:
	var err := Game.create_profile(name_edit.text, picked)
	if err != "":
		error_label.text = err
		Audio.sfx("lose", 0.0)
		return
	_login(name_edit.text.strip_edges())

func _login(n: String) -> void:
	Game.login(n)
	Fader.go("res://scenes/title.tscn")
