extends CanvasLayer
## Autoload "Fader": fundido a negro entre escenas.

var rect: ColorRect
var busy := false

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	rect = ColorRect.new()
	rect.color = Color(0.02, 0.05, 0.03)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.modulate.a = 0.0
	add_child(rect)

func go(path: String) -> void:
	if busy:
		return
	busy = true
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(rect, "modulate:a", 1.0, 0.35)
	await tw.finished
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	var tw2 := create_tween()
	tw2.tween_property(rect, "modulate:a", 0.0, 0.45)
	await tw2.finished
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false

func reload() -> void:
	go(get_tree().current_scene.scene_file_path)
