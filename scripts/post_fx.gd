extends CanvasLayer
## Filtro de pantalla sobre el mundo (debajo del HUD): más saturación, tono cálido,
## viñeta y destello de color (por ejemplo, rojo al recibir daño).

const SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float saturation = 1.18;
uniform float contrast = 1.06;
uniform vec3 tint = vec3(1.04, 1.0, 0.94);
uniform float vignette = 0.55;
uniform vec4 flash = vec4(1.0, 0.2, 0.2, 0.0);

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation);
	c = (c - 0.5) * contrast + 0.5;
	c *= tint;
	vec2 d = UV - 0.5;
	c *= 1.0 - dot(d, d) * vignette;
	c = mix(c, flash.rgb, flash.a);
	COLOR = vec4(c, 1.0);
}
"""

var mat: ShaderMaterial

func _ready() -> void:
	layer = 5
	var shader := Shader.new()
	shader.code = SHADER
	mat = ShaderMaterial.new()
	mat.shader = shader
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = mat
	add_child(rect)

func flash(color: Color, duration: float = 0.35) -> void:
	mat.set_shader_parameter("flash", Color(color, 0.45))
	var tw := create_tween()
	tw.tween_method(func(a: float) -> void: mat.set_shader_parameter("flash", Color(color, a)), 0.45, 0.0, duration)
