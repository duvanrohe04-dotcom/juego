extends Area2D
## Meta: arco de piedra antigua con un cristal que flota y brilla. Tocarla completa el nivel.

var time := 0.0

func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(28, 60)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, -30)
	add_child(col)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("set_checkpoint"):
		return
	var main := get_tree().current_scene
	if main.has_method("level_complete"):
		main.level_complete()

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var stone := Color("8a7d6b")
	var light := Color("b3a68e")
	var moss := Color("5da130")
	# Halo
	for k in 4:
		draw_circle(Vector2(0, -40), 34.0 - k * 6.0 + sin(time * 2.0) * 2.0, Color(0.5, 1.0, 0.85, 0.05 + k * 0.025))
	# Columnas del arco
	for s: float in [-1.0, 1.0]:
		var x: float = s * 18.0 - 5.0
		draw_rect(Rect2(x, -58, 10, 58), stone)
		draw_rect(Rect2(x, -58, 3, 58), light)
		for k in 4:
			draw_line(Vector2(x, -12 - k * 13), Vector2(x + 10, -12 - k * 13), stone.darkened(0.25), 1.0)
		draw_circle(Vector2(x + 5, -58), 4.0, moss)
	# Dintel
	draw_rect(Rect2(-26, -66, 52, 9), stone)
	draw_rect(Rect2(-26, -66, 52, 2), light)
	draw_circle(Vector2(-20, -66), 3.0, moss)
	draw_circle(Vector2(12, -67), 3.5, moss)
	# Cristal flotante que gira
	var cy := -38.0 + sin(time * 2.0) * 3.0
	var w := 7.0 * absf(cos(time * 1.5)) + 1.5
	var gem := PackedVector2Array([Vector2(0, cy - 11), Vector2(w, cy), Vector2(0, cy + 11), Vector2(-w, cy)])
	draw_colored_polygon(gem, Color("3fe0b5"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, cy - 11), Vector2(w, cy), Vector2(0, cy)]), Color("a8f5df"))
	# Chispas que giran alrededor
	for k in 6:
		var a := time * 1.6 + TAU * k / 6.0
		var p := Vector2(cos(a) * 16.0, cy + sin(a) * 6.0)
		draw_circle(p, 1.2, Color(1.0, 1.0, 0.8, 0.6 + sin(time * 5.0 + k) * 0.3))
