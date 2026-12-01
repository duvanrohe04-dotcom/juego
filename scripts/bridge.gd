extends StaticBody2D
## Puente colgante de tablas y cuerdas. Se puede pisar (colisión de un solo sentido).
## El nodo va en el centro del puente, a la altura del borde superior del suelo.

@export var width := 70.0

var time := 0.0

func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width + 8.0, 4)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, 2)
	col.one_way_collision = true
	add_child(col)

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var half := width / 2.0
	var wood := Color("9a6a3c")
	var wood_dark := Color("6b4526")
	var rope := Color("d7b98a")
	# Postes
	for x in [-half - 4.0, half]:
		draw_rect(Rect2(x, -16, 4, 22), wood_dark)
		draw_rect(Rect2(x, -18, 4, 2), wood)
	# Tablas con leve curva y vaivén
	var rope_pts := PackedVector2Array()
	var x := -half
	while x < half:
		var k := (x + half) / width
		var sag := sin(k * PI) * (1.5 + sin(time * 2.0) * 0.5)
		draw_rect(Rect2(x, sag, 5, 4), wood if int(x) % 2 == 0 else wood.darkened(0.1))
		draw_rect(Rect2(x, sag + 3, 5, 1), wood_dark)
		rope_pts.append(Vector2(x + 2.5, -12.0 + sag * 2.0))
		x += 6.0
	# Cuerda superior y amarres verticales
	rope_pts.insert(0, Vector2(-half - 2.0, -15))
	rope_pts.append(Vector2(half + 2.0, -15))
	draw_polyline(rope_pts, rope, 1.0)
	for i in range(1, rope_pts.size() - 1, 2):
		draw_line(rope_pts[i], Vector2(rope_pts[i].x, rope_pts[i].y + 12.0), rope, 1.0)
