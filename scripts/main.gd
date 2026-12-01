extends Node2D
## Nivel: se construye a partir de los datos de levels.gd según Game.level_index.

const HudScript := preload("res://scripts/hud.gd")
const CollectibleScript := preload("res://scripts/collectible.gd")
const InputSetup := preload("res://scripts/input_setup.gd")
const PostFx := preload("res://scripts/post_fx.gd")
const Fx := preload("res://scripts/fx.gd")
const Levels := preload("res://scripts/levels.gd")
const PlatformScene := preload("res://scenes/platform.tscn")
const SoldierScene := preload("res://scenes/enemy_soldier.tscn")
const WaterScript := preload("res://scripts/water.gd")
const MovingScript := preload("res://scripts/moving_platform.gd")
const CrumbleScript := preload("res://scripts/crumble_platform.gd")
const BatScript := preload("res://scripts/bat.gd")
const BridgeScript := preload("res://scripts/bridge.gd")
const CheckpointScript := preload("res://scripts/checkpoint.gd")
const GoalScript := preload("res://scripts/goal.gd")
const VineScript := preload("res://scripts/vine.gd")
const PlantsScript := preload("res://scripts/plants.gd")
const AmbientScript := preload("res://scripts/ambient.gd")
const KillScript := preload("res://scripts/kill_zone.gd")

const MAX_LIVES := 3

var level: Dictionary
var goal_x := 1760.0
var total_guayabas := 0
var total_gems := 0
var lives := MAX_LIVES
var guayabas := 0
var gems := 0
var elapsed := 0.0
var ending := false
var hud: HudScript
var post: PostFx
var leaves: CPUParticles2D
var motes: CPUParticles2D

@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	InputSetup.setup()
	level = Levels.get_level(Game.level_index)
	goal_x = float(level["goal"])
	Audio.play_music(level["music"])
	_build_level()

	leaves = _make_leaves()
	add_child(leaves)
	motes = _make_motes()
	add_child(motes)
	post = PostFx.new()
	add_child(post)
	hud = HudScript.new()
	add_child(hud)
	player.died.connect(_on_player_died)
	(player.get_node("Camera") as Camera2D).limit_right = int(level["length"])
	_refresh()
	hud.toast("Nivel %d · %s" % [Game.level_index + 1, level["name"]], "leaf", 3.0)
	hud.toast("Dificultad: %s" % level["difficulty"], "warn", 3.0)

func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam:
		var center := cam.get_screen_center_position()
		leaves.global_position = center + Vector2(0, -190)
		motes.global_position = center
	if not ending:
		elapsed += delta
		hud.set_time(elapsed)
	hud.set_progress(clampf(player.global_position.x / goal_x, 0.0, 1.0))

# --- Construcción del nivel ---

func _build_level() -> void:
	var length := float(level["length"])
	var rng := RandomNumberGenerator.new()
	rng.seed = Game.level_index * 977 + 13

	# Lianas y vida ambiental (detrás del terreno)
	var vines := Node2D.new()
	add_child(vines)
	move_child(vines, 1)
	var vx := 120.0
	while vx < length:
		var v := VineScript.new()
		v.position = Vector2(vx, 0)
		v.length = rng.randf_range(70.0, 160.0)
		vines.add_child(v)
		vx += rng.randf_range(160.0, 320.0)

	for w in level["water"]:
		var water := WaterScript.new()
		water.size = Vector2(w[1] - w[0], 40)
		water.position = Vector2((w[0] + w[1]) / 2.0, 360)
		add_child(water)

	var plant_spots := PackedVector2Array()
	for g in level["ground"]:
		var p = PlatformScene.instantiate()
		p.size = Vector2(g[1] - g[0], 40)
		p.style = g[2]
		p.position = Vector2((g[0] + g[1]) / 2.0, 360)
		add_child(p)
		var px: float = g[0] + 20.0
		while px < g[1] - 20.0:
			plant_spots.append(Vector2(px, 340))
			px += rng.randf_range(60.0, 130.0)
	for d in level["plats"]:
		var p = PlatformScene.instantiate()
		p.size = Vector2(d[2], 16)
		p.style = d[3]
		p.position = Vector2(d[0], d[1])
		add_child(p)
	for d in level["moving"]:
		var m := MovingScript.new()
		m.width = d[2]
		m.amplitude = Vector2(d[3], d[4])
		m.period = d[5]
		m.position = Vector2(d[0], d[1])
		add_child(m)
	for d in level["crumble"]:
		var c := CrumbleScript.new()
		c.width = d[2]
		c.position = Vector2(d[0], d[1])
		add_child(c)
	if level.has("bridge"):
		var b := BridgeScript.new()
		b.width = level["bridge"][1]
		b.position = Vector2(level["bridge"][0], 340)
		add_child(b)

	var plants := PlantsScript.new()
	plants.spots = plant_spots
	add_child(plants)
	var amb := AmbientScript.new()
	amb.length = length
	add_child(amb)

	for i in level["checkpoints"].size():
		var cp := CheckpointScript.new()
		cp.position = Vector2(level["checkpoints"][i], 340)
		add_child(cp)
	var goal := GoalScript.new()
	goal.position = Vector2(goal_x, 340)
	add_child(goal)

	for s in level["soldiers"]:
		var e = SoldierScene.instantiate()
		e.position = Vector2(s[0], 328)
		e.patrol_range = s[1]
		e.speed = s[2]
		add_child(e)
	for b in level["bats"]:
		var bat := BatScript.new()
		bat.position = Vector2(b[0], b[1])
		bat.range_x = b[2]
		bat.speed = b[3]
		add_child(bat)

	# Coleccionables
	var coin_spots: Array = level["guayabas"]
	if coin_spots.is_empty():
		coin_spots = _auto_coins()
	for c in coin_spots:
		_spawn("guayaba", Vector2(c[0], c[1]))
	for g in level["gems"]:
		_spawn("gem", Vector2(g[0], g[1]))
	total_guayabas = coin_spots.size()
	total_gems = level["gems"].size()

	var kill := KillScript.new()
	kill.position = Vector2(length / 2.0, 440)
	add_child(kill)
	var ks := RectangleShape2D.new()
	ks.size = Vector2(length + 800.0, 60)
	var kc := CollisionShape2D.new()
	kc.shape = ks
	kill.add_child(kc)

	move_child(player, get_child_count() - 1)

func _auto_coins() -> Array:
	var out: Array = []
	for g in level["ground"]:
		var x: float = g[0] + 30.0
		while x < g[1] - 24.0 and absf(x - goal_x) > 40.0:
			out.append([x, 322])
			x += 42.0
	for d in level["plats"] + level["crumble"]:
		out.append([d[0], d[1] - 26])
	for d in level["moving"]:
		out.append([d[0], d[1] - 30])
	return out

# --- Estado del juego (lo llaman los coleccionables, checkpoints, enemigos y la meta) ---

func collect(kind: String, pos: Vector2) -> void:
	if kind == "gem":
		gems += 1
		Audio.sfx("gem")
		_popup("+100", pos, Color("7ff5d4"))
		Fx.burst(self, pos, Color("7ff5d4"), 18, 90.0, 3.0, 40.0)
		Fx.ring(self, pos, Color("a8f5df"), 18.0)
		post.flash(Color("a8f5df"), 0.25)
	else:
		guayabas += 1
		Audio.sfx("coin", 0.1)
		_popup("+10", pos, Color("ffe066"))
		Fx.burst(self, pos, Color("d6ee7c"), 8, 55.0, 2.0, 60.0)
		Fx.ring(self, pos, Color("ffe066"), 10.0)
	_refresh()

func enemy_defeated() -> void:
	Audio.sfx("stomp")
	Game.add_stat("enemies")

func checkpoint_reached() -> void:
	Audio.sfx("checkpoint", 0.0)
	hud.toast("¡Checkpoint guardado!", "flag", 1.8)
	Fx.burst(self, player.global_position + Vector2(0, -10), Color("ffcc33"), 16, 90.0, 3.0, 80.0)
	Fx.ring(self, player.global_position, Color("ffcc33"), 22.0)

func level_complete() -> void:
	if ending:
		return
	ending = true
	Audio.sfx("win", 0.0)
	Fx.confetti(self, player.global_position + Vector2(0, -20))
	post.flash(Color("fff2b0"), 0.5)
	var stars := 1
	if guayabas >= int(total_guayabas * 0.7):
		stars += 1
	if gems == total_gems:
		stars += 1
	Game.record_result(Game.level_index, true, stars, elapsed, guayabas, gems)
	await get_tree().create_timer(0.9).timeout
	var has_next := Game.level_index + 1 < Levels.count()
	hud.show_result("¡NIVEL COMPLETADO!", [
		"Guayabas   %d / %d" % [guayabas, total_guayabas],
		"Gemas   %d / %d" % [gems, total_gems],
		"Tiempo   %s" % HudScript._fmt_time(elapsed),
	], stars, "Siguiente nivel" if has_next else "Jugar de nuevo", func() -> void:
		if has_next:
			Game.level_index += 1
		Fader.go("res://scenes/main.tscn"))

func _on_player_died() -> void:
	if ending:
		return
	lives -= 1
	Game.add_stat("deaths")
	Audio.sfx("hurt", 0.0)
	_refresh()
	post.flash(Color(1.0, 0.15, 0.2), 0.4)
	hud.hurt_feedback()
	if lives <= 0:
		ending = true
		Audio.sfx("lose", 0.0)
		Game.record_result(Game.level_index, false, 0, elapsed, guayabas, gems)
		await get_tree().create_timer(0.5).timeout
		hud.show_result("¡SIN VIDAS!", [
			"Guayabas   %d / %d" % [guayabas, total_guayabas],
			"¡Inténtalo otra vez!",
		], -1, "Reintentar", func() -> void: Fader.reload())

func _refresh() -> void:
	hud.set_stats(lives, guayabas, total_guayabas, gems)

# --- Ayudas ---

func _spawn(kind: String, pos: Vector2) -> void:
	var c := CollectibleScript.new()
	c.kind = kind
	c.position = pos
	add_child(c)

func _popup(text: String, pos: Vector2, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	l.position = pos + Vector2(-20, -18)
	l.size = Vector2(40, 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 9)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.06))
	l.z_index = 10
	add_child(l)
	var tw := l.create_tween().set_parallel()
	tw.tween_property(l, "position:y", l.position.y - 18.0, 0.7).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)

# Hojas que caen por toda la pantalla
func _make_leaves() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = 24
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.local_coords = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(380, 4)
	p.direction = Vector2(0.3, 1)
	p.spread = 20.0
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 18.0
	p.gravity = Vector2(4, 6)
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.0
	p.color = Color("4f9a3c")
	p.hue_variation_min = -0.05
	p.hue_variation_max = 0.08
	p.z_index = 5
	return p

# Motas de luz (polen) que flotan y titilan por toda la pantalla
func _make_motes() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = 30
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.local_coords = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(340, 190)
	p.direction = Vector2(0.2, -1)
	p.spread = 60.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 8.0
	p.gravity = Vector2.ZERO
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.98, 0.7, 0.0))
	ramp.add_point(0.3, Color(1.0, 0.98, 0.7, 0.8))
	ramp.add_point(0.7, Color(1.0, 0.98, 0.7, 0.5))
	ramp.set_color(ramp.get_point_count() - 1, Color(1.0, 0.98, 0.7, 0.0))
	p.color_ramp = ramp
	p.z_index = 4
	return p
