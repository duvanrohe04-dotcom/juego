extends Node2D
## Personajes vectoriales con esqueleto animado (sin imágenes): Tomás, Luna y el soldado.
## El origen del nodo está en los pies. Se dibuja primero un contorno y luego el relleno.
## Animaciones: respirar/parpadear/mirar (idle), correr con rodillas y codos, saltar, caer,
## y movimiento secundario (cola de cabello, mochila, sombrero).

const OUTLINE := Color(0.09, 0.06, 0.06)

const LOOKS := {
	"tomas": {
		"skin": Color("eab38a"), "hair": Color("5a3a22"), "shirt": Color("f2e3c0"), "top": Color("6b8e3a"),
		"pants": Color("8a6a44"), "boots": Color("4a2e1a"), "hat": Color("c9a46a"), "band": Color("6b4a2e"),
		"pack": Color("a0522d"), "scarf": Color("d94a3a"), "eyes": Color("3a2414"),
	},
	"luna": {
		"skin": Color("c98e66"), "hair": Color("2b1b12"), "shirt": Color("f08a24"), "top": Color("f08a24"),
		"pants": Color("34466b"), "boots": Color("6b4423"), "bandana": Color("2fb7a8"),
		"strap": Color("7a4f2a"), "eyes": Color("2a1a10"), "ponytail": true,
	},
	"mateo": {
		"skin": Color("f1c27d"), "hair": Color("1b1b1b"), "shirt": Color("2d7dd2"), "top": Color("2d7dd2"),
		"pants": Color("2b2f3a"), "boots": Color("d94a3a"), "cap": Color("f5a524"), "pack": Color("3a7d44"),
		"eyes": Color("1b1b1b"),
	},
	"sara": {
		"skin": Color("8d5524"), "hair": Color("2b1b12"), "shirt": Color("f2c230"), "top": Color("f2c230"),
		"pants": Color("4b8f5a"), "boots": Color("5a3a22"), "strap": Color("7a4f2a"), "eyes": Color("1a0f08"),
		"puffs": true,
	},
	"soldier": {
		"skin": Color("d29c74"), "hair": Color("3a2a1a"), "shirt": Color("5d6b3a"), "top": Color("5d6b3a"),
		"pants": Color("4d5a30"), "boots": Color("1e1e1e"), "helmet": Color("4f5d33"),
		"pack": Color("47512e"), "camo": true, "eyes": Color("1a1a1a"),
	},
}

var look := "tomas":
	set(value):
		look = value
		queue_redraw()
var state := "idle"   # idle, run, jump, fall
var phase := 0.0
var vel := Vector2.ZERO   # velocidad del cuerpo (para el movimiento secundario)

var _time := 0.0
var _pony := 0.6
var _pack := 0.0
var _o := false   # pasada de contorno

func _process(delta: float) -> void:
	_time += delta
	phase += delta * (12.0 if state == "run" else 3.0)
	# Resorte simple para la cola de cabello y la mochila
	var target := 0.5 + clampf(absf(vel.x) / 160.0, 0.0, 1.0) * 0.7 + clampf(-vel.y / 330.0, -0.6, 0.6) * 0.6
	if state == "run":
		target += sin(phase * 2.0) * 0.12
	_pony = lerpf(_pony, target, minf(1.0, delta * 8.0))
	_pack = lerpf(_pack, (sin(phase * 2.0) * 0.8 if state == "run" else 0.0) + clampf(vel.y / 300.0, -1.0, 1.0), minf(1.0, delta * 10.0))
	queue_redraw()

# --- Pose ---

func _pose() -> Dictionary:
	var p := phase
	var d := {"bob": 0.0, "lean": 0.0, "ta": 0.05, "tb": -0.05, "ka": 0.1, "kb": 0.1,
		"aa": 0.15, "ab": -0.1, "ea": 0.3, "eb": 0.2, "tilt": 0.0, "look": 0.0, "breath": 0.0}
	match state:
		"run":
			d.ta = sin(p) * 0.85
			d.tb = -d.ta
			d.ka = 0.15 + maxf(0.0, -sin(p + 0.9)) * 1.4
			d.kb = 0.15 + maxf(0.0, sin(p + 0.9)) * 1.4
			d.aa = -sin(p) * 0.9
			d.ab = sin(p) * 0.9
			d.ea = 1.3
			d.eb = 1.3
			d.lean = 0.16
			d.bob = -absf(cos(p)) * 1.6
			d.tilt = sin(p * 2.0) * 0.04
		"idle":
			d.breath = sin(p * 0.9)
			d.bob = d.breath * 0.45
			d.aa = 0.12 + d.breath * 0.04
			d.ab = -0.08 - d.breath * 0.04
			d.tilt = sin(p * 0.45) * 0.05
			d.look = clampf(sin(p * 0.37) * 2.0, -1.0, 1.0)
		"jump":
			d.ta = -1.0
			d.ka = 1.7
			d.tb = 0.35
			d.kb = 0.9
			d.aa = -2.5
			d.ea = 0.4
			d.ab = 2.3
			d.eb = 0.4
			d.lean = -0.06
			d.tilt = -0.08
		"fall":
			d.ta = -0.35
			d.ka = 0.6
			d.tb = 0.3
			d.kb = 0.35
			d.aa = -2.1 + sin(p * 5.0) * 0.35
			d.ab = 2.1 + cos(p * 5.0) * 0.35
			d.ea = 0.5
			d.eb = 0.5
			d.tilt = 0.06
	return d

static func _dir(a: float) -> Vector2:
	return Vector2(sin(a), cos(a))   # 0 = hacia abajo, positivo = hacia adelante

# --- Dibujo ---

func _draw() -> void:
	# Sombra en el suelo
	if state == "idle" or state == "run":
		var pts := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			pts.append(Vector2(cos(a) * 8.0, sin(a) * 1.6 + 0.5))
		draw_colored_polygon(pts, Color(0, 0, 0, 0.25))
	var pose := _pose()
	_o = true
	_figure(pose)
	_o = false
	_figure(pose)

func _limb(a: Vector2, b: Vector2, w: float, c: Color) -> void:
	var col := OUTLINE if _o else c
	var ww := w + 2.0 if _o else w
	draw_line(a, b, col, ww, true)
	draw_circle(a, ww * 0.5, col)
	draw_circle(b, ww * 0.5, col)

func _disc(p: Vector2, r: float, c: Color) -> void:
	draw_circle(p, r + 1.0 if _o else r, OUTLINE if _o else c)

func _poly(pts: PackedVector2Array, c: Color) -> void:
	if _o:
		var center := Vector2.ZERO
		for q in pts:
			center += q
		center /= pts.size()
		var big := PackedVector2Array()
		for q in pts:
			big.append(q + (q - center).normalized() * 1.0)
		draw_colored_polygon(big, OUTLINE)
	else:
		draw_colored_polygon(pts, c)

func _figure(d: Dictionary) -> void:
	var L: Dictionary = LOOKS[look]
	var skin: Color = L["skin"]
	var bob: float = d.bob
	var lean: float = d.lean
	var breath: float = d.breath
	var hip := Vector2(0, -10.0 + bob)
	var up := Vector2(sin(lean), -cos(lean))
	var shoulder: Vector2 = hip + up * (9.0 + breath * 0.3)
	var neck: Vector2 = shoulder + up * 1.5
	var head: Vector2 = neck + up * 5.5 + Vector2(0.5, 0)

	# Mochila (detrás)
	if L.has("pack"):
		var pc: Color = L["pack"]
		var pb: Vector2 = shoulder + Vector2(-4.5, 1.5 + _pack * 0.6)
		_limb(pb, pb + Vector2(0.3, 5.5), 5.5, pc)
		if not _o:
			draw_line(pb + Vector2(-1.5, 2.5), pb + Vector2(1.5, 2.5), pc.darkened(0.3), 1.0, true)

	# Cola de cabello (detrás de la cabeza)
	if L.get("ponytail", false):
		var root: Vector2 = head + Vector2(-5.0, -2.5)
		var a := _pony + PI * 0.5
		var hc: Color = L["hair"]
		var dirv := Vector2(-sin(a), cos(a))
		dirv = Vector2(-absf(dirv.x) - 0.2, dirv.y).normalized()
		var p1: Vector2 = root + dirv * 3.5
		var p2: Vector2 = p1 + (dirv + Vector2(0, 0.35)).normalized() * 3.5
		_limb(root, p1, 3.6, hc)
		_limb(p1, p2, 2.6, hc)
		if not _o:
			draw_circle(root, 1.6, L["bandana"])

	# Brazo y pierna de atrás
	_arm(shoulder + Vector2(-1.0, 0.5), d.ab, d.eb, L, true)
	_leg(hip + Vector2(-1.2, 0), d.tb, d.kb, L, true)

	# Torso
	var top: Color = L["top"]
	_limb(hip + up * 1.0, shoulder, 8.0, top)
	if not _o:
		if look == "tomas":
			draw_line(hip + up * 1.5 + Vector2(1.5, 0), shoulder + Vector2(1.8, 0.5), L["shirt"], 2.2, true)   # camisa bajo el chaleco abierto
			draw_circle(shoulder + Vector2(2.6, 3.0), 1.0, top.darkened(0.2))   # bolsillo
		if L.has("strap"):
			draw_line(shoulder + Vector2(-3.0, 0.5), hip + Vector2(3.0, -1.5), L["strap"], 1.4, true)   # correa del bolso
		if look == "sara":
			for k in 3:
				draw_circle(shoulder + up * (-2.0 - k * 2.4) + Vector2(1.8, 0), 0.6, top.darkened(0.35))   # botones del impermeable
		if look == "mateo":
			draw_line(shoulder + Vector2(-1.0, 3.0), shoulder + Vector2(3.0, 3.0), Color.WHITE, 1.2, true)   # franja de la camiseta
		if L.get("camo", false):
			for s in [Vector2(-2, 3), Vector2(1.5, 6), Vector2(2.5, 1), Vector2(-1.5, 7.5)]:
				draw_circle(hip + up * s.y + Vector2(s.x, 0), 1.3, top.darkened(0.3))
		draw_line(hip + up * 1.2 + Vector2(-4, 0), hip + up * 1.2 + Vector2(4, 0), L["pants"].darkened(0.35), 1.5, true)   # cinturón
		draw_line(shoulder + Vector2(-3.5, 1.0), shoulder + Vector2(-3.5, 7.0), Color(0, 0, 0, 0.12), 2.0, true)   # sombra lateral

	# Pierna de adelante
	_leg(hip + Vector2(1.2, 0), d.ta, d.ka, L, false)

	# Cuello y pañuelo
	_limb(shoulder, neck, 2.6, skin)
	if L.has("scarf") and not _o:
		_poly(PackedVector2Array([neck + Vector2(-2.5, 0.5), neck + Vector2(3.0, 0.5), neck + Vector2(0.8, 3.5)]), L["scarf"])

	# Cabeza
	_head(head, d, L)

	# Brazo de adelante
	_arm(shoulder + Vector2(1.0, 0.5), d.aa, d.ea, L, false)

func _leg(hip: Vector2, thigh: float, knee: float, L: Dictionary, back: bool) -> void:
	var pants: Color = L["pants"]
	var boots: Color = L["boots"]
	if back and not _o:
		pants = pants.darkened(0.2)
		boots = boots.darkened(0.2)
	var k := hip + _dir(thigh) * 5.0
	var f := k + _dir(thigh - knee) * 5.0
	_limb(hip, k, 4.2, pants)
	_limb(k, f, 3.6, pants)
	var fwd := Vector2(1, 0).rotated((thigh - knee) * 0.3)
	_limb(f + Vector2(-0.5, 0.3), f + fwd * 2.8 + Vector2(0, 0.6), 3.2, boots)
	if L.get("camo", false) and not _o:
		draw_circle(hip.lerp(k, 0.5), 1.0, pants.darkened(0.3))

func _arm(sh: Vector2, arm: float, elbow: float, L: Dictionary, back: bool) -> void:
	var sleeve: Color = L["shirt"] if look == "tomas" else L["top"]
	var skin: Color = L["skin"]
	if back and not _o:
		sleeve = sleeve.darkened(0.2)
		skin = skin.darkened(0.15)
	var e := sh + _dir(arm) * 4.5
	var h := e + _dir(arm + elbow) * 4.0
	_limb(sh, e, 3.2, sleeve)
	_limb(e, h, 2.6, skin)
	_disc(h, 1.6, skin)

func _head(c: Vector2, d: Dictionary, L: Dictionary) -> void:
	var skin: Color = L["skin"]
	var hair: Color = L["hair"]
	var rot: float = d.tilt

	# Pelo de atrás / casco
	if L.has("helmet"):
		pass
	elif look == "luna":
		_disc(c + Vector2(-1.0, -0.8), 6.9, hair)
	elif L.get("puffs", false):
		var bounce := sin(_time * 3.0) * 0.4 + _pack * 0.3
		_disc(c + Vector2(-4.8, -5.5 + bounce), 4.0, hair)
		_disc(c + Vector2(2.8, -6.8 + bounce), 3.6, hair)
		_disc(c + Vector2(-1.0, -0.8), 6.8, hair)
	else:
		_disc(c + Vector2(-1.2, -0.5), 6.4, hair)

	_disc(c, 6.2, skin)
	_disc(c + Vector2(-3.6, 0.6), 1.5, skin)   # oreja
	if _o:
		_hat(c, L)
		return

	# Cara
	draw_circle(c + Vector2(-3.6, 0.6), 0.7, skin.darkened(0.2))
	var blink := fmod(_time, 4.2) < 0.12
	var lk: float = d.look
	for ex in [1.6, 4.4]:
		var e := c + Vector2(ex, -0.6).rotated(rot)
		if blink:
			draw_line(e + Vector2(-1.0, 0), e + Vector2(1.0, 0), L["eyes"], 0.8, true)
		else:
			draw_circle(e, 1.45, Color.WHITE)
			draw_circle(e + Vector2(0.45 + lk * 0.35, 0.1), 0.95, L["eyes"])
			draw_circle(e + Vector2(0.75 + lk * 0.35, -0.35), 0.35, Color.WHITE)
	draw_line(c + Vector2(0.5, -2.8), c + Vector2(2.6, -3.1), hair.darkened(0.1), 0.8, true)   # cejas
	draw_line(c + Vector2(3.5, -3.1), c + Vector2(5.4, -2.7), hair.darkened(0.1), 0.8, true)
	draw_arc(c + Vector2(3.2, 2.0), 1.4, 0.3, PI - 0.3, 8, skin.darkened(0.45), 0.8, true)   # sonrisa
	draw_circle(c + Vector2(5.2, 1.3), 1.1, Color(1.0, 0.45, 0.45, 0.35))   # rubor
	draw_circle(c + Vector2(0.0, 1.3), 1.0, Color(1.0, 0.45, 0.45, 0.25))

	if look == "luna":
		# Flequillo y bandana
		draw_colored_polygon(PackedVector2Array([c + Vector2(-5.5, -2.0), c + Vector2(-2.0, -6.6), c + Vector2(3.5, -6.0), c + Vector2(6.2, -2.6), c + Vector2(2.5, -4.0), c + Vector2(0.5, -2.6), c + Vector2(-1.5, -3.8)]), hair)
		draw_arc(c + Vector2(-0.3, 0.2), 6.6, PI + 0.35, TAU - 0.45, 14, L["bandana"], 1.8, true)
	elif look == "sara":
		draw_colored_polygon(PackedVector2Array([c + Vector2(-5.8, -1.0), c + Vector2(-3.0, -6.2), c + Vector2(2.0, -6.6), c + Vector2(5.8, -3.2), c + Vector2(2.0, -4.4), c + Vector2(-1.5, -3.6), c + Vector2(-3.5, -2.0)]), hair)
		for k in 4:
			draw_circle(c + Vector2(-3.5 + k * 2.4, -5.2), 1.1, hair.lightened(0.12))   # rizos
	elif look == "tomas" or look == "mateo":
		draw_colored_polygon(PackedVector2Array([c + Vector2(-5.6, -1.5), c + Vector2(-3.5, -5.8), c + Vector2(1.0, -6.4), c + Vector2(-0.5, -4.2), c + Vector2(-3.0, -2.5)]), hair)
	_hat(c, L)

func _hat(c: Vector2, L: Dictionary) -> void:
	if L.has("hat"):
		var hat: Color = L["hat"]
		var tilt := sin(_time * 2.0) * 0.03 + _pack * 0.04
		var brim := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			brim.append(c + Vector2(0.8 + cos(a) * 9.0, -5.0 + sin(a) * 1.8).rotated(tilt))
		_poly(brim, hat.darkened(0.08))
		var crown := PackedVector2Array([c + Vector2(-4.5, -5.0), c + Vector2(-4.0, -9.0), c + Vector2(-1.5, -10.4), c + Vector2(3.0, -10.4), c + Vector2(5.5, -9.0), c + Vector2(6.0, -5.0)])
		_poly(crown, hat)
		if not _o:
			draw_line(c + Vector2(-4.4, -6.3), c + Vector2(6.0, -6.3), L["band"], 1.6, true)
			draw_line(c + Vector2(-2.5, -9.5), c + Vector2(2.0, -9.9), hat.lightened(0.25), 1.0, true)
	elif L.has("cap"):
		var cap: Color = L["cap"]
		var dome := PackedVector2Array()
		for i in 11:
			var a := PI + PI * i / 10.0
			dome.append(c + Vector2(-0.3, -2.8) + Vector2(cos(a) * 6.6, sin(a) * 5.0))
		_poly(dome, cap)
		_poly(PackedVector2Array([c + Vector2(4.0, -3.4), c + Vector2(11.0, -2.8), c + Vector2(10.5, -1.6), c + Vector2(4.0, -2.0)]), cap.darkened(0.15))   # visera
		if not _o:
			draw_circle(c + Vector2(-0.3, -7.6), 0.9, cap.darkened(0.25))
			draw_arc(c + Vector2(-0.5, -3.5), 3.0, PI + 0.4, TAU - 0.4, 8, Color(1, 1, 1, 0.7), 1.0, true)   # logo
	elif L.has("helmet"):
		var hm: Color = L["helmet"]
		var dome := PackedVector2Array()
		for i in 13:
			var a := PI + PI * i / 12.0
			dome.append(c + Vector2(0.3, -1.5) + Vector2(cos(a) * 7.4, sin(a) * 6.6))
		_poly(dome, hm)
		if not _o:
			draw_line(c + Vector2(-7.0, -1.4), c + Vector2(8.0, -1.4), hm.darkened(0.3), 1.6, true)
			draw_circle(c + Vector2(-2.0, -5.0), 1.2, hm.lightened(0.15))
			draw_line(c + Vector2(-3.0, -1.0), c + Vector2(-2.0, 4.5), hm.darkened(0.45), 0.8, true)   # correa
