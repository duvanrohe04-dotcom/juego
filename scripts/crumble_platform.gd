extends StaticBody2D
## Losa de piedra frágil: tiembla al pisarla, se cae a los 0,5 s y vuelve a aparecer después.

@export var width := 40.0

const SHAKE_TIME := 0.5
const RESPAWN_TIME := 2.6

var col: CollisionShape2D
var state := "idle"   # idle, shaking, fallen, back
var timer := 0.0
var fall_y := 0.0
var fall_v := 0.0
var alpha := 1.0
var time := 0.0

func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 14)
	col = CollisionShape2D.new()
	col.shape = shape
	add_child(col)
	var sensor := Area2D.new()
	var ss := RectangleShape2D.new()
	ss.size = Vector2(width - 4.0, 6)
	var sc := CollisionShape2D.new()
	sc.shape = ss
	sc.position = Vector2(0, -10)
	sensor.add_child(sc)
	add_child(sensor)
	sensor.body_entered.connect(_on_step)

func _on_step(body: Node2D) -> void:
	if state == "idle" and body.has_method("set_checkpoint"):
		state = "shaking"
		timer = SHAKE_TIME
		Audio.sfx("land", 0.2)

func _physics_process(delta: float) -> void:
	time += delta
	match state:
		"shaking":
			timer -= delta
			if timer <= 0.0:
				state = "fallen"
				timer = RESPAWN_TIME
				fall_v = 0.0
				col.set_deferred("disabled", true)
				Audio.sfx("stomp", 0.2)
		"fallen":
			fall_v += 700.0 * delta
			fall_y += fall_v * delta
			alpha = maxf(0.0, alpha - delta * 1.5)
			timer -= delta
			if timer <= 0.0:
				state = "back"
				fall_y = 0.0
				alpha = 0.0
		"back":
			alpha = minf(1.0, alpha + delta * 2.5)
			if alpha >= 1.0:
				state = "idle"
				col.set_deferred("disabled", false)
	queue_redraw()

func _draw() -> void:
	var half := width / 2.0
	var off := Vector2(0, fall_y)
	if state == "shaking":
		off += Vector2(randf_range(-1.2, 1.2), randf_range(-0.6, 0.6))
	var a := alpha if state != "back" else alpha * 0.6
	var stone := Color("9a8f7a", a)
	var dark := Color("6b6252", a)
	draw_rect(Rect2(off + Vector2(-half, -7), Vector2(width, 14)), stone)
	draw_rect(Rect2(off + Vector2(-half, 3), Vector2(width, 4)), dark)
	draw_rect(Rect2(off + Vector2(-half, -7), Vector2(width, 2)), Color("c4b89c", a))
	# Grietas (más visibles cuando tiembla)
	var crack := Color(0.2, 0.17, 0.14, a * (1.0 if state == "shaking" else 0.55))
	draw_polyline(PackedVector2Array([off + Vector2(-half * 0.4, -7), off + Vector2(-half * 0.2, -1), off + Vector2(-half * 0.45, 4)]), crack, 1.0, true)
	draw_polyline(PackedVector2Array([off + Vector2(half * 0.3, -7), off + Vector2(half * 0.45, -2), off + Vector2(half * 0.2, 6)]), crack, 1.0, true)
	# Musgo
	for k in int(width / 10.0):
		draw_circle(off + Vector2(-half + 5.0 + k * 10.0, -7), 2.2, Color(0.37, 0.63, 0.19, a))
	# Polvo que cae mientras tiembla
	if state == "shaking":
		for k in 3:
			var px := fmod(time * 37.0 + k * 13.0, width) - half
			draw_rect(Rect2(off + Vector2(px, 8 + fmod(time * 40.0 + k * 7.0, 10.0)), Vector2(1, 1)), Color(0.8, 0.75, 0.6, 0.8))
