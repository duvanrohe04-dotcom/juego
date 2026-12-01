extends ParallaxBackground
## Fondo pintado en capas (arte CC0 de Glitch, set "Fasena Preserve") con movimiento:
## nubes que avanzan, árboles y arbustos mecidos por el viento (shader), aves, niebla y rayos de luz.

const DIR := "res://assets/bg/fasena/"
const SCALE := 0.36   # el arte original mide ~1000 px de alto; la pantalla 360

const WIND_SHADER := """
shader_type canvas_item;
uniform float strength = 0.0015;
uniform float speed = 1.4;
void fragment() {
	// La parte de arriba (copas) se mece más que la base
	float sway = sin(TIME * speed + UV.x * 60.0 + UV.y * 6.0) * strength * pow(1.0 - UV.y, 1.5);
	COLOR = texture(TEXTURE, UV + vec2(sway, 0.0));
}
"""

const Ambient := preload("res://scripts/jungle_bg.gd")

# [archivo, motion_scale, viento, desplazamiento automático px/s]
const LAYERS := [
	["gradient.png", 0.0, 0.0, 0.0],
	["sky.png", 0.04, 0.0, -4.0],
	["far.png", 0.12, 0.0006, 0.0],
	["mid.png", 0.22, 0.0010, 0.0],
	["trees.png", 0.4, 0.0016, 0.0],
	["bushes.png", 0.6, 0.0022, 0.0],
]

var drifting: Array = []   # capas con desplazamiento automático

func _ready() -> void:
	var wind := Shader.new()
	wind.code = WIND_SHADER
	for i in LAYERS.size():
		var def: Array = LAYERS[i]
		var tex: Texture2D = load(DIR + def[0])
		var layer := ParallaxLayer.new()
		layer.motion_scale = Vector2(def[1], 1.0)
		var w := tex.get_width() * SCALE
		layer.motion_mirroring = Vector2(roundf(w), 0)
		add_child(layer)
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = false
		spr.scale = Vector2(SCALE, SCALE)
		spr.position = Vector2(0, 360.0 - tex.get_height() * SCALE)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if def[2] > 0.0:
			var mat := ShaderMaterial.new()
			mat.shader = wind
			mat.set_shader_parameter("strength", def[2])
			mat.set_shader_parameter("speed", 1.1 + i * 0.15)
			spr.material = mat
		layer.add_child(spr)
		if def[3] != 0.0:
			drifting.append([layer, def[3]])
		# Capas ambientales intercaladas: aves tras el cielo, niebla y rayos entre los árboles
		if def[0] == "sky.png":
			_ambient("birds", 0.08, 640)
		elif def[0] == "mid.png":
			_ambient("mist", 0.3, 800)
		elif def[0] == "trees.png":
			_ambient("rays", 0.5, 640)

func _ambient(kind: String, motion: float, mirror: int) -> void:
	var layer := ParallaxLayer.new()
	layer.motion_scale = Vector2(motion, 1.0)
	layer.motion_mirroring = Vector2(mirror, 0)
	add_child(layer)
	var art := Ambient.new()
	art.kind = kind
	layer.add_child(art)

func _process(delta: float) -> void:
	for d in drifting:
		var layer: ParallaxLayer = d[0]
		layer.motion_offset.x += d[1] * delta
