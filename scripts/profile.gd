extends Node2D
## Perfil del jugador: personaje, estadísticas acumuladas y récords por nivel.

const UI := preload("res://scripts/ui_kit.gd")
const Levels := preload("res://scripts/levels.gd")
const InputSetup := preload("res://scripts/input_setup.gd")
const Icon := preload("res://scripts/hud_icon.gd")

func _ready() -> void:
	InputSetup.setup()
	if Game.current == "":
		Fader.call_deferred("go", "res://scenes/login.tscn")
		return
	Audio.play_music("menu")
	var root := UI.menu_scene(self)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.06, 0.04, 0.4)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	var p := Game.profile()

	# Tarjeta del jugador
	var left := UI.card(root, Vector2(20, 20), Vector2(180, 300))
	var lv := VBoxContainer.new()
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	lv.add_theme_constant_override("separation", 6)
	left.add_child(lv)
	var prev := UI.character_preview(Game.character(), 3.0, "idle")
	prev.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	lv.add_child(prev)
	var nm := UI.label(Game.current, 20, UI.GOLD, 8, Color("3a1f05"))
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv.add_child(nm)
	var ch := UI.label("Juega con %s" % Game.NAMES[Game.character()], 10, Color.WHITE)
	ch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv.add_child(ch)
	var since := UI.label("Explorador desde %s" % p.get("created", "-"), 8, Color(1, 1, 1, 0.6))
	since.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv.add_child(since)
	var rank := UI.label(_rank(Game.total_stars()), 11, Color("3fe0b5"), 4)
	rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv.add_child(rank)

	# Estadísticas
	var right := UI.card(root, Vector2(212, 20), Vector2(408, 0))
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	right.add_child(rv)
	rv.add_child(UI.label("ESTADÍSTICAS", 14, Color.WHITE, 5))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	rv.add_child(grid)
	_stat(grid, "★", "Estrellas", "%d / 15" % Game.total_stars())
	_stat(grid, "🏁", "Niveles", "%d / %d" % [(p.get("levels", {}) as Dictionary).size(), Levels.count()])
	_stat(grid, "▶", "Partidas", str(int(p.get("plays", 0))))
	_stat(grid, "●", "Guayabas", str(int(p.get("guayabas", 0))))
	_stat(grid, "◆", "Gemas", str(int(p.get("gems", 0))))
	_stat(grid, "✖", "Enemigos", str(int(p.get("enemies", 0))))
	_stat(grid, "♥", "Caídas", str(int(p.get("deaths", 0))))
	_stat(grid, "✓", "Victorias", str(int(p.get("wins", 0))))
	_stat(grid, "⏱", "Tiempo jugado", _fmt(float(p.get("playtime", 0.0))))

	rv.add_child(UI.label("RÉCORDS POR NIVEL", 12, Color.WHITE, 5))
	for i in Levels.count():
		var lvd := Levels.get_level(i)
		var rec := Game.level_record(i)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		rv.add_child(row)
		var n := UI.label("%d. %s" % [i + 1, lvd["name"]], 9, Color.WHITE if i < Game.unlocked() else Color(1, 1, 1, 0.35))
		n.custom_minimum_size = Vector2(170, 0)
		row.add_child(n)
		for k in 3:
			var st := Icon.new()
			st.kind = "star" if k < int(rec.get("stars", 0)) else "star_empty"
			st.custom_minimum_size = Vector2(11, 11)
			st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(st)
		var t := UI.label(("  " + _fmt(float(rec["best"]))) if rec.has("best") else "  —", 9, Color(1, 1, 1, 0.7))
		row.add_child(t)

	var back := UI.button("Volver", false, 100)
	back.position = Vector2(60, 326)
	back.pressed.connect(func() -> void: Fader.go("res://scenes/title.tscn"))
	root.add_child(back)
	back.call_deferred("grab_focus")

func _stat(grid: GridContainer, icon: String, title: String, value: String) -> void:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UI.style(10, Color(1, 1, 1, 0.06)))
	box.custom_minimum_size = Vector2(118, 36)
	grid.add_child(box)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	box.add_child(vb)
	vb.add_child(UI.label("%s  %s" % [icon, title], 8, Color(1, 1, 1, 0.65)))
	vb.add_child(UI.label(value, 13, UI.GOLD))

static func _rank(stars: int) -> String:
	if stars >= 15:
		return "Leyenda de la Selva"
	if stars >= 11:
		return "Guardián de las Raíces"
	if stars >= 7:
		return "Exploradora/or experta"
	if stars >= 3:
		return "Aventurera/o"
	return "Novata/o de la selva"

static func _fmt(t: float) -> String:
	var s := int(t)
	if s >= 3600:
		return "%dh %02dm" % [s / 3600, (s % 3600) / 60]
	return "%d:%02d" % [s / 60, s % 60]
