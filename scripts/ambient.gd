extends Node2D
## Vida ambiental en el nivel: mariposas que revolotean, libélulas sobre el agua y
## luciérnagas en el claro. Todo dibujado con código.

const WING_COLORS := [Color("f2b134"), Color("3fa6e0"), Color("e05aa8"), Color("ffffff")]

@export var length := 640.0   # ancho del nivel; los animales se reparten a lo largo

var BUTTERFLIES: Array[Vector2] = []
var DRAGONFLIES: Array[Vector2] = []
var FIREFLY_AREA := Rect2(0, 220, 440, 110)
var time := 0.0

func _ready() -> void:
	var x := 150.0
	var i := 0
	while x < length:
		BUTTERFLIES.append(Vector2(x, 298 - (i % 2) * 6))
		if i % 2 == 0:
			DRAGONFLIES.append(Vector2(x + 140.0, 322))
		x += 280.0
		i += 1
	FIREFLY_AREA = Rect2(maxf(0.0, length - 520.0), 220, 440, 110)

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	for i in BUTTERFLIES.size():
		_butterfly(i)
	for i in DRAGONFLIES.size():
		_dragonfly(i)
	for i in 14:
		_firefly(i)

func _butterfly(i: int) -> void:
	var t := time + i * 1.7
	var p := BUTTERFLIES[i] + Vector2(sin(t * 0.7) * 34.0, sin(t * 1.3) * 12.0 - 18.0)
	var flap := absf(sin(t * 16.0))
	var c: Color = WING_COLORS[i % WING_COLORS.size()]
	var w := 1.0 + flap * 3.0
	draw_rect(Rect2(p + Vector2(-w, -3), Vector2(w, 3)), c)
	draw_rect(Rect2(p + Vector2(1, -3), Vector2(w, 3)), c)
	draw_rect(Rect2(p + Vector2(-w * 0.7, 0), Vector2(w * 0.7, 2)), c.darkened(0.2))
	draw_rect(Rect2(p + Vector2(1, 0), Vector2(w * 0.7, 2)), c.darkened(0.2))
	draw_rect(Rect2(p + Vector2(0, -3), Vector2(1, 5)), Color("2a1d14"))

func _dragonfly(i: int) -> void:
	var t := time * 0.9 + i * 2.3
	# Se queda quieta un momento y luego da un salto rápido, como las libélulas reales
	var hop := floorf(t)
	var frac := t - hop
	var target := Vector2(sin(hop * 2.1) * 28.0, cos(hop * 1.7) * 8.0 - 14.0)
	var prev := Vector2(sin((hop - 1.0) * 2.1) * 28.0, cos((hop - 1.0) * 1.7) * 8.0 - 14.0)
	var p := DRAGONFLIES[i] + prev.lerp(target, smoothstep(0.0, 0.25, frac))
	var body := Color("2fd3c0")
	draw_rect(Rect2(p + Vector2(-5, 0), Vector2(8, 1)), body)
	draw_rect(Rect2(p + Vector2(2, -1), Vector2(2, 2)), body.darkened(0.3))
	var wing := Color(0.85, 0.95, 1.0, 0.45 + absf(sin(time * 40.0)) * 0.3)
	draw_rect(Rect2(p + Vector2(-2, -3), Vector2(3, 2)), wing)
	draw_rect(Rect2(p + Vector2(-2, 1), Vector2(3, 2)), wing)

func _firefly(i: int) -> void:
	var seed_v := Vector2(fmod(i * 97.3, 1.0), fmod(i * 41.7, 1.0))
	var base := FIREFLY_AREA.position + FIREFLY_AREA.size * Vector2(fposmod(i * 0.137, 1.0), fposmod(i * 0.271, 1.0))
	var p := base + Vector2(sin(time * 0.5 + i) * 14.0, cos(time * 0.7 + i * 1.3) * 9.0) + seed_v
	var glow := clampf(sin(time * 2.2 + i * 0.9), 0.0, 1.0)
	if glow <= 0.0:
		return
	draw_circle(p, 3.0, Color(1.0, 0.95, 0.5, 0.18 * glow))
	draw_rect(Rect2(p, Vector2(1, 1)), Color(1.0, 1.0, 0.7, glow))
