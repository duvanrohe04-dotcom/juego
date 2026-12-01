extends Node2D
## Menú principal (después del login): logo animado, selección de personaje,
## Jugar / Perfil / Cambiar jugador y ajustes rápidos de música y sonido.

const InputSetup := preload("res://scripts/input_setup.gd")
const UI := preload("res://scripts/ui_kit.gd")
const ArtScript := preload("res://scripts/character_art.gd")
const PlayerScript := preload("res://scripts/player.gd")

const SLOTS: Array[Vector2] = [Vector2(140, 340), Vector2(260, 340), Vector2(380, 340), Vector2(500, 340)]

var selected := 0
var time := 0.0
var arts: Array = []
var name_labels: Array[Label] = []
var logo: Control
var arrow: Label
var music_btn: Button
var sfx_btn: Button

func _ready() -> void:
	InputSetup.setup()
	if Game.current == "":
		Fader.call_deferred("go", "res://scenes/login.tscn")
		return
	Audio.play_music("menu")
	selected = maxi(0, Game.CHARACTERS.find(Game.character()))
	var root := UI.menu_scene(self)

	for i in Game.CHARACTERS.size():
		var a := ArtScript.new()
		a.look = Game.CHARACTERS[i]
		a.scale = Vector2(2, 2)
		a.position = SLOTS[i]
		a.phase = i * 1.3
		add_child(a)
		arts.append(a)

	_build_ui(root)
	_select(selected, false)

func _build_ui(root: Control) -> void:
	# Saludo y estrellas
	var chip := UI.card(root, Vector2(8, 8), Vector2(0, 0), 0.85)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	chip.add_child(hb)
	hb.add_child(UI.character_preview(Game.character(), 0.75))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	hb.add_child(vb)
	vb.add_child(UI.label("Hola, %s" % Game.current, 11, Color.WHITE))
	vb.add_child(UI.label("★ %d / 15   ·   Nivel %d" % [Game.total_stars(), Game.unlocked()], 9, UI.GOLD))

	# Ajustes rápidos
	music_btn = UI.button("", false, 92)
	music_btn.custom_minimum_size = Vector2(92, 22)
	music_btn.add_theme_font_size_override("font_size", 9)
	music_btn.position = Vector2(540, 8)
	music_btn.pressed.connect(_toggle.bind("music"))
	root.add_child(music_btn)
	sfx_btn = UI.button("", false, 92)
	sfx_btn.custom_minimum_size = Vector2(92, 22)
	sfx_btn.add_theme_font_size_override("font_size", 9)
	sfx_btn.position = Vector2(540, 34)
	sfx_btn.pressed.connect(_toggle.bind("sfx"))
	root.add_child(sfx_btn)
	_update_toggles()

	# Logo
	logo = Control.new()
	logo.position = Vector2(0, 26)
	logo.size = Vector2(640, 110)
	logo.pivot_offset = Vector2(320, 50)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(logo)
	var big := UI.label("RAÍCES", 56, UI.GOLD, 14, Color("3a1f05"))
	big.position = Vector2(0, -6)
	big.size = Vector2(640, 68)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.add_child(big)
	var ribbon := PanelContainer.new()
	ribbon.add_theme_stylebox_override("panel", UI.style(10, Color("2f7d3a"), Color("1d4f24"), 2))
	ribbon.position = Vector2(220, 58)
	ribbon.custom_minimum_size = Vector2(200, 24)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.add_child(ribbon)
	var top := UI.label("LA SELVA PERDIDA", 15, Color.WHITE, 6, Color("1d4f24"))
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ribbon.add_child(top)

	# Botones principales
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	row.position = Vector2(0, 150)
	row.size = Vector2(640, 34)
	root.add_child(row)
	var play := UI.button("JUGAR", true, 120)
	play.custom_minimum_size = Vector2(120, 34)
	play.add_theme_font_size_override("font_size", 16)
	play.pressed.connect(func() -> void: Fader.go("res://scenes/levels.tscn"))
	row.add_child(play)
	var prof := UI.button("Perfil", false, 90)
	prof.pressed.connect(func() -> void: Fader.go("res://scenes/profile.tscn"))
	row.add_child(prof)
	var sw := UI.button("Cambiar jugador", false, 120)
	sw.pressed.connect(func() -> void:
		Game.logout()
		Fader.go("res://scenes/login.tscn"))
	row.add_child(sw)
	play.call_deferred("grab_focus")

	root.add_child(UI.centered("ELIGE TU PERSONAJE", 10, Color.WHITE, Vector2(0, 196)))
	for i in Game.CHARACTERS.size():
		var nl := UI.label(Game.NAMES[Game.CHARACTERS[i]], 10, Color.WHITE, 5)
		nl.position = Vector2(SLOTS[i].x - 50, 232)
		nl.size = Vector2(100, 14)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		root.add_child(nl)
		name_labels.append(nl)
		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		hit.position = Vector2(SLOTS[i].x - 30, 260)
		hit.size = Vector2(60, 82)
		hit.pressed.connect(_select.bind(i, true))
		root.add_child(hit)
	arrow = UI.label("▼", 12, UI.GOLD, 4, Color("3a1f05"))
	arrow.size = Vector2(20, 14)
	arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(arrow)
	root.add_child(UI.centered("← →  elegir personaje   ·   Enter  jugar", 8, Color(1, 1, 1, 0.85), Vector2(0, 345), 640, 4))

func _process(delta: float) -> void:
	if logo == null:
		return
	time += delta
	logo.rotation = sin(time * 1.4) * 0.015
	logo.scale = Vector2.ONE * (1.0 + sin(time * 2.0) * 0.015)
	arrow.position = Vector2(SLOTS[selected].x - 10, 216 + sin(time * 5.0) * 3.0)
	if Input.is_action_just_pressed("move_left"):
		_select(posmod(selected - 1, arts.size()), true)
	elif Input.is_action_just_pressed("move_right"):
		_select(posmod(selected + 1, arts.size()), true)
	# Los que no están elegidos hacen pequeñas acciones de vez en cuando
	for k in arts.size():
		if k != selected:
			var a: ArtScript = arts[k]
			var cycle := fmod(time + k * 2.1, 7.0)
			a.state = "jump" if cycle < 0.35 else "idle"
			a.position.y = SLOTS[k].y - (sin(cycle / 0.35 * PI) * 14.0 if cycle < 0.35 else 0.0)

func _select(i: int, sound: bool) -> void:
	selected = i
	Game.set_character(Game.CHARACTERS[i])
	PlayerScript.char_index = i
	if sound:
		Audio.sfx("ui_move")
	for k in arts.size():
		var a: ArtScript = arts[k]
		var on := k == i
		a.state = "run" if on else "idle"
		a.modulate = Color.WHITE if on else Color(0.6, 0.65, 0.65)
		a.position.y = SLOTS[k].y
		var tw := a.create_tween()
		tw.tween_property(a, "scale", Vector2(2.4, 2.4) if on else Vector2(2, 2), 0.15)
		name_labels[k].add_theme_color_override("font_color", UI.GOLD if on else Color(1, 1, 1, 0.6))

func _toggle(key: String) -> void:
	Game.set_setting(key, 0.0 if Game.setting(key) > 0.01 else (0.7 if key == "music" else 0.9))
	Audio.apply_volumes()
	_update_toggles()

func _update_toggles() -> void:
	music_btn.text = "Música: " + ("Sí" if Game.setting("music") > 0.01 else "No")
	sfx_btn.text = "Sonido: " + ("Sí" if Game.setting("sfx") > 0.01 else "No")
