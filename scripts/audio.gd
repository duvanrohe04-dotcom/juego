extends Node
## Autoload "Audio": música con fundido entre pistas y efectos de sonido (con variación de tono).

const MUSIC := {
	"menu": "res://assets/audio/music/menu.ogg",
	"easy": "res://assets/audio/music/level_easy.mp3",
	"hard": "res://assets/audio/music/level_hard.mp3",
}
const SFX_DIR := "res://assets/audio/sfx/"

var music: AudioStreamPlayer
var track := ""
var players: Array[AudioStreamPlayer] = []
var cache := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music = AudioStreamPlayer.new()
	add_child(music)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	apply_volumes()

func apply_volumes() -> void:
	music.volume_db = _db(Game.setting("music") * 0.8)
	for p in players:
		p.volume_db = _db(Game.setting("sfx"))

func _db(v: float) -> float:
	return linear_to_db(maxf(v, 0.0001))

func play_music(name: String) -> void:
	if name == track or not MUSIC.has(name):
		return
	track = name
	var stream: AudioStream = load(MUSIC[name])
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	var target := _db(Game.setting("music") * 0.8)
	var tw := create_tween()
	if music.playing:
		tw.tween_property(music, "volume_db", -40.0, 0.4)
	tw.tween_callback(func() -> void:
		music.stream = stream
		music.volume_db = -40.0
		music.play())
	tw.tween_property(music, "volume_db", target, 0.8)

func sfx(name: String, pitch_var: float = 0.06) -> void:
	if Game.setting("sfx") <= 0.01:
		return
	if not cache.has(name):
		var path := SFX_DIR + name + ".wav"
		if not ResourceLoader.exists(path):
			return
		cache[name] = load(path)
	for p in players:
		if not p.playing:
			p.stream = cache[name]
			p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
			p.play()
			return
