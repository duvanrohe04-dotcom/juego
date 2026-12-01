extends Area2D
## Coleccionable: guayaba (moneda del nivel) o gema (secreta). Se dibuja con código.

@export_enum("guayaba", "gem") var kind := "guayaba"

var time := 0.0
var taken := false

func _ready() -> void:
	var shape := CircleShape2D.new()
	shape.radius = 7.0
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)
	time = position.x * 0.05
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var p := Vector2(0, sin(time * 3.0) * 1.5)
	if kind == "gem":
		_gem(p)
	else:
		_guayaba(p)

func _guayaba(p: Vector2) -> void:
	draw_circle(p + Vector2(0, 1), 5.5, Color(0, 0, 0, 0.2))
	draw_circle(p, 5.0, Color("9cc93a"))
	draw_circle(p + Vector2(1.5, 1.5), 3.0, Color("86b52f"))
	draw_circle(p + Vector2(-1.5, -1.5), 2.0, Color("d6ee7c"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -5), p + Vector2(5, -8), p + Vector2(2, -4)]), Color("3f8f2f"))
	draw_rect(Rect2(p + Vector2(-1, 4), Vector2(2, 1)), Color("5a3d1e"))
	if fmod(time, 2.5) < 0.25:
		draw_rect(Rect2(p + Vector2(3, -4), Vector2(1, 3)), Color.WHITE)
		draw_rect(Rect2(p + Vector2(2, -3), Vector2(3, 1)), Color.WHITE)

func _gem(p: Vector2) -> void:
	var glow := 0.25 + sin(time * 4.0) * 0.15
	draw_circle(p, 9.0, Color(0.3, 1.0, 0.8, glow))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -7), p + Vector2(6, -2), p + Vector2(0, 7), p + Vector2(-6, -2)]), Color("3fe0b5"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-6, -2), p + Vector2(0, -7), p + Vector2(6, -2), p + Vector2(0, -1)]), Color("a8f5df"))
	draw_line(p + Vector2(0, -1), p + Vector2(0, 7), Color("26a887"), 1.0)

func _on_body_entered(body: Node2D) -> void:
	if taken or not body.has_method("set_checkpoint"):
		return
	taken = true
	var main := get_tree().current_scene
	if main.has_method("collect"):
		main.collect(kind, global_position)
	queue_free()
