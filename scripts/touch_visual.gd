extends Node2D
## Dibujo de un botón táctil redondo (o del fondo del pad direccional).

var kind := "button"
var radius := 20.0
var text := ""
var color := Color.WHITE

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if kind == "pad":
		draw_circle(Vector2.ZERO, radius, Color(0.03, 0.08, 0.06, 0.3))
		draw_circle(Vector2.ZERO, 7.0, Color("1f6b4c", 0.6))
		return
	var pressed := false
	var b := get_parent() as TouchScreenButton
	if b:
		pressed = b.is_pressed()
	var c := color.lightened(0.25) if pressed else color
	draw_circle(Vector2(0, 2), radius, Color(0, 0, 0, 0.3 * c.a))
	draw_circle(Vector2.ZERO, radius, Color(c, minf(c.a, 0.92)))
	draw_arc(Vector2.ZERO, radius - 1.0, 0.0, TAU, 32, Color(1, 1, 1, 0.25), 1.5, true)
	var fs := 8 if text.length() > 2 else 14
	var tc := Color("0b2a1e") if color.get_luminance() > 0.5 else Color.WHITE
	draw_string(ThemeDB.fallback_font, Vector2(-radius, fs * 0.35), text, HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, fs, tc)
