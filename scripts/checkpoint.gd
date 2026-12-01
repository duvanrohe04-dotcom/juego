extends Area2D
## Checkpoint: un tótem con bandera que se iza y brilla cuando lo activas.

var active := false
var time := 0.0
var raise := 0.0   # 0 = bandera abajo, 1 = arriba

func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20, 60)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, -30)
	add_child(col)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("set_checkpoint"):
		body.set_checkpoint(global_position + Vector2(0, -14))
		if not active:
			active = true
			var main := get_tree().current_scene
			if main.has_method("checkpoint_reached"):
				main.checkpoint_reached()

func _process(delta: float) -> void:
	time += delta
	if active:
		raise = minf(1.0, raise + delta * 2.5)
	queue_redraw()

func _draw() -> void:
	if active:
		draw_circle(Vector2(0, -26), 20.0 + sin(time * 3.0) * 2.0, Color(1.0, 0.85, 0.3, 0.12))
	# Base de piedra
	draw_rect(Rect2(-7, -4, 14, 4), Color("8a7d6b"))
	draw_rect(Rect2(-7, -4, 14, 1.5), Color("b3a68e"))
	# Poste de madera
	draw_rect(Rect2(-1.5, -44, 3, 40), Color("6b4423"))
	draw_rect(Rect2(-1.5, -44, 1, 40), Color("8b5a2b"))
	draw_circle(Vector2(0, -45), 2.2, Color("ffcc33") if active else Color("8a7d6b"))
	# Bandera que ondea
	var top := lerpf(-14.0, -43.0, raise)
	var c := Color("ffcc33") if active else Color("c9c2b2")
	var pts := PackedVector2Array()
	for i in 6:
		var x := 1.5 + i * 3.0
		pts.append(Vector2(x, top + sin(time * 5.0 - i * 0.8) * 1.2 * (i / 5.0)))
	for i in range(5, -1, -1):
		var x := 1.5 + i * 3.0
		pts.append(Vector2(x, top + 10.0 - i * 0.9 + sin(time * 5.0 - i * 0.8) * 1.2 * (i / 5.0)))
	draw_colored_polygon(pts, c)
	if active:
		draw_circle(Vector2(8, top + 4.5), 2.0, Color("2f7d3a"))
