extends Node

var streams: Dictionary = {}
var sfx_players: Array = []
var ambient_player: AudioStreamPlayer
var rain_overlay_player: AudioStreamPlayer
var nature_player: AudioStreamPlayer
var weather_player: AudioStreamPlayer

var muted: bool = false
var current_biome: int = -1
var rain_overlay_active: bool = false
var animal_timer: float = 4.5
var coin_streak: int = 0
var coin_streak_timer: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

const AUDIO_FILES: Array = [
	["amb_twilight", "res://audio/amb_twilight.wav", true],
	["amb_ice", "res://audio/amb_ice.wav", true],
	["amb_forge", "res://audio/amb_forge.wav", true],
	["amb_rain", "res://audio/amb_rain.wav", true],
	["animal_owl", "res://audio/animal_owl.wav", false],
	["animal_wolf", "res://audio/animal_wolf.wav", false],
	["animal_frog", "res://audio/animal_frog.wav", false],
	["animal_crow", "res://audio/animal_crow.wav", false],
	["animal_growl", "res://audio/animal_growl.wav", false],
	["boss_roar", "res://audio/boss_roar.wav", false],
	["thunder_close", "res://audio/thunder_close.wav", false],
	["thunder_far", "res://audio/thunder_far.wav", false],
	["rain_drop", "res://audio/rain_drop.wav", false],
	["sfx_guardian", "res://audio/sfx_guardian.wav", false],
	["sfx_archer", "res://audio/sfx_archer.wav", false],
	["sfx_mystic", "res://audio/sfx_mystic.wav", false],
	["sfx_ice", "res://audio/sfx_ice.wav", false],
	["sfx_shatter", "res://audio/sfx_shatter.wav", false],
	["sfx_crit", "res://audio/sfx_crit.wav", false],
	["sfx_meteor", "res://audio/sfx_meteor.wav", false],
	["sfx_overcharge", "res://audio/sfx_overcharge.wav", false],
	["sfx_coin", "res://audio/sfx_coin.wav", false],
	["sfx_build", "res://audio/sfx_build.wav", false],
	["sfx_upgrade", "res://audio/sfx_upgrade.wav", false],
	["sfx_base_hit", "res://audio/sfx_base_hit.wav", false],
	["sfx_ui_click", "res://audio/sfx_ui_click.wav", false]
]


func _ready() -> void:
	rng.randomize()

	ambient_player = AudioStreamPlayer.new()
	ambient_player.volume_db = -9.0
	add_child(ambient_player)

	rain_overlay_player = AudioStreamPlayer.new()
	rain_overlay_player.volume_db = -8.5
	add_child(rain_overlay_player)

	nature_player = AudioStreamPlayer.new()
	nature_player.volume_db = -7.5
	add_child(nature_player)

	weather_player = AudioStreamPlayer.new()
	weather_player.volume_db = -3.0
	add_child(weather_player)

	for i in range(14):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)

	for entry in AUDIO_FILES:
		var key: String = str(entry[0])
		var path: String = str(entry[1])
		var should_loop: bool = bool(entry[2])
		var st: AudioStreamWAV = _load_wav(path, should_loop)
		if st != null:
			streams[key] = st


func _process(delta: float) -> void:
	if coin_streak_timer > 0.0:
		coin_streak_timer = maxf(0.0, coin_streak_timer - delta)
		if coin_streak_timer <= 0.0:
			coin_streak = 0

	if muted or current_biome < 0:
		return

	# Sons de animais e atmosfera periódicos para cada cenário
	animal_timer -= delta
	if animal_timer <= 0.0:
		animal_timer = rng.randf_range(5.5, 11.5)
		_play_biome_wildlife()


func _play_biome_wildlife() -> void:
	if nature_player.playing:
		return
	var choices: Array = []
	if current_biome == 0:
		choices = ["animal_owl", "animal_wolf", "animal_owl", "animal_frog"]
	elif current_biome == 1:
		choices = ["animal_wolf", "animal_crow", "animal_wolf"]
	elif current_biome == 2:
		choices = ["animal_growl", "animal_crow", "thunder_far"]
	else:
		choices = ["animal_frog", "animal_wolf", "animal_owl", "animal_frog", "rain_drop"]

	if rain_overlay_active and current_biome != 3 and rng.randf() < 0.45:
		choices.append("animal_frog")

	if choices.is_empty():
		return
	var pick: String = str(choices[rng.randi() % choices.size()])
	if not streams.has(pick):
		return
	nature_player.stream = streams[pick]
	nature_player.pitch_scale = rng.randf_range(0.92, 1.08)
	nature_player.volume_db = rng.randf_range(-11.0, -6.5)
	nature_player.play()


func set_biome_ambient(biome_idx: int, rain_enabled: bool) -> void:
	var biome_changed: bool = (biome_idx != current_biome)
	current_biome = biome_idx
	rain_overlay_active = rain_enabled

	if muted:
		ambient_player.stop()
		rain_overlay_player.stop()
		return

	var amb_keys: Array = ["amb_twilight", "amb_ice", "amb_forge", "amb_rain"]
	var amb_key: String = str(amb_keys[clampi(biome_idx, 0, 3)])
	if streams.has(amb_key):
		if biome_changed or not ambient_player.playing:
			ambient_player.stream = streams[amb_key]
			ambient_player.volume_db = -7.5 if biome_idx == 3 else -9.5
			ambient_player.play()

	# Se chuva estiver ligada em um bioma que não é o Santuário da Tempestade, mistura o som de chuva!
	if rain_enabled and biome_idx != 3:
		if streams.has("amb_rain") and not rain_overlay_player.playing:
			rain_overlay_player.stream = streams["amb_rain"]
			rain_overlay_player.volume_db = -8.5
			rain_overlay_player.play()
	else:
		if rain_overlay_player.playing:
			rain_overlay_player.stop()


func set_muted(value: bool) -> void:
	muted = value
	if muted:
		ambient_player.stop()
		rain_overlay_player.stop()
		nature_player.stop()
		weather_player.stop()
		for p in sfx_players:
			p.stop()
	else:
		if current_biome >= 0:
			set_biome_ambient(current_biome, rain_overlay_active)


func play_sfx(key: String, vol_db: float = -4.0, pitch_jitter: float = 0.06, base_pitch: float = 1.0) -> void:
	if muted or not streams.has(key):
		return
	var player: AudioStreamPlayer = _get_free_sfx_player()
	player.stream = streams[key]
	player.volume_db = vol_db
	player.pitch_scale = maxf(0.5, base_pitch + rng.randf_range(-pitch_jitter, pitch_jitter))
	player.play()


func play_coin() -> void:
	if muted or not streams.has("sfx_coin"):
		return
	coin_streak = min(coin_streak + 1, 10)
	coin_streak_timer = 1.35
	var pitch: float = 0.96 + float(coin_streak) * 0.055
	play_sfx("sfx_coin", -7.5, 0.02, pitch)


func play_thunder(is_close: bool) -> void:
	if muted:
		return
	var key: String = "thunder_close" if is_close else "thunder_far"
	if not streams.has(key):
		return
	weather_player.stream = streams[key]
	weather_player.volume_db = -2.5 if is_close else -7.5
	weather_player.pitch_scale = rng.randf_range(0.88, 1.08)
	weather_player.play()


func _get_free_sfx_player() -> AudioStreamPlayer:
	for p in sfx_players:
		if not p.playing:
			return p
	return sfx_players[0]


func _load_wav(path: String, should_loop: bool) -> AudioStreamWAV:
	# Tenta recurso importado pelo Editor da Godot primeiro (compatível com export Android)
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is AudioStreamWAV:
			var wav_res: AudioStreamWAV = res.duplicate()
			if should_loop:
				wav_res.loop_mode = AudioStreamWAV.LOOP_FORWARD
				wav_res.loop_begin = 0
				wav_res.loop_end = int(wav_res.data.size() / 2)
			return wav_res

	# Fallback direto via leitura de arquivo PCM 16-bit WAV
	if not FileAccess.file_exists(path):
		return null
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var raw: PackedByteArray = f.get_buffer(f.get_length())
	f.close()
	if raw.size() < 44:
		return null

	var mix_rate: int = raw.decode_u32(24)
	var channels: int = raw.decode_u16(22)
	var data_offset: int = 12
	var data_size: int = 0
	while data_offset + 8 <= raw.size():
		var cid: String = raw.slice(data_offset, data_offset + 4).get_string_from_ascii()
		var csize: int = raw.decode_u32(data_offset + 4)
		if cid == "data":
			data_offset += 8
			data_size = min(csize, raw.size() - data_offset)
			break
		data_offset += 8 + csize

	if data_size <= 0:
		return null

	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = (channels == 2)
	wav.data = raw.slice(data_offset, data_offset + data_size)
	if should_loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(data_size / (2 * max(1, channels)))
	return wav
