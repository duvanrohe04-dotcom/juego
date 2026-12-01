extends RefCounted
## Acciones de entrada compartidas por el título y el nivel.

static func setup() -> void:
	_add("move_left", [KEY_A, KEY_LEFT])
	_add("move_right", [KEY_D, KEY_RIGHT])
	_add("jump", [KEY_SPACE, KEY_W, KEY_UP])
	_add("switch_character", [KEY_C, KEY_TAB])
	_add("pause", [KEY_ESCAPE, KEY_P])

static func _add(action: String, keys: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for k in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event(action, e)
