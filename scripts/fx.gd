extends RefCounted
## Efectos de partículas reutilizables (explosiones cortas que se liberan solas).

static func burst(parent: Node, pos: Vector2, color: Color, amount: int = 14, speed: float = 70.0, size_max: float = 3.0, gravity: float = 120.0) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = amount
	p.lifetime = 0.6
	p.position = pos
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, gravity)
	p.damping_min = 20.0
	p.damping_max = 40.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = size_max
	var ramp := Gradient.new()
	ramp.set_color(0, color)
	ramp.set_color(1, Color(color, 0.0))
	p.color_ramp = ramp
	p.z_index = 6
	p.emitting = true
	parent.add_child(p)
	parent.get_tree().create_timer(1.0, false).timeout.connect(p.queue_free)

## Anillo que se expande (para recoger objetos, checkpoints y aterrizajes fuertes)
static func ring(parent: Node, pos: Vector2, color: Color, radius: float = 14.0) -> void:
	var n := Node2D.new()
	n.position = pos
	n.z_index = 6
	parent.add_child(n)
	var state := {"t": 0.0}
	n.draw.connect(func() -> void:
		var t: float = state["t"]
		n.draw_arc(Vector2.ZERO, 2.0 + radius * t, 0.0, TAU, 24, Color(color, 1.0 - t), 2.0 * (1.0 - t) + 0.5, true))
	var tw := n.create_tween()
	tw.tween_method(func(v: float) -> void:
		state["t"] = v
		n.queue_redraw(), 0.0, 1.0, 0.35)
	tw.tween_callback(n.queue_free)

## Confeti de colores al completar el nivel
static func confetti(parent: Node, pos: Vector2) -> void:
	for c in [Color("ffcc33"), Color("ff5fa2"), Color("3fe0b5"), Color("3fa6e0"), Color("9b5de5")]:
		burst(parent, pos, c, 10, 160.0, 3.0, 160.0)
