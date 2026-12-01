extends CharacterBody2D

const SPEED := 160.0
const ACCEL := 1200.0
const FRICTION := 1400.0
const JUMP_VELOCITY := -330.0
const GRAVITY := 900.0
const BOUNCE_VELOCITY := -240.0  # rebote al pisar un enemigo
const COYOTE_TIME := 0.1   # margen para saltar justo después de salir del borde
const JUMP_BUFFER := 0.1   # recuerda el salto pulsado justo antes de aterrizar

const INVULN_TIME := 1.2   # segundos sin recibir daño tras reaparecer

signal died

const ArtScript := preload("res://scripts/character_art.gd")
const CHARACTERS: Array[String] = ["tomas", "luna", "mateo", "sara"]
const NAMES := {"tomas": "Tomás", "luna": "Luna", "mateo": "Mateo", "sara": "Sara"}

static var char_index := 0   # se conserva al reiniciar el nivel

var coyote := 0.0
var buffer := 0.0
var spawn_point := Vector2.ZERO
var facing := 1.0
var squash := Vector2.ONE
var was_on_floor := true
var land_timer := 0.0
var invuln := 0.0
var shake := 0.0

const Fx := preload("res://scripts/fx.gd")
const DUST_COLOR := Color(0.92, 0.86, 0.68, 0.85)

@onready var camera: Camera2D = $Camera

var art: ArtScript
var dust: CPUParticles2D
var name_tag: Label
var tag_tween: Tween

func _ready() -> void:
	spawn_point = global_position
	if Game.current != "":
		char_index = maxi(0, CHARACTERS.find(Game.character()))
	art = ArtScript.new()
	art.position = Vector2(0, 12)
	add_child(art)
	dust = _make_dust()
	add_child(dust)
	name_tag = _make_name_tag()
	add_child(name_tag)
	_apply_character()

func _physics_process(delta: float) -> void:
	if is_on_floor():
		coyote = COYOTE_TIME
	else:
		coyote -= delta
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump"):
		buffer = JUMP_BUFFER
	else:
		buffer -= delta

	if buffer > 0.0 and coyote > 0.0:
		velocity.y = JUMP_VELOCITY
		buffer = 0.0
		coyote = 0.0
		squash = Vector2(0.75, 1.25)
		Fx.burst(get_parent(), global_position + Vector2(0, 12), DUST_COLOR, 6, 40.0, 2.5, -30.0)
		Audio.sfx("jump")

	# Salto variable: soltar el botón corta el salto
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.5

	if Input.is_action_just_pressed("switch_character"):
		char_index = (char_index + 1) % CHARACTERS.size()
		Game.set_character(CHARACTERS[char_index])
		Audio.sfx("ui_move")
		_apply_character()

	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		velocity.x = move_toward(velocity.x, dir * SPEED, ACCEL * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	var fall_speed := velocity.y
	move_and_slide()

	var on_floor := is_on_floor()
	if on_floor and not was_on_floor:
		squash = Vector2(1.3, 0.7)
		land_timer = 0.12
		# Impacto proporcional a la caída: polvo a los lados y, si es fuerte, anillo y sacudida
		var strength := clampf(fall_speed / 400.0, 0.2, 1.0)
		Fx.burst(get_parent(), global_position + Vector2(0, 12), DUST_COLOR, int(6 + strength * 8), 30.0 + strength * 50.0, 2.5, -20.0)
		if strength > 0.5:
			Audio.sfx("land", 0.1)
		if strength > 0.75:
			Fx.ring(get_parent(), global_position + Vector2(0, 12), DUST_COLOR, 12.0)
			shake = maxf(shake, 2.0)
	_update_shake(delta)
	was_on_floor = on_floor
	land_timer -= delta
	invuln -= delta
	art.visible = invuln <= 0.0 or int(invuln * 15.0) % 2 == 0
	_animate(dir, on_floor, delta)

func _animate(dir: float, on_floor: bool, delta: float) -> void:
	if dir != 0.0:
		facing = signf(dir)
	squash = squash.lerp(Vector2.ONE, minf(1.0, 12.0 * delta))
	art.scale = Vector2(facing * squash.x, squash.y)

	var state := "idle"
	if not on_floor:
		state = "jump" if velocity.y < 0.0 else "fall"
	elif absf(velocity.x) > 10.0:
		state = "run"
	art.state = state
	art.vel = velocity
	dust.emitting = on_floor and (absf(velocity.x) > 60.0 or land_timer > 0.0)

func _apply_character() -> void:
	var look: String = CHARACTERS[char_index]
	art.look = look
	name_tag.text = NAMES[look]
	name_tag.modulate.a = 1.0
	if tag_tween:
		tag_tween.kill()
	tag_tween = create_tween()
	tag_tween.tween_interval(1.8)
	tag_tween.tween_property(name_tag, "modulate:a", 0.0, 0.6)

func _make_dust() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.emitting = false
	p.amount = 10
	p.lifetime = 0.45
	p.local_coords = false
	p.position = Vector2(0, 11)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(5, 1)
	p.direction = Vector2(0, -1)
	p.spread = 60.0
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 25.0
	p.gravity = Vector2(0, -20)
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.85, 0.78, 0.6, 0.8))
	ramp.set_color(1, Color(0.85, 0.78, 0.6, 0.0))
	p.color_ramp = ramp
	return p

func _make_name_tag() -> Label:
	var l := Label.new()
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	l.position = Vector2(-60, -38)
	l.size = Vector2(120, 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.06))
	return l

func _update_shake(delta: float) -> void:
	if shake > 0.0:
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake
		shake = move_toward(shake, 0.0, delta * 18.0)
	else:
		camera.offset = Vector2.ZERO

func bounce() -> void:
	velocity.y = BOUNCE_VELOCITY
	coyote = 0.0
	squash = Vector2(0.8, 1.2)
	shake = maxf(shake, 3.0)

func set_checkpoint(pos: Vector2) -> void:
	spawn_point = pos

func hurt() -> void:
	if invuln > 0.0:
		return
	respawn()

func respawn() -> void:
	global_position = spawn_point
	velocity = Vector2.ZERO
	squash = Vector2(0.6, 1.4)
	invuln = INVULN_TIME
	shake = 6.0
	Fx.ring(get_parent(), global_position, Color(1, 1, 1), 18.0)
	died.emit()
