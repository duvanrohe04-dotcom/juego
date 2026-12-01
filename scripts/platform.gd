extends StaticBody2D
## Plataforma con terreno dibujado (estilo pintado, a juego con el fondo).
## La colisión es exactamente el rectángulo `size`; todo lo demás es decoración.
##   grass: tierra con borde de pasto ondulado, piedras y raíces
##   sand:  orilla del río, arena con guijarros
##   wood:  tronco/raíz con corteza, anillos y musgo

@export var size := Vector2(128, 16)
@export_enum("grass", "sand", "wood") var style := "grass"

const PALETTE := {
	"grass": {"top": Color("5da130"), "top_hi": Color("8ccf4a"), "top_lo": Color("3f7a22"), "body": Color("7a5232"), "body_lo": Color("4e331f"), "stone": Color("5c3d24")},
	"sand": {"top": Color("e3c88a"), "top_hi": Color("f3e1b0"), "top_lo": Color("b99a5c"), "body": Color("b08350"), "body_lo": Color("7a5a36"), "stone": Color("8a6a44")},
	"wood": {"top": Color("6aa33a"), "top_hi": Color("9bd35a"), "top_lo": Color("8b5a2b"), "body": Color("8b5a2b"), "body_lo": Color("5e3b1b"), "stone": Color("6b4423")},
}

var _time := 0.0
var _tufts: Array = []      # [x, alto, fase, color]
var _stones: Array = []     # [centro, radio]
var _roots: Array = []      # [puntos]
var _bumps: Array = []      # [x, radio]
var _flowers: Array = []    # [x, color, fase]

func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)
	_generate()

func _generate() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(global_position.x * 7.0 + global_position.y * 13.0)
	var left := -size.x / 2.0
	var top := -size.y / 2.0
	var pal: Dictionary = PALETTE[style]
	var x := left
	while x < -left:
		_bumps.append([x, rng.randf_range(2.5, 4.5)])
		x += rng.randf_range(4.0, 7.0)
	if style == "wood":
		return
	x = left + rng.randf_range(2.0, 6.0)
	while x < -left - 2.0:
		_tufts.append([x, rng.randf_range(3.0, 6.0), rng.randf() * TAU, (pal["top"] as Color).darkened(rng.randf_range(0.0, 0.25))])
		x += rng.randf_range(3.0, 9.0)
	for i in int(size.x / 26.0):
		_stones.append([Vector2(left + rng.randf_range(6.0, size.x - 6.0), top + rng.randf_range(12.0, maxf(13.0, size.y - 4.0))), rng.randf_range(1.5, 3.5)])
	if style == "grass" and size.y > 20.0:
		for i in int(size.x / 70.0):
			var sx := left + rng.randf_range(10.0, size.x - 10.0)
			var pts := PackedVector2Array([Vector2(sx, top + 8)])
			for k in 3:
				pts.append(pts[pts.size() - 1] + Vector2(rng.randf_range(-5.0, 5.0), rng.randf_range(4.0, 7.0)))
			_roots.append(pts)
	var fcols := [Color("ff7eb6"), Color("ffd84a"), Color("8fd3ff"), Color("ffffff")]
	for i in int(size.x / 45.0):
		_flowers.append([left + rng.randf_range(6.0, size.x - 6.0), fcols[rng.randi() % fcols.size()], rng.randf() * TAU])

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var pal: Dictionary = PALETTE[style]
	var left := -size.x / 2.0
	var top := -size.y / 2.0
	var r := Rect2(left, top, size.x, size.y)

	# Sombra suave debajo de las plataformas flotantes
	if size.y <= 16.0:
		for k in 4:
			draw_rect(Rect2(left + 3.0 + k, -top + 1.0 + k * 2.0, size.x - 6.0 - k * 2.0, 2.0), Color(0, 0, 0, 0.13 - k * 0.03))

	if style == "wood":
		_draw_log(pal, r)
		return

	# Cuerpo de tierra con degradado hacia abajo
	draw_rect(r, pal["body"])
	var bands := 5
	for k in bands:
		var t := float(k) / bands
		draw_rect(Rect2(left, top + 6.0 + t * (size.y - 6.0), size.x, (size.y - 6.0) / bands + 1.0), Color(pal["body_lo"], t * 0.7))
	for pts in _roots:
		draw_polyline(pts, Color(pal["body_lo"], 0.8), 1.5, true)
	for s in _stones:
		draw_circle(s[0], s[1], pal["stone"])
		draw_circle(s[0] + Vector2(-s[1] * 0.3, -s[1] * 0.3), s[1] * 0.45, Color(1, 1, 1, 0.12))

	# Borde de pasto ondulado con luz arriba
	draw_rect(Rect2(left, top, size.x, 4.0), pal["top"])
	for b in _bumps:
		draw_circle(Vector2(b[0], top + 4.0), b[1], pal["top_lo"])
		draw_circle(Vector2(b[0], top + 3.0), b[1], pal["top"])
	draw_rect(Rect2(left, top, size.x, 1.5), pal["top_hi"])
	# Bordes laterales redondeados
	draw_circle(Vector2(left, top + 3.0), 4.0, pal["top"])
	draw_circle(Vector2(-left, top + 3.0), 4.0, pal["top"])

	# Briznas que se mecen y florecitas
	for t in _tufts:
		var sway := sin(_time * 2.0 + t[2]) * 1.2
		var base := Vector2(t[0], top + 1.0)
		draw_line(base, base + Vector2(sway - 1.0, -t[1]), t[3], 1.2, true)
		draw_line(base + Vector2(1.5, 0), base + Vector2(sway + 2.0, -t[1] * 0.7), (t[3] as Color).lightened(0.2), 1.0, true)
	for f in _flowers:
		var sway := sin(_time * 1.8 + f[2]) * 1.0
		var head := Vector2(f[0] + sway, top - 5.0)
		draw_line(Vector2(f[0], top + 1.0), head, Color("3f7a22"), 1.0, true)
		for k in 4:
			var a := TAU * k / 4.0 + _time * 0.3
			draw_circle(head + Vector2(cos(a), sin(a)) * 1.4, 1.2, f[1])
		draw_circle(head, 0.9, Color("ffcf3a"))

func _draw_log(pal: Dictionary, r: Rect2) -> void:
	var h := r.size.y
	draw_rect(Rect2(r.position + Vector2(h * 0.5, 0), Vector2(r.size.x - h, h)), pal["body"])
	draw_circle(r.position + Vector2(h * 0.5, h * 0.5), h * 0.5, pal["body"])
	# Vetas de corteza
	var x := r.position.x + h * 0.6
	var i := 0
	while x < r.end.x - h * 0.6:
		draw_line(Vector2(x, r.position.y + 4.0 + (i % 2) * 3.0), Vector2(x + 7.0, r.position.y + 4.0 + (i % 2) * 3.0), pal["body_lo"], 1.0, true)
		x += 9.0
		i += 1
	draw_rect(Rect2(r.position.x + h * 0.5, r.end.y - 3.0, r.size.x - h, 3.0), Color(pal["body_lo"], 0.7))
	# Corte del tronco con anillos (extremo derecho)
	var c := Vector2(r.end.x - h * 0.5, r.position.y + h * 0.5)
	draw_circle(c, h * 0.5, Color("c89a5a"))
	draw_arc(c, h * 0.32, 0.0, TAU, 20, Color("8b5a2b"), 1.0, true)
	draw_arc(c, h * 0.15, 0.0, TAU, 16, Color("8b5a2b"), 1.0, true)
	draw_arc(c, h * 0.5, 0.0, TAU, 24, pal["body_lo"], 1.0, true)
	# Musgo arriba
	for b in _bumps:
		if b[0] > r.position.x + 2.0 and b[0] < r.end.x - h * 0.6:
			draw_circle(Vector2(b[0], r.position.y + 1.0), b[1] * 0.7, pal["top"])
	draw_rect(Rect2(r.position.x + h * 0.4, r.position.y - 1.0, r.size.x - h, 1.5), pal["top_hi"])
