extends CharacterBody2D

const GRAVITY := 900.0
const ArtScript := preload("res://scripts/character_art.gd")

@export var patrol_range := 80.0   # distancia máxima a cada lado del punto de inicio
@export var speed := 45.0          # sube en los niveles más difíciles

var dir := 1.0
var origin_x := 0.0
var art: ArtScript

@onready var ray: RayCast2D = $Ray
@onready var hitbox: Area2D = $Hitbox

func _ready() -> void:
	origin_x = global_position.x
	art = ArtScript.new()
	art.look = "soldier"
	art.state = "run"
	art.phase = randf() * TAU
	art.position = Vector2(0, 11)
	add_child(art)
	_update_ray()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	velocity.x = dir * speed
	art.vel = velocity
	move_and_slide()

	if is_on_floor():
		var beyond := (global_position.x - origin_x) * dir > patrol_range
		if is_on_wall() or not ray.is_colliding() or beyond:
			dir = -dir
			_update_ray()

	art.scale.x = dir
	_check_player()

func _update_ray() -> void:
	ray.position.x = dir * 9.0
	ray.force_raycast_update()

func _check_player() -> void:
	for body in hitbox.get_overlapping_bodies():
		if not body.has_method("respawn"):
			continue
		# Pisado desde arriba: el jugador cae y está por encima del soldado
		if body.velocity.y > 0.0 and body.global_position.y < global_position.y - 8.0:
			body.bounce()
			var main := get_tree().current_scene
			if main.has_method("enemy_defeated"):
				main.enemy_defeated()
			_poof()
			queue_free()
			return
		body.call_deferred("hurt")

# Nube de humo al desaparecer (sin violencia gráfica): animación CC0 de SunnyLand + partículas
func _poof() -> void:
	var frames := SpriteFrames.new()
	frames.set_animation_loop("default", false)
	frames.set_animation_speed("default", 14.0)
	for i in range(1, 5):
		frames.add_frame("default", load("res://assets/sunnyland/enemy-death-%d.png" % i))
	var puff := AnimatedSprite2D.new()
	puff.sprite_frames = frames
	puff.position = global_position
	puff.animation_finished.connect(puff.queue_free)
	puff.play()
	get_parent().call_deferred("add_child", puff)

	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 14
	p.lifetime = 0.5
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 70.0
	p.gravity = Vector2.ZERO
	p.damping_min = 60.0
	p.damping_max = 80.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = Color(1, 1, 1, 0.9)
	p.position = global_position
	p.emitting = true
	get_parent().call_deferred("add_child", p)
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)
