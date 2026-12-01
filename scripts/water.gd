extends Area2D
## Agua animada (olas y destellos). Tocarla hace respawn.

@export var size := Vector2(100, 40)
@export var color := Color(0.22, 0.66, 0.78)

var time := 0.0

func _ready() -> void:
	# La zona de colisión empieza un poco más abajo para no activarse al pisar el borde del suelo
	var shape := RectangleShape2D.new()
	shape.size = Vector2(size.x, size.y - 12.0)
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0, 6)
	add_child(col)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var left := -size.x / 2.0
	var top := -size.y / 2.0
	var x := 0.0
	while x < size.x:
		var w := minf(2.0, size.x - x)
		var wave := sin((global_position.x + left + x) * 0.15 + time * 3.0) * 1.5
		var sy := top + 4.0 + wave
		draw_rect(Rect2(left + x, sy, w, size.y - (sy - top)), color)
		draw_rect(Rect2(left + x, sy, w, 2), Color(0.85, 0.97, 1.0))
		x += 2.0
	draw_rect(Rect2(left, top + 18, size.x, size.y - 18), color.darkened(0.25))
	for i in 3:
		var sx := fposmod(i * 37.0 + time * 12.0, size.x - 3.0)
		draw_rect(Rect2(left + sx, top + 10 + i * 6, 3, 1), Color(1, 1, 1, 0.5))

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("respawn"):
		body.call_deferred("respawn")
