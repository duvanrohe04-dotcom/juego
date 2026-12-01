extends Control
## Íconos vectoriales animados del HUD (sin imágenes): corazones con brillo, guayaba,
## gema con destello, reloj, estrellas, bandera, aviso, hoja y pausa.

const PINK := Color("ff5fa2")
const ANIMATED := ["heart", "gem", "badge", "star", "guayaba"]

var kind := "heart":
	set(value):
		var lost := kind == "heart" and value == "heart_empty"
		kind = value
		queue_redraw()
		if lost and is_inside_tree():
			_break()
var time := 0.0
var shards := 0.0   # animación de corazón que se rompe (1 → 0)

func _ready() -> void:
	time = randf() * 3.0

func _process(delta: float) -> void:
	time += delta
	if shards > 0.0:
		shards = maxf(0.0, shards - delta * 2.0)
	if kind in ANIMATED or shards > 0.0:
		queue_redraw()

func _break() -> void:
	shards = 1.0
	pivot_offset = size / 2.0
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.5, 1.5), 0.08)
	tw.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)

func _draw() -> void:
	var c := size / 2.0
	var r := minf(size.x, size.y) / 2.0
	match kind:
		"heart":
			var beat := 1.0 + maxf(0.0, sin(time * 3.0)) * 0.06
			draw_circle(c, r * 1.2, Color(1.0, 0.37, 0.64, 0.12 + sin(time * 3.0) * 0.06))
			draw_colored_polygon(_heart(c, r * beat), Color("c2185b"))
			draw_colored_polygon(_heart(c + Vector2(0, -0.6), r * beat * 0.86), PINK)
			draw_circle(c + Vector2(-r * 0.4, -r * 0.38), r * 0.2, Color(1, 1, 1, 0.75))
		"heart_empty":
			var pts := _heart(c, r)
			draw_colored_polygon(pts, Color(0, 0, 0, 0.35))
			pts.append(pts[0])
			draw_polyline(pts, Color(1.0, 0.37, 0.64, 0.6), 1.5, true)
			if shards > 0.0:
				var spread := (1.0 - shards) * r * 1.6
				for k in 5:
					var a := TAU * k / 5.0 - PI / 2.0
					draw_circle(c + Vector2(cos(a), sin(a)) * spread, 1.6 * shards + 0.4, Color(1.0, 0.45, 0.7, shards))
		"badge":
			draw_circle(c, r, Color("a3165f"))
			draw_circle(c + Vector2(0, -0.8), r - 1.0, Color("d6338a"))
			draw_arc(c, r - 1.0, -PI * 0.9, -PI * 0.2, 16, Color("ff8cc6"), 1.5, true)
			var pulse := 0.55 + sin(time * 3.0) * 0.04
			draw_colored_polygon(_heart(c, r * pulse), Color.WHITE)
		"guayaba":
			draw_circle(c, r, Color("3b2f12"))
			var bob := sin(time * 2.5) * 0.6
			draw_circle(c + Vector2(0, 1 + bob), r * 0.6, Color("86b52f"))
			draw_circle(c + Vector2(-0.6, 0.4 + bob), r * 0.52, Color("9cc93a"))
			draw_circle(c + Vector2(-r * 0.22, -r * 0.05 + bob), r * 0.2, Color("e4f59a"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.5 + bob), c + Vector2(r * 0.5, -r * 0.85 + bob), c + Vector2(r * 0.2, -r * 0.4 + bob)]), Color("3f8f2f"))
		"gem":
			draw_circle(c, r, Color("12352c"))
			draw_circle(c, r * 0.9, Color(0.25, 0.88, 0.71, 0.12 + sin(time * 2.0) * 0.08))
			var g := r * 0.62
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -g), c + Vector2(g, -g * 0.25), c + Vector2(0, g), c + Vector2(-g, -g * 0.25)]), Color("3fe0b5"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-g, -g * 0.25), c + Vector2(0, -g), c + Vector2(g, -g * 0.25), c + Vector2(0, 0)]), Color("a8f5df"))
			# Destello que cruza la gema cada pocos segundos
			var sweep := fmod(time, 2.6)
			if sweep < 0.4:
				var sx := lerpf(-g, g, sweep / 0.4)
				draw_line(c + Vector2(sx - 2, g * 0.5), c + Vector2(sx + 2, -g * 0.6), Color(1, 1, 1, 0.9), 1.5, true)
		"clock":
			draw_circle(c, r, Color("f5c542"))
			draw_circle(c, r - 1.5, Color("2a2410"))
			draw_line(c, c + Vector2(0, -r * 0.55), Color.WHITE, 1.2, true)
			draw_line(c, c + Vector2(r * 0.45, 0), Color.WHITE, 1.2, true)
		"star", "star_empty":
			var pts := PackedVector2Array()
			for k in 10:
				var a := -PI / 2.0 + TAU * k / 10.0
				var rr := r if k % 2 == 0 else r * 0.45
				pts.append(c + Vector2(cos(a), sin(a)) * rr)
			if kind == "star":
				draw_circle(c, r * 1.1, Color(1.0, 0.85, 0.3, 0.18 + sin(time * 4.0) * 0.08))
				draw_colored_polygon(pts, Color("e0a100"))
				var inner := PackedVector2Array()
				for p in pts:
					inner.append(c + (p - c) * 0.78 + Vector2(0, -0.5))
				draw_colored_polygon(inner, Color("ffcc33"))
				draw_circle(c + Vector2(-r * 0.25, -r * 0.25), r * 0.12, Color(1, 1, 1, 0.8))
			else:
				draw_colored_polygon(pts, Color(0, 0, 0, 0.4))
				pts.append(pts[0])
				draw_polyline(pts, Color(1, 0.8, 0.2, 0.45), 1.5, true)
		"flag":
			draw_rect(Rect2(c + Vector2(-r * 0.6, -r), Vector2(1.5, r * 2.0)), Color("f5a524"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.4, -r), c + Vector2(r, -r * 0.5), c + Vector2(-r * 0.4, 0)]), Color("f5a524"))
		"warn":
			draw_arc(c, r - 1.0, 0.0, TAU, 24, Color("f5c542"), 1.5, true)
			draw_rect(Rect2(c + Vector2(-0.75, -r * 0.5), Vector2(1.5, r * 0.6)), Color("f5c542"))
			draw_rect(Rect2(c + Vector2(-0.75, r * 0.3), Vector2(1.5, 1.5)), Color("f5c542"))
		"leaf":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-r, r), c + Vector2(-r * 0.6, -r * 0.4), c + Vector2(r, -r), c + Vector2(r * 0.4, r * 0.6)]), Color("f5c542"))
			draw_line(c + Vector2(-r, r), c + Vector2(r * 0.6, -r * 0.6), Color("8a6a1a"), 1.0)
		"dot":
			draw_circle(c, r, Color("3ddc97"))
		"pause", "play":
			if kind == "pause":
				draw_rect(Rect2(c + Vector2(-r * 0.55, -r * 0.6), Vector2(r * 0.38, r * 1.2)), Color.WHITE)
				draw_rect(Rect2(c + Vector2(r * 0.17, -r * 0.6), Vector2(r * 0.38, r * 1.2)), Color.WHITE)
			else:
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.4, -r * 0.6), c + Vector2(r * 0.6, 0), c + Vector2(-r * 0.4, r * 0.6)]), Color.WHITE)

func _heart(c: Vector2, r: float) -> PackedVector2Array:
	var s := r / 16.0
	var pts := PackedVector2Array()
	for i in 32:
		var t := TAU * float(i) / 32.0
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		pts.append(c + Vector2(x, y - 2.5) * s)
	return pts
