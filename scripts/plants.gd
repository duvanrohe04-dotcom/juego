extends Node2D
## Helechos y flores tropicales decorativos que se mecen sobre el suelo.
## Cada punto de `spots` es la base de una planta (x, y del borde superior del suelo).

@export var spots := PackedVector2Array()

const FLOWERS := [Color("9b5de5"), Color("3fa6e0"), Color("e05aa8"), Color("f2b134")]

var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	for i in spots.size():
		var base := spots[i]
		var sway := sin(time * 1.8 + base.x * 0.05) * 1.5
		if i % 2 == 0:
			_fern(base, sway)
		else:
			_flower(base, sway, FLOWERS[i % FLOWERS.size()])

func _fern(base: Vector2, sway: float) -> void:
	var c := Color("3c8f3a")
	for k in 5:
		var ang := deg_to_rad(-70.0 + k * 35.0)
		var tip := base + Vector2(sin(ang) * 10.0 + sway, -cos(ang) * 10.0 - 4.0)
		draw_line(base, tip, c, 2.0)
		draw_circle(tip, 1.5, c.lightened(0.15))

func _flower(base: Vector2, sway: float, color: Color) -> void:
	var head := base + Vector2(sway, -12)
	draw_line(base, head, Color("2f6e2f"), 1.0)
	draw_line(base + Vector2(0, -4), base + Vector2(-4, -7), Color("3c8f3a"), 2.0)
	draw_rect(Rect2(head + Vector2(-3, -1), Vector2(6, 2)), color)
	draw_rect(Rect2(head + Vector2(-1, -3), Vector2(2, 6)), color)
	draw_rect(Rect2(head + Vector2(-1, -1), Vector2(2, 2)), Color("ffe680"))
