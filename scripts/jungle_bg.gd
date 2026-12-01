extends Node2D
## Capas ambientales dibujadas con código, intercaladas en el fondo pintado:
## bandadas de aves, bancos de niebla que se desplazan y haces de luz.

@export_enum("birds", "mist", "rays") var kind := "birds"

var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	match kind:
		"birds":
			_draw_birds()
		"mist":
			_draw_mist()
		"rays":
			_draw_rays()

func _draw_birds() -> void:
	for f in 2:
		var base := Vector2(fposmod(time * (22.0 + f * 9.0) + f * 300.0, 640.0), 60.0 + f * 40.0 + sin(time * 0.6 + f) * 8.0)
		for b in 5:
			var p := base + Vector2(-abs(b - 2) * 9.0 - b * 2.0, abs(b - 2) * 5.0 + sin(time * 2.0 + b) * 1.5)
			var flap := sin(time * 10.0 + b * 1.3) * 2.5
			var c := Color(0.16, 0.2, 0.26, 0.75)
			draw_line(p, p + Vector2(-4, -flap), c, 1.2, true)
			draw_line(p, p + Vector2(4, -flap), c, 1.2, true)

func _draw_mist() -> void:
	var off := fposmod(time * 7.0, 800.0)
	for m in [Vector3(80, 265, 1.0), Vector3(330, 285, 1.4), Vector3(560, 255, 0.9), Vector3(720, 295, 1.2)]:
		var x := fposmod(m.x + off, 800.0)
		for k in 5:
			draw_circle(Vector2(x + k * 22.0 * m.z, m.y + sin(k * 1.7) * 6.0), 26.0 * m.z, Color(1.0, 0.97, 0.88, 0.09))

func _draw_rays() -> void:
	for i in 4:
		var x := 60.0 + i * 160.0
		var a := 0.06 + sin(time * 0.8 + i * 1.7) * 0.035
		var pts := PackedVector2Array([Vector2(x, 0), Vector2(x + 26, 0), Vector2(x + 110, 360), Vector2(x + 50, 360)])
		draw_colored_polygon(pts, Color(1.0, 0.95, 0.72, a))
