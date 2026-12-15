extends Node
## Pooled Phase 1 SFX player autoload (INV-5).
## Loads free CC0 audio clips from res://assets/audio/<name>.(ogg|wav|mp3)
## using ResourceLoader.exists() + load() and plays them across a 6-player pool.

const AUDIO_DIR := "res://assets/audio/"
const EXTENSIONS: Array[String] = [".ogg", ".wav", ".mp3"]
const POOL_SIZE := 6

var _players: Array[AudioStreamPlayer] = []
var _next_index: int = 0
var _stream_cache: Dictionary = {}

## Diagnostics for headless tests.
var last_played: String = ""
var play_count: int = 0


func _ready() -> void:
	for i in range(POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.name = "SfxVoice%d" % i
		add_child(player)
		_players.append(player)


func _exit_tree() -> void:
	for p in _players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	_players.clear()
	_stream_cache.clear()


## Resolves the resource path for a named SFX clip, or "" if not found.
func resolve_path(sfx_name: String) -> String:
	if sfx_name.is_empty():
		return ""
	for ext in EXTENSIONS:
		var path := AUDIO_DIR + sfx_name + ext
		if ResourceLoader.exists(path):
			return path
	return ""


## Returns true if an audio clip exists for sfx_name.
func has_sfx(sfx_name: String) -> bool:
	return not resolve_path(sfx_name).is_empty()


## Plays a named SFX clip on the next available pool voice. Returns true if played.
func play(sfx_name: String, volume_db: float = -4.0) -> bool:
	var stream := _get_stream(sfx_name)
	if stream == null or _players.is_empty():
		return false
	var chosen: AudioStreamPlayer = null
	for i in range(_players.size()):
		var idx := (_next_index + i) % _players.size()
		if not _players[idx].playing:
			chosen = _players[idx]
			_next_index = (idx + 1) % _players.size()
			break
	if chosen == null:
		chosen = _players[_next_index]
		_next_index = (_next_index + 1) % _players.size()
	chosen.stream = stream
	chosen.volume_db = volume_db
	if DisplayServer.get_name() != "headless":
		chosen.play()
	last_played = sfx_name
	play_count += 1
	return true


func _get_stream(sfx_name: String) -> AudioStream:
	if sfx_name.is_empty():
		return null
	if _stream_cache.has(sfx_name):
		return _stream_cache[sfx_name] as AudioStream
	var path := resolve_path(sfx_name)
	if path.is_empty():
		push_warning("SfxPlayer: missing audio clip '%s'" % sfx_name)
		_stream_cache[sfx_name] = null
		return null
	var res := load(path) as AudioStream
	if res == null:
		push_warning("SfxPlayer: failed to load audio clip '%s' at '%s'" % [sfx_name, path])
	_stream_cache[sfx_name] = res
	return res
