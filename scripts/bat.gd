extends Area2D
## Murciélago: vuela en ocho alrededor de su punto de inicio. Se elimina pisándolo desde arriba;
## si toca al jugador de lado o por abajo, le quita una vida.

const Fx := preload("res://scripts/fx.gd")

@export var range_x := 60.0
@export var speed := 1.5

var origin := Vector2.ZERO
var t := 0.0
var face := 1.0

func _ready() -> void:
	origin = position
	t = randf() * TAU
	var shape := CircleShape2D.new()
	shape.radius = 7.0
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)

func _physics_process(delta: float) -> void:
	t += delta * speed
	var prev := position
	position = origin + Vector2(sin(t) * range_x, sin(t * 2.0) * 12.0)
	if absf(position.x - prev.x) > 0.01:
		face = signf(position.x - prev.x)
	for body in get_overlapping_bodies():
		if not body.has_method("hurt"):
			continue
		if body.velocity.y > 0.0 and body.global_position.y < global_position.y - 4.0:
			body.bounce()
			var main := get_tree().current_scene
			if main.has_method("enemy_defeated"):
				main.enemy_defeated()
			Fx.burst(get_parent(), global_position, Color("b18cd9"), 14, 80.0, 3.0, 60.0)
			Fx.ring(get_parent(), global_position, Color.WHITE, 14.0)
			queue_free()
			return
		body.call_deferred("hurt")

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var flap := sin(t * 14.0)
	var body := Color("4a2a5a")
	var wing := Color("5e3a73")
	var outline := Color(0.08, 0.04, 0.1)
	# Alas (dos segmentos que aletean)
	for s in [-1.0, 1.0]:
		var tip := Vector2(s * 13.0, -4.0 - flap * 6.0)
		var mid := Vector2(s * 7.0, -2.0 - flap * 3.0)
		var pts := PackedVector2Array([Vector2(s * 3.0, -2), mid, tip, Vector2(s * 10.0, 2.0 - flap * 2.0), Vector2(s * 6.0, 3.0), Vector2(s * 3.0, 3)])
		var big := PackedVector2Array()
		for p in pts:
			big.append(p * 1.12)
		draw_colored_polygon(big, outline)
		draw_colored_polygon(pts, wing)
		draw_line(Vector2(s * 3.0, -1), tip, wing.darkened(0.3), 0.8, true)
	# Cuerpo, orejas y ojos brillantes
	draw_circle(Vector2.ZERO, 6.0, outline)
	draw_circle(Vector2.ZERO, 5.0, body)
	draw_colored_polygon(PackedVector2Array([Vector2(-4, -3), Vector2(-3, -8), Vector2(-1, -4)]), body)
	draw_colored_polygon(PackedVector2Array([Vector2(4, -3), Vector2(3, -8), Vector2(1, -4)]), body)
	draw_circle(Vector2(0, 1.5), 3.0, body.lightened(0.15))
	for ex in [-1.8, 1.8]:
		draw_circle(Vector2(ex + face * 0.6, -1.0), 1.4, Color(1.0, 0.85, 0.2, 0.35))
		draw_circle(Vector2(ex + face * 0.6, -1.0), 0.9, Color("ffd84a"))
	draw_line(Vector2(-1, 3), Vector2(-0.5, 4.2), Color.WHITE, 0.8)
	draw_line(Vector2(1, 3), Vector2(0.5, 4.2), Color.WHITE, 0.8)
