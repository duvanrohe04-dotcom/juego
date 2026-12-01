extends AnimatableBody2D
## Balsa de madera que se mueve (horizontal o vertical) y lleva al jugador encima.

@export var width := 48.0
@export var amplitude := Vector2(40, 0)
@export var period := 2.5

var origin := Vector2.ZERO
var t := 0.0

func _ready() -> void:
	origin = position
	sync_to_physics = true
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 12)
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)

func _physics_process(delta: float) -> void:
	t += delta
	position = origin + amplitude * sin(t * TAU / period)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var half := width / 2.0
	# Brillo mágico debajo (indica que se mueve)
	var glow := 0.25 + sin(t * 4.0) * 0.1
	for k in 3:
		draw_circle(Vector2(0, 10 + k * 2), half * (0.7 - k * 0.15), Color(0.45, 1.0, 0.7, glow * (0.5 - k * 0.15)))
	# Tablas
	var x := -half
	var i := 0
	while x < half:
		var w := minf(8.0, half - x)
		var c := Color("a8743f") if i % 2 == 0 else Color("94653a")
		draw_rect(Rect2(x, -6, w - 1.0, 12), c)
		draw_line(Vector2(x + 2, -3), Vector2(x + 2, 3), Color(0, 0, 0, 0.15), 1.0)
		x += 8.0
		i += 1
	draw_rect(Rect2(-half, -6, width, 2), Color("c99a5e"))
	draw_rect(Rect2(-half, 4, width, 2), Color("6b4423"))
	# Amarres de liana
	for vx in [-half + 6.0, half - 7.0]:
		draw_rect(Rect2(vx, -7, 2, 14), Color("3f8f2f"))
		draw_circle(Vector2(vx + 1, -7), 2.0, Color("5da130"))
	# Flechas sutiles que indican la dirección del movimiento
	var dir := amplitude.normalized()
	var a := 0.35 + sin(t * 6.0) * 0.25
	for s: float in [-1.0, 1.0]:
		var tip: Vector2 = dir * (half + 6.0) * s
		var side := Vector2(-dir.y, dir.x) * 2.5
		draw_colored_polygon(PackedVector2Array([tip, tip - dir * 4.0 * s + side, tip - dir * 4.0 * s - side]), Color(1, 1, 1, a))
