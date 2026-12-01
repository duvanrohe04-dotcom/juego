extends Node2D
## Liana decorativa que se mece (cuelga desde la posición del nodo hacia abajo).

@export var length := 120.0

var time := 0.0
var seed_offset := 0.0

func _ready() -> void:
	seed_offset = position.x * 0.013

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var seg := 6.0
	var n := int(length / seg)
	var p := Vector2.ZERO
	var stem := Color("1f5e27")
	var leaf := Color("3f9a3a")
	for i in n:
		var k := float(i) / float(n)
		var ang := sin(time * 1.3 + seed_offset + k * 2.0) * 0.12 * k
		var q := p + Vector2(sin(ang), cos(ang)) * seg
		draw_line(p, q, stem, 2.0)
		if i % 2 == 1:
			var side := 1.0 if (i / 2) % 2 == 0 else -1.0
			draw_circle(q + Vector2(side * 3.0, 0), 2.0, leaf)
		p = q
	draw_circle(p, 2.5, Color("9b5de5"))
