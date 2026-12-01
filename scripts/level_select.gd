extends Node2D
## Selección de nivel: 5 niveles que se desbloquean en orden, con estrellas y mejor tiempo.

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
	shade.color = Color(0.02, 0.06, 0.04, 0.3)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)

	var title := UI.centered("ELIGE UN NIVEL", 24, UI.GOLD, Vector2(0, 14), 640, 10)
	title.add_theme_color_override("font_outline_color", Color("3a1f05"))
	root.add_child(title)
	root.add_child(UI.centered("Mundo 1 · Selva Encantada   ·   ★ %d / 15" % Game.total_stars(), 11, Color.WHITE, Vector2(0, 50)))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.position = Vector2(0, 80)
	row.size = Vector2(640, 200)
	root.add_child(row)
	var first: Button = null
	for i in Levels.count():
		var b := _level_card(row, i)
		if b and (first == null or i == Game.unlocked() - 1):
			first = b
	if first:
		first.call_deferred("grab_focus")

	var back := UI.button("Volver", false, 100)
	back.position = Vector2(270, 300)
	back.pressed.connect(func() -> void: Fader.go("res://scenes/title.tscn"))
	root.add_child(back)

func _level_card(parent: Control, i: int) -> Button:
	var lv := Levels.get_level(i)
	var locked := i >= Game.unlocked()
	var rec := Game.level_record(i)
	var col := Color(lv["color"])
	var pc := PanelContainer.new()
	var sb := UI.style(14, Color(0.04, 0.11, 0.08, 0.93), col if not locked else Color(1, 1, 1, 0.15), 2)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 5
	pc.add_theme_stylebox_override("panel", sb)
	pc.custom_minimum_size = Vector2(112, 190)
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 4)
	pc.add_child(vb)
	var num := UI.label(str(i + 1), 34, col if not locked else Color(1, 1, 1, 0.3), 8)
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(num)
	var nm := UI.label(lv["name"], 10, Color.WHITE if not locked else Color(1, 1, 1, 0.4))
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD
	nm.custom_minimum_size = Vector2(100, 26)
	vb.add_child(nm)
	var diff := UI.label(lv["difficulty"], 9, col if not locked else Color(1, 1, 1, 0.3))
	diff.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(diff)
	var stars := HBoxContainer.new()
	stars.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(stars)
	for k in 3:
		var st := Icon.new()
		st.kind = "star" if k < int(rec.get("stars", 0)) else "star_empty"
		st.custom_minimum_size = Vector2(14, 14)
		stars.add_child(st)
	var best := "Mejor: %s" % _fmt(float(rec["best"])) if rec.has("best") else ("Bloqueado" if locked else "Sin jugar")
	var bl := UI.label(best, 8, Color(1, 1, 1, 0.65))
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(bl)
	if locked:
		var lock := UI.label("🔒", 14, Color(1, 1, 1, 0.5))
		lock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(lock)
		return null
	var b := UI.button("Jugar", true, 80)
	b.custom_minimum_size = Vector2(80, 24)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void:
		Game.level_index = i
		Fader.go("res://scenes/main.tscn"))
	vb.add_child(b)
	# La tarjeta se eleva al pasar el mouse
	pc.mouse_entered.connect(func() -> void: pc.create_tween().tween_property(pc, "position:y", -6.0, 0.12))
	pc.mouse_exited.connect(func() -> void: pc.create_tween().tween_property(pc, "position:y", 0.0, 0.12))
	return b

static func _fmt(t: float) -> String:
	return "%d:%02d" % [int(t) / 60, int(t) % 60]
