extends Node
## Autoload "Game": perfiles de jugador (login local), progreso, récords y ajustes.
## Se guarda en user://raices_save.json (carpeta de datos del usuario de Godot).

const SAVE_PATH := "user://raices_save.json"
const LEVEL_COUNT := 5
const CHARACTERS: Array[String] = ["tomas", "luna", "mateo", "sara"]
const NAMES := {"tomas": "Tomás", "luna": "Luna", "mateo": "Mateo", "sara": "Sara"}

var data := {"profiles": {}, "last": "", "settings": {"music": 0.7, "sfx": 0.9}}
var current := ""
var level_index := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_data()
	# Opciones de prueba por línea de comandos (después de "--"): --test-profile y --level=N
	for arg in OS.get_cmdline_user_args():
		if arg == "--test-profile":
			if not has_profile("Prueba"):
				create_profile("Prueba", "luna")
			login("Prueba")
		elif arg.begins_with("--level="):
			level_index = clampi(int(arg.trim_prefix("--level=")) - 1, 0, LEVEL_COUNT - 1)

# --- Archivo ---

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for k in parsed:
			data[k] = parsed[k]
	if not data.has("settings"):
		data["settings"] = {"music": 0.7, "sfx": 0.9}

func save_data() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))

# --- Perfiles ---

func profile_names() -> Array:
	var names: Array = (data["profiles"] as Dictionary).keys()
	names.sort()
	return names

func has_profile(name: String) -> bool:
	return (data["profiles"] as Dictionary).has(name)

func create_profile(name: String, character: String) -> String:
	var n := name.strip_edges()
	if n.length() < 2:
		return "El nombre debe tener al menos 2 letras."
	if n.length() > 14:
		return "El nombre puede tener máximo 14 letras."
	if has_profile(n):
		return "Ya existe un jugador con ese nombre."
	data["profiles"][n] = {
		"character": character, "created": Time.get_date_string_from_system(),
		"unlocked": 1, "levels": {}, "guayabas": 0, "gems": 0, "plays": 0,
		"wins": 0, "deaths": 0, "enemies": 0, "playtime": 0.0,
	}
	save_data()
	return ""

func delete_profile(name: String) -> void:
	(data["profiles"] as Dictionary).erase(name)
	if data["last"] == name:
		data["last"] = ""
	save_data()

func login(name: String) -> void:
	current = name
	data["last"] = name
	save_data()

func logout() -> void:
	current = ""

func profile() -> Dictionary:
	return (data["profiles"] as Dictionary).get(current, {})

func get_profile(name: String) -> Dictionary:
	return (data["profiles"] as Dictionary).get(name, {})

func character() -> String:
	var c: String = profile().get("character", "tomas")
	return c if c in CHARACTERS else "tomas"

func set_character(c: String) -> void:
	if current != "":
		data["profiles"][current]["character"] = c
		save_data()

func unlocked() -> int:
	return int(profile().get("unlocked", 1))

func level_record(i: int) -> Dictionary:
	return (profile().get("levels", {}) as Dictionary).get(str(i), {})

func total_stars(p: Dictionary = {}) -> int:
	var prof := p if not p.is_empty() else profile()
	var t := 0
	for k in (prof.get("levels", {}) as Dictionary):
		t += int(prof["levels"][k].get("stars", 0))
	return t

func add_stat(key: String, amount: float = 1.0) -> void:
	if current == "":
		return
	var p: Dictionary = data["profiles"][current]
	p[key] = float(p.get(key, 0)) + amount

func record_result(level: int, completed: bool, stars: int, time: float, guayabas: int, gems: int) -> void:
	if current == "":
		return
	var p: Dictionary = data["profiles"][current]
	p["plays"] = int(p.get("plays", 0)) + 1
	p["guayabas"] = int(p.get("guayabas", 0)) + guayabas
	p["gems"] = int(p.get("gems", 0)) + gems
	p["playtime"] = float(p.get("playtime", 0.0)) + time
	if completed:
		p["wins"] = int(p.get("wins", 0)) + 1
		var levels: Dictionary = p.get("levels", {})
		var rec: Dictionary = levels.get(str(level), {})
		rec["stars"] = maxi(int(rec.get("stars", 0)), stars)
		rec["best"] = minf(float(rec.get("best", 99999.0)), time)
		rec["guayabas"] = maxi(int(rec.get("guayabas", 0)), guayabas)
		rec["gems"] = maxi(int(rec.get("gems", 0)), gems)
		levels[str(level)] = rec
		p["levels"] = levels
		p["unlocked"] = clampi(maxi(int(p.get("unlocked", 1)), level + 2), 1, LEVEL_COUNT)
	save_data()

# --- Ajustes ---

func setting(key: String) -> float:
	return float((data["settings"] as Dictionary).get(key, 0.8))

func set_setting(key: String, value: float) -> void:
	data["settings"][key] = value
	save_data()
