extends Node2D

# ==============================================================================
# GUARDIAN RIFT TD - V4.0 (Terreno Texturizado, Sprites HD & HUD Medieval)
# ==============================================================================

const SaveManagerScript = preload("res://scripts/SaveManager.gd")
const SoundManagerScript = preload("res://scripts/SoundManager.gd")
const VisualArtScript = preload("res://scripts/VisualArt.gd")

const VIEW_W: float = 1280.0
const VIEW_H: float = 720.0

# Estados do Jogo
const STATE_MENU: int = 0
const STATE_FORGE: int = 1
const STATE_PLAYING: int = 2
const STATE_BLESSING: int = 3
const STATE_VICTORY: int = 4
const STATE_GAMEOVER: int = 5

# Botoes da Barra Superior
const BTN_GUARDIAN: Rect2 = Rect2(14, 10, 122, 56)
const BTN_ARCHER: Rect2 = Rect2(142, 10, 122, 56)
const BTN_MYSTIC: Rect2 = Rect2(270, 10, 122, 56)

const BTN_SPEED: Rect2 = Rect2(812, 12, 64, 52)
const BTN_PAUSE: Rect2 = Rect2(882, 12, 70, 52)
const BTN_RAIN: Rect2 = Rect2(958, 12, 78, 52)
const BTN_MUTE: Rect2 = Rect2(1042, 12, 58, 52)
const BTN_MENU_BACK: Rect2 = Rect2(1106, 12, 66, 52)
const BTN_WAVE_STATUS: Rect2 = Rect2(1178, 12, 88, 52)

# Botoes da Barra Inferior
const BTN_SPELL_METEOR: Rect2 = Rect2(16, 636, 196, 68)
const BTN_SPELL_OVERCHARGE: Rect2 = Rect2(222, 636, 206, 68)
const BTN_HERO_MOVE: Rect2 = Rect2(438, 636, 174, 68)
const BTN_CALL_EARLY: Rect2 = Rect2(1038, 636, 226, 68)

# Painel de Torre Selecionada
const PANEL_UPGRADE: Rect2 = Rect2(48, 96, 590, 326)
const BTN_CLOSE_UPGRADE: Rect2 = Rect2(586, 106, 40, 40)
const BTN_UPGRADE_MAIN: Rect2 = Rect2(70, 344, 210, 56)
const BTN_RELOCATE_TOWER: Rect2 = Rect2(292, 344, 168, 56)
const BTN_SELL_TOWER: Rect2 = Rect2(472, 344, 144, 56)
const BTN_SPEC_A: Rect2 = Rect2(70, 248, 266, 82)
const BTN_SPEC_B: Rect2 = Rect2(350, 248, 266, 82)

# Dados das Torres
const TOWER_DEFS: Dictionary = {
	"guardian": {
		"name": "Guardião",
		"cost": 70,
		"range": 135.0,
		"damage": 24.0,
		"rate": 1.05,
		"color": Color(0.32, 0.76, 1.0),
		"spec_a": ["Paladino Solar", "Aura solar que queima Orcs e cura Herói"],
		"spec_b": ["Colosso Sísmico", "Martelos pesados que atordoam Orcs"]
	},
	"archer": {
		"name": "Arqueiro",
		"cost": 90,
		"range": 215.0,
		"damage": 18.0,
		"rate": 0.52,
		"color": Color(0.35, 0.94, 0.55),
		"spec_a": ["Atirador de Elite", "Dano crítico massivo à distância"],
		"spec_b": ["Chuva de Flechas", "Dispara 3 flechas simultâneas"]
	},
	"mystic": {
		"name": "Místico",
		"cost": 110,
		"range": 175.0,
		"damage": 22.0,
		"rate": 0.85,
		"color": Color(0.84, 0.48, 1.0),
		"spec_a": ["Arquimago Glacial", "Congela grupos e ativa Estilhaçar!"],
		"spec_b": ["Tempestade Arcana", "Raios em cadeia contra Xamãs"]
	}
}

# Definicoes da Forja (8 Melhorias)
const FORGE_ITEMS: Array = [
	{"key": "start_gold", "name": "Tesouro Inicial", "desc": "+35 Ouro inicial por nível", "base_cost": 40},
	{"key": "tower_dmg", "name": "Lâminas Rúnicas", "desc": "+8% Dano de todas as torres", "base_cost": 50},
	{"key": "crit_chance", "name": "Olho de Águia", "desc": "+4% Chance de acerto crítico", "base_cost": 45},
	{"key": "base_lives", "name": "Muralha Antiga", "desc": "+3 Vidas máximas da Base", "base_cost": 45},
	{"key": "spell_cd", "name": "Foco Arcano", "desc": "-8% Recarga de Meteoro e Sobrecarga", "base_cost": 55},
	{"key": "tactical_eng", "name": "Engenharia Tática", "desc": "-1.5s Recarga ao mover torres", "base_cost": 45},
	{"key": "hero_vigor", "name": "Vigor do Guardião", "desc": "+60 HP, Escudo e +22 Golpe Sísmico", "base_cost": 55},
	{"key": "elem_mastery", "name": "Maestria Elemental", "desc": "+18% Dano dos combos Estilhaçar!", "base_cost": 60}
]

# 4 Mundos / Biomas
const WORLDS: Array = [
	{
		"name": "Ruínas do Crepúsculo",
		"subtitle": "Santuário antigo com floresta musgosa e cristais arcanos",
		"bg": Color(0.08, 0.12, 0.10),
		"road": Color(0.32, 0.29, 0.26),
		"road_border": Color(0.52, 0.48, 0.40),
		"cobble_a": Color(0.42, 0.39, 0.35),
		"cobble_b": Color(0.26, 0.24, 0.21),
		"accent": Color(0.38, 0.88, 0.56),
		"rain_default": false,
		"path": [
			Vector2(130, 410), Vector2(455, 410), Vector2(455, 225),
			Vector2(620, 225), Vector2(620, 465), Vector2(1070, 465),
			Vector2(1070, 325), Vector2(1180, 325)
		]
	},
	{
		"name": "Pico Glacial",
		"subtitle": "Desfiladeiro congelado ideal para combos de Gelo + Pesado",
		"bg": Color(0.08, 0.14, 0.20),
		"road": Color(0.28, 0.38, 0.48),
		"road_border": Color(0.62, 0.86, 1.0),
		"cobble_a": Color(0.44, 0.58, 0.70),
		"cobble_b": Color(0.22, 0.31, 0.40),
		"accent": Color(0.48, 0.90, 1.0),
		"rain_default": false,
		"path": [
			Vector2(130, 220), Vector2(420, 220), Vector2(420, 500),
			Vector2(760, 500), Vector2(760, 230), Vector2(1060, 230),
			Vector2(1060, 410), Vector2(1180, 410)
		]
	},
	{
		"name": "Forja Vulcânica",
		"subtitle": "Ponte de obsidiana onde Orcs Blindados marcham em peso",
		"bg": Color(0.14, 0.07, 0.06),
		"road": Color(0.26, 0.19, 0.18),
		"road_border": Color(0.96, 0.46, 0.20),
		"cobble_a": Color(0.38, 0.26, 0.24),
		"cobble_b": Color(0.18, 0.13, 0.12),
		"accent": Color(1.0, 0.58, 0.24),
		"rain_default": false,
		"path": [
			Vector2(130, 490), Vector2(340, 490), Vector2(340, 210),
			Vector2(640, 210), Vector2(640, 480), Vector2(930, 480),
			Vector2(930, 260), Vector2(1180, 260)
		]
	},
	{
		"name": "Santuário da Tempestade",
		"subtitle": "Templo sagrado sob chuva torrencial, raios e Bosses Orcs",
		"bg": Color(0.06, 0.10, 0.15),
		"road": Color(0.23, 0.28, 0.34),
		"road_border": Color(0.48, 0.68, 0.96),
		"cobble_a": Color(0.34, 0.41, 0.49),
		"cobble_b": Color(0.18, 0.22, 0.28),
		"accent": Color(0.58, 0.80, 1.0),
		"rain_default": true,
		"path": [
			Vector2(130, 340), Vector2(360, 340), Vector2(360, 185),
			Vector2(650, 185), Vector2(650, 505), Vector2(950, 505),
			Vector2(950, 340), Vector2(1180, 340)
		]
	}
]

var save_manager: Node
var sound_manager: Node
var art_textures: Dictionary = {}
var sfx_pool: Array = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var game_state: int = STATE_MENU
var selected_world: int = 0
var endless_mode: bool = false
var anim_clock: float = 0.0

# Dados visuais pre-calculados do mapa atual
var cobblestones: Array = []
var scenery_items: Array = []

# Recursos da Partida
var gold: int = 260
var base_lives: int = 20
var max_base_lives: int = 20
var current_wave: int = 0
var max_waves: int = 12
var wave_active: bool = false
var wave_spawn_queue: Array = []
var spawn_timer: float = 0.0
var wave_prep_timer: float = 5.0
var paused: bool = false
var speed_mult: int = 1
var rain_active: bool = false
var flash_message: String = ""
var flash_timer: float = 0.0

# Posicionamento Livre de Torres
var build_tower_type: String = ""
var preview_pos: Vector2 = Vector2(-1, -1)
var preview_active: bool = false
var preview_valid: bool = false

var selected_tower_idx: int = -1
var relocating_tower_idx: int = -1
var relocate_preview_pos: Vector2 = Vector2(-1, -1)
var relocate_preview_active: bool = false
var relocate_preview_valid: bool = false
var relocate_cooldown: float = 0.0

# Magias / Dano Extra
var meteor_targeting: bool = false
var meteor_cd: float = 0.0
var meteor_max_cd: float = 18.0
var overcharge_cd: float = 0.0
var overcharge_max_cd: float = 22.0
var overcharge_active_timer: float = 0.0

# Heroi / Defensor
var hero: Dictionary = {}
var hero_selected: bool = false

# Entidades e Efeitos Visuais
var towers: Array = []
var enemies: Array = []
var projectiles: Array = []
var particles: Array = []
var floating_texts: Array = []
var shockwaves: Array = []
var craters: Array = []
var rain_drops: Array = []
var lightning_alpha: float = 0.0
var lightning_timer: float = 7.0
var animal_sound_timer: float = 5.5
var screen_shake: float = 0.0

# Entrada Triunfal de Orcs & Mini-Chefes
var seen_orc_types: Dictionary = {}
var entrance_active: bool = false
var entrance_timer: float = 0.0
var entrance_duration: float = 3.2
var entrance_data: Dictionary = {}

# Bencaos Roguelike
var blessing_choices: Array = []
var active_blessings: Dictionary = {
	"frost_bite": 0,
	"war_gold": 0,
	"hero_fury": 0,
	"rapid_relocate": 0
}


func _ready() -> void:
	rng.randomize()
	var baker = VisualArtScript.new()
	art_textures = baker.build_all()

	save_manager = SaveManagerScript.new()
	add_child(save_manager)
	save_manager.load_data()

	sound_manager = SoundManagerScript.new()
	add_child(sound_manager)

	for i in range(10):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p)
		sfx_pool.append(p)

	for i in range(95):
		rain_drops.append({
			"pos": Vector2(rng.randf_range(0, VIEW_W), rng.randf_range(72, VIEW_H - 96)),
			"speed": rng.randf_range(460.0, 680.0),
			"len": rng.randf_range(12.0, 22.0)
		})

	apply_mute_state()


func apply_mute_state() -> void:
	var m: bool = save_manager.is_muted()
	AudioServer.set_bus_mute(0, m)
	if sound_manager != null and "muted" in sound_manager:
		sound_manager.muted = m


func play_sfx(key: String, pitch: float = 1.0) -> void:
	if save_manager.is_muted():
		return
	if sound_manager != null:
		if sound_manager.has_method("play_sfx"):
			sound_manager.call("play_sfx", key)
			return
		var streams_dict = sound_manager.get("streams")
		if typeof(streams_dict) == TYPE_DICTIONARY and streams_dict.has(key):
			var st = streams_dict[key]
			if st != null:
				for p in sfx_pool:
					if not p.playing:
						p.stream = st
						p.pitch_scale = pitch
						p.play()
						return


func set_hint(msg: String, duration: float = 3.0) -> void:
	flash_message = msg
	flash_timer = duration


func get_relocate_max_cd() -> float:
	var lvl: int = save_manager.get_forge_level("tactical_eng")
	var bless: int = int(active_blessings.get("rapid_relocate", 0))
	return max(2.0, 10.0 - float(lvl) * 1.5 - float(bless) * 2.0)


func build_world_visuals(world_idx: int) -> void:
	cobblestones.clear()
	scenery_items.clear()
	var w: Dictionary = WORLDS[world_idx]
	var path: Array = w["path"]

	var local_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	local_rng.seed = 900 + world_idx * 131

	for i in range(path.size() - 1):
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		var seg: Vector2 = b - a
		var seg_len: float = seg.length()
		var dir: Vector2 = seg.normalized()
		var perp: Vector2 = Vector2(-dir.y, dir.x)
		var steps: int = max(1, int(seg_len / 18.0))
		for s in range(steps):
			var base_p: Vector2 = a + dir * (float(s) * 18.0 + 9.0)
			for lane in [-11.0, 0.0, 11.0]:
				var jitter: Vector2 = dir * local_rng.randf_range(-3.0, 3.0) + perp * (lane + local_rng.randf_range(-2.5, 2.5))
				cobblestones.append({
					"pos": base_p + jitter,
					"rx": local_rng.randf_range(5.5, 8.0),
					"ry": local_rng.randf_range(4.0, 5.5),
					"alt": local_rng.randf() > 0.45
				})

	for k in range(28):
		var cand: Vector2 = Vector2(local_rng.randf_range(64.0, VIEW_W - 64.0), local_rng.randf_range(108.0, 586.0))
		var road_pt: Vector2 = closest_point_on_road(cand)
		if cand.distance_to(road_pt) < 58.0:
			continue
		if cand.distance_to(path[0]) < 74.0 or cand.distance_to(path[path.size() - 1]) < 74.0:
			continue
		var too_close: bool = false
		for existing in scenery_items:
			if cand.distance_to(existing["pos"]) < 62.0:
				too_close = true
				break
		if too_close:
			continue
		scenery_items.append({
			"pos": cand,
			"scale": local_rng.randf_range(0.78, 1.15)
		})


func start_match(world_idx: int) -> void:
	selected_world = clampi(world_idx, 0, WORLDS.size() - 1)
	build_world_visuals(selected_world)
	var w: Dictionary = WORLDS[selected_world]
	endless_mode = false
	paused = false
	speed_mult = 1
	rain_active = bool(w["rain_default"])

	var gold_lvl: int = save_manager.get_forge_level("start_gold")
	var lives_lvl: int = save_manager.get_forge_level("base_lives")
	var cd_lvl: int = save_manager.get_forge_level("spell_cd")
	var vigor_lvl: int = save_manager.get_forge_level("hero_vigor")

	gold = 260 + gold_lvl * 35
	max_base_lives = 20 + lives_lvl * 3
	base_lives = max_base_lives
	current_wave = 0
	wave_active = false
	wave_spawn_queue.clear()
	wave_prep_timer = 4.0

	meteor_max_cd = max(8.0, 18.0 * (1.0 - 0.08 * float(cd_lvl)))
	overcharge_max_cd = max(10.0, 22.0 * (1.0 - 0.08 * float(cd_lvl)))
	meteor_cd = 0.0
	overcharge_cd = 0.0
	overcharge_active_timer = 0.0

	clear_selections()

	towers.clear()
	enemies.clear()
	projectiles.clear()
	particles.clear()
	floating_texts.clear()
	shockwaves.clear()
	craters.clear()
	seen_orc_types.clear()
	entrance_active = false
	entrance_timer = 0.0

	for k in active_blessings.keys():
		active_blessings[k] = 0

	var path: Array = w["path"]
	var spawn_hero_pos: Vector2 = path[min(2, path.size() - 1)]
	var max_hp: float = 320.0 + float(vigor_lvl) * 60.0
	hero = {
		"pos": spawn_hero_pos,
		"target_pos": spawn_hero_pos,
		"facing": 1.0,
		"moving": false,
		"hp": max_hp,
		"max_hp": max_hp,
		"speed": 155.0,
		"damage": 26.0 + float(vigor_lvl) * 6.0,
		"attack_cd": 0.0,
		"still_timer": 0.0,
		"shield_active": false,
		"stun_timer": 0.0,
		"respawn_timer": 0.0
	}

	game_state = STATE_PLAYING
	set_hint("Posicionamento livre! Escolha uma torre e toque no terreno.", 4.5)
	if sound_manager != null and sound_manager.has_method("set_biome"):
		sound_manager.call("set_biome", selected_world)


func _to_virtual_pos(raw_pos: Vector2) -> Vector2:
	var inv: Transform2D = get_viewport().get_canvas_transform().affine_inverse()
	return inv * raw_pos


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			handle_tap(_to_virtual_pos(event.position))
	elif event is InputEventMouseButton:
		if event.device == -1:
			return
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			handle_tap(_to_virtual_pos(event.position))


func handle_tap(pos: Vector2) -> void:
	if game_state == STATE_MENU:
		handle_menu_tap(pos)
		return
	elif game_state == STATE_FORGE:
		handle_forge_tap(pos)
		return
	elif game_state == STATE_BLESSING:
		handle_blessing_tap(pos)
		return
	elif game_state == STATE_VICTORY or game_state == STATE_GAMEOVER:
		handle_end_tap(pos)
		return

	if entrance_active:
		entrance_active = false
		entrance_timer = 0.0
		set_hint("Combate retomado! Prepare suas defesas.", 2.0)
		return

	if BTN_GUARDIAN.has_point(pos):
		toggle_build_tower("guardian")
		return
	if BTN_ARCHER.has_point(pos):
		toggle_build_tower("archer")
		return
	if BTN_MYSTIC.has_point(pos):
		toggle_build_tower("mystic")
		return
	if BTN_SPEED.has_point(pos):
		speed_mult = 1 if speed_mult >= 3 else speed_mult + 1
		play_sfx("sfx_archer", 1.2)
		return
	if BTN_PAUSE.has_point(pos):
		paused = not paused
		return
	if BTN_RAIN.has_point(pos):
		rain_active = not rain_active
		if rain_active:
			play_sfx("rain_drop")
		return
	if BTN_MUTE.has_point(pos):
		save_manager.set_muted(not save_manager.is_muted())
		apply_mute_state()
		return
	if BTN_MENU_BACK.has_point(pos):
		game_state = STATE_MENU
		return

	if BTN_SPELL_METEOR.has_point(pos):
		if meteor_cd <= 0.0:
			clear_selections()
			meteor_targeting = true
			set_hint("DANO EXTRA ATIVO: Toque na estrada para lançar METEORO ARCANO!", 3.5)
		else:
			set_hint("Meteoro Arcano recarregando (%.1fs)" % meteor_cd, 2.0)
		return

	if BTN_SPELL_OVERCHARGE.has_point(pos):
		if overcharge_cd <= 0.0:
			trigger_overcharge()
		else:
			set_hint("Sobrecarga recarregando (%.1fs)" % overcharge_cd, 2.0)
		return

	if BTN_HERO_MOVE.has_point(pos):
		if hero["respawn_timer"] > 0.0:
			set_hint("Herói se recuperando (%.1fs)..." % hero["respawn_timer"], 2.0)
			return
		clear_selections()
		hero_selected = true
		set_hint("Herói selecionado! Toque no caminho para mover + Golpe Sísmico.", 3.5)
		return

	if BTN_CALL_EARLY.has_point(pos):
		if not wave_active and current_wave < (999 if endless_mode else max_waves):
			var bonus: int = 25 + current_wave * 4
			gold += bonus
			add_floating_text(BTN_CALL_EARLY.get_center() + Vector2(0, -24), "+G$%d Bônus!" % bonus, Color(1.0, 0.88, 0.25))
			start_next_wave()
		return

	if selected_tower_idx >= 0 and selected_tower_idx < towers.size():
		if PANEL_UPGRADE.has_point(pos):
			handle_tower_panel_tap(pos)
			return
		else:
			selected_tower_idx = -1

	if pos.y >= 72.0 and pos.y <= 624.0:
		handle_arena_tap(pos)


func clear_selections() -> void:
	build_tower_type = ""
	preview_active = false
	preview_valid = false
	selected_tower_idx = -1
	relocating_tower_idx = -1
	relocate_preview_active = false
	relocate_preview_valid = false
	meteor_targeting = false
	hero_selected = false


func toggle_build_tower(t_type: String) -> void:
	if build_tower_type == t_type:
		clear_selections()
		set_hint("Construção cancelada.", 1.5)
		return
	clear_selections()
	build_tower_type = t_type
	var tname: String = TOWER_DEFS[t_type]["name"]
	set_hint("%s: toque em qualquer espaço livre do mapa para pré-visualizar." % tname, 3.5)


func is_valid_tower_location(pos: Vector2, ignore_tower_idx: int = -1) -> bool:
	if pos.x < 42.0 or pos.x > VIEW_W - 42.0 or pos.y < 104.0 or pos.y > 592.0:
		return false
	var road_pt: Vector2 = closest_point_on_road(pos)
	if pos.distance_to(road_pt) < 48.0:
		return false
	var path: Array = WORLDS[selected_world]["path"]
	if pos.distance_to(path[0]) < 56.0 or pos.distance_to(path[path.size() - 1]) < 56.0:
		return false
	for i in range(towers.size()):
		if i == ignore_tower_idx:
			continue
		if pos.distance_to(towers[i]["pos"]) < 46.0:
			return false
	return true


func handle_arena_tap(pos: Vector2) -> void:
	if meteor_targeting:
		cast_meteor_at(pos)
		meteor_targeting = false
		return

	if hero["respawn_timer"] <= 0.0 and pos.distance_to(hero["pos"]) <= 34.0 and relocating_tower_idx == -1:
		clear_selections()
		hero_selected = true
		play_sfx("sfx_guardian", 1.25)
		set_hint("Defensor selecionado! Toque no caminho para avançar.", 3.0)
		return

	if hero_selected:
		var road_pt: Vector2 = closest_point_on_road(pos)
		if pos.distance_to(road_pt) <= 95.0:
			hero["target_pos"] = road_pt
			hero["facing"] = 1.0 if road_pt.x >= hero["pos"].x else -1.0
			hero["moving"] = true
			hero_selected = false
			spawn_shockwave(road_pt, 36.0, Color(0.35, 0.9, 1.0), 0.35)
			set_hint("Defensor movendo! Preparando Golpe Sísmico na chegada.", 2.5)
		else:
			hero_selected = false
			set_hint("Movimento do Herói cancelado (toque próximo à estrada).", 2.0)
		return

	if relocating_tower_idx >= 0 and relocating_tower_idx < towers.size():
		if relocate_preview_active and relocate_preview_valid and pos.distance_to(relocate_preview_pos) <= 44.0:
			var old_pos: Vector2 = towers[relocating_tower_idx]["pos"]
			towers[relocating_tower_idx]["pos"] = relocate_preview_pos
			relocate_cooldown = get_relocate_max_cd()
			spawn_shockwave(old_pos, 48.0, Color(0.4, 0.85, 1.0), 0.4)
			spawn_shockwave(relocate_preview_pos, 58.0, Color(0.3, 1.0, 0.65), 0.45)
			add_floating_text(relocate_preview_pos + Vector2(0, -24), "REPOSICIONADA!", Color(0.35, 1.0, 0.7))
			play_sfx("sfx_mystic", 1.2)
			relocating_tower_idx = -1
			relocate_preview_active = false
		else:
			relocate_preview_pos = pos
			relocate_preview_active = true
			relocate_preview_valid = is_valid_tower_location(pos, relocating_tower_idx)
			if relocate_preview_valid:
				set_hint("Posição livre! Toque novamente no mesmo ponto para mover a torre.", 3.5)
			else:
				set_hint("Bloqueado pela estrada ou outra torre! Toque em área livre.", 2.5)
		return

	if build_tower_type != "":
		if preview_active and preview_valid and pos.distance_to(preview_pos) <= 44.0:
			try_build_tower_at(build_tower_type, preview_pos)
		else:
			preview_pos = pos
			preview_active = true
			preview_valid = is_valid_tower_location(pos)
			if preview_valid:
				var cost: int = int(TOWER_DEFS[build_tower_type]["cost"])
				set_hint("Local livre (G$%d)! Toque novamente aqui para confirmar." % cost, 3.8)
			else:
				set_hint("Muito perto da estrada ou de outra torre! Escolha outro ponto.", 2.5)
		return

	for i in range(towers.size()):
		if pos.distance_to(towers[i]["pos"]) <= 34.0:
			clear_selections()
			selected_tower_idx = i
			return


func handle_tower_panel_tap(pos: Vector2) -> void:
	if BTN_CLOSE_UPGRADE.has_point(pos):
		selected_tower_idx = -1
		return

	var t: Dictionary = towers[selected_tower_idx]
	var lvl: int = int(t["level"])

	if BTN_RELOCATE_TOWER.has_point(pos):
		if relocate_cooldown <= 0.0:
			var idx: int = selected_tower_idx
			clear_selections()
			relocating_tower_idx = idx
			set_hint("Toque em qualquer ponto livre do mapa para mover a torre!", 4.0)
		else:
			set_hint("Mover torre em recarga (%.1fs)." % relocate_cooldown, 2.0)
		return

	if BTN_SELL_TOWER.has_point(pos):
		var refund: int = int(round(float(t["invested"]) * 0.75))
		gold += refund
		add_floating_text(t["pos"] + Vector2(0, -20), "+G$%d" % refund, Color(1.0, 0.85, 0.3))
		towers.remove_at(selected_tower_idx)
		selected_tower_idx = -1
		return

	if lvl == 1 and BTN_UPGRADE_MAIN.has_point(pos):
		var up_cost: int = get_upgrade_cost(t)
		if gold >= up_cost:
			gold -= up_cost
			t["invested"] = int(t["invested"]) + up_cost
			t["level"] = 2
			t["damage"] = float(t["damage"]) * 1.48
			t["range"] = float(t["range"]) * 1.12
			spawn_shockwave(t["pos"], 56.0, Color(0.35, 1.0, 0.55), 0.45)
			add_floating_text(t["pos"] + Vector2(0, -26), "NÍVEL 2!", Color(0.4, 1.0, 0.6))
			play_sfx("sfx_guardian", 1.3)
		else:
			set_hint("Ouro insuficiente (precisa G$%d)." % up_cost, 2.0)
		return

	if lvl == 2:
		var spec_cost: int = get_upgrade_cost(t)
		if BTN_SPEC_A.has_point(pos):
			apply_tower_specialization(t, "A", spec_cost)
			return
		if BTN_SPEC_B.has_point(pos):
			apply_tower_specialization(t, "B", spec_cost)
			return


func apply_tower_specialization(t: Dictionary, branch: String, cost: int) -> void:
	if gold < cost:
		set_hint("Ouro insuficiente para Especialização (G$%d)." % cost, 2.0)
		return
	gold -= cost
	t["invested"] = int(t["invested"]) + cost
	t["level"] = 3
	t["spec"] = branch
	t["damage"] = float(t["damage"]) * 1.65
	t["range"] = float(t["range"]) * 1.15
	var def: Dictionary = TOWER_DEFS[t["type"]]
	var spec_title: String = def["spec_a"][0] if branch == "A" else def["spec_b"][0]
	spawn_shockwave(t["pos"], 76.0, Color(1.0, 0.85, 0.25), 0.55)
	add_floating_text(t["pos"] + Vector2(0, -30), spec_title.to_upper() + "!", Color(1.0, 0.88, 0.3))
	play_sfx("sfx_crit", 1.15)


func get_upgrade_cost(t: Dictionary) -> int:
	var base_c: int = int(TOWER_DEFS[t["type"]]["cost"])
	return int(round(float(base_c) * (0.85 if int(t["level"]) == 1 else 1.35)))


func try_build_tower_at(t_type: String, p_pos: Vector2) -> void:
	var def: Dictionary = TOWER_DEFS[t_type]
	var cost: int = int(def["cost"])
	if gold < cost:
		set_hint("Ouro insuficiente para %s (G$%d)." % [def["name"], cost], 2.2)
		return
	gold -= cost
	var dmg_mult: float = 1.0 + 0.08 * float(save_manager.get_forge_level("tower_dmg"))
	towers.append({
		"type": t_type,
		"pos": p_pos,
		"aim_angle": 0.0,
		"level": 1,
		"spec": "",
		"damage": float(def["damage"]) * dmg_mult,
		"range": float(def["range"]),
		"rate": float(def["rate"]),
		"cd": 0.0,
		"disrupt_timer": 0.0,
		"invested": cost
	})
	for s_idx in range(scenery_items.size() - 1, -1, -1):
		if scenery_items[s_idx]["pos"].distance_to(p_pos) < 38.0:
			scenery_items.remove_at(s_idx)

	spawn_shockwave(p_pos, 48.0, def["color"], 0.4)
	play_sfx("sfx_" + t_type, 1.0)
	clear_selections()
	set_hint("%s construído! Toque nele para Evoluir ou MOVER." % def["name"], 3.0)


func closest_point_on_road(pos: Vector2) -> Vector2:
	var path: Array = WORLDS[selected_world]["path"]
	var best_pt: Vector2 = path[0]
	var best_dist: float = 999999.0
	for i in range(path.size() - 1):
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		var ab: Vector2 = b - a
		var len_sq: float = ab.length_squared()
		var t_proj: float = 0.0 if len_sq <= 0.001 else clampf((pos - a).dot(ab) / len_sq, 0.0, 1.0)
		var pt: Vector2 = a + ab * t_proj
		var d: float = pos.distance_to(pt)
		if d < best_dist:
			best_dist = d
			best_pt = pt
	return best_pt


func trigger_overcharge() -> void:
	overcharge_cd = overcharge_max_cd
	overcharge_active_timer = 6.5
	for t in towers:
		spawn_shockwave(t["pos"], 55.0, Color(1.0, 0.85, 0.25), 0.5)
	add_floating_text(Vector2(VIEW_W * 0.5, 160), "DANO EXTRA: SOBRECARGA ATIVA!", Color(1.0, 0.9, 0.3))
	play_sfx("sfx_crit", 1.0)


func cast_meteor_at(pos: Vector2) -> void:
	meteor_cd = meteor_max_cd
	screen_shake = 10.0
	craters.append({"pos": pos, "timer": 8.0, "max_t": 8.0})
	spawn_shockwave(pos, 130.0, Color(1.0, 0.45, 0.15), 0.65)
	spawn_shockwave(pos, 85.0, Color(1.0, 0.85, 0.3), 0.5)
	play_sfx("thunder_close", 0.95)
	var base_dmg: float = 135.0 + float(current_wave) * 18.0
	var hits: int = 0
	for e in enemies:
		if e["pos"].distance_to(pos) <= 135.0:
			damage_enemy(e, base_dmg, "fire", true)
			hits += 1
	add_floating_text(pos + Vector2(0, -28), "METEORO! (%d alvos)" % hits, Color(1.0, 0.55, 0.2))


func _process(delta: float) -> void:
	anim_clock += delta
	if flash_timer > 0.0:
		flash_timer -= delta
	if screen_shake > 0.0:
		screen_shake = max(0.0, screen_shake - delta * 28.0)

	update_floating_texts(delta)
	update_particles(delta)
	update_shockwaves(delta)
	update_craters(delta)

	if game_state != STATE_PLAYING or paused:
		queue_redraw()
		return

	update_weather_and_ambience(delta)

	var sim_delta: float = delta * float(speed_mult)
	if entrance_active:
		entrance_timer -= delta
		sim_delta = delta * 0.18
		if entrance_timer <= 0.0:
			entrance_active = false

	if meteor_cd > 0.0:
		meteor_cd = max(0.0, meteor_cd - sim_delta)
	if overcharge_cd > 0.0:
		overcharge_cd = max(0.0, overcharge_cd - sim_delta)
	if overcharge_active_timer > 0.0:
		overcharge_active_timer = max(0.0, overcharge_active_timer - sim_delta)
	if relocate_cooldown > 0.0:
		relocate_cooldown = max(0.0, relocate_cooldown - sim_delta)

	if not wave_active:
		if current_wave < (999 if endless_mode else max_waves):
			wave_prep_timer -= sim_delta
			if wave_prep_timer <= 0.0:
				start_next_wave()
	else:
		if wave_spawn_queue.size() > 0:
			spawn_timer -= sim_delta
			if spawn_timer <= 0.0:
				var next_spec: Dictionary = wave_spawn_queue.pop_front()
				spawn_enemy(next_spec["kind"], next_spec["hp_mult"])
				spawn_timer = float(next_spec["delay"])
		elif enemies.size() == 0:
			on_wave_completed()

	update_hero(sim_delta)
	update_towers(sim_delta)
	update_projectiles(sim_delta)
	update_enemies(sim_delta)

	queue_redraw()


func update_craters(dt: float) -> void:
	var i: int = craters.size() - 1
	while i >= 0:
		craters[i]["timer"] -= dt
		if craters[i]["timer"] <= 0.0:
			craters.remove_at(i)
		i -= 1


func update_weather_and_ambience(delta: float) -> void:
	if rain_active:
		for r in rain_drops:
			r["pos"].x -= r["speed"] * 0.25 * delta
			r["pos"].y += r["speed"] * delta
			if r["pos"].y > VIEW_H - 96.0:
				spawn_particle(Vector2(r["pos"].x, VIEW_H - 98.0), Vector2(rng.randf_range(-20, 20), -25), Color(0.65, 0.85, 1.0, 0.6), 0.25, 2.5)
				r["pos"] = Vector2(rng.randf_range(0, VIEW_W + 120), 74.0)
		lightning_timer -= delta
		if lightning_timer <= 0.0:
			lightning_timer = rng.randf_range(7.0, 14.0)
			lightning_alpha = 0.42
			play_sfx("thunder_far" if rng.randf() > 0.4 else "thunder_close")
	if lightning_alpha > 0.0:
		lightning_alpha = max(0.0, lightning_alpha - delta * 1.4)

	animal_sound_timer -= delta
	if animal_sound_timer <= 0.0:
		animal_sound_timer = rng.randf_range(8.0, 15.0)
		var sounds_by_world: Array = [
			["animal_owl", "animal_frog"],
			["animal_wolf", "animal_crow"],
			["animal_crow", "animal_growl"],
			["animal_frog", "rain_drop"]
		]
		var pool: Array = sounds_by_world[selected_world]
		play_sfx(pool[rng.randi() % pool.size()])


func get_wave_preview_text(wave_num: int) -> String:
	if wave_num == 3:
		return "Próx. Onda 3: NOVO! Orc Batedor (Grito de Fúria)"
	elif wave_num == 5:
		return "Próx. Onda 5: NOVO! Orc Xamã (Aura de Cura)"
	elif wave_num == 6 or wave_num == 9 or wave_num == 12:
		return "Próx. Onda %d: MINI-CHEFE Senhor da Guerra Orc!" % wave_num
	elif wave_num % 2 == 0:
		return "Próx. Onda %d: Orcs + Golens (Use Gelo + Pesado)" % wave_num
	return "Próx. Onda %d: Incursão da Fenda + Batedores" % wave_num


func start_next_wave() -> void:
	current_wave += 1
	wave_active = true
	wave_spawn_queue.clear()
	var scale_hp: float = 1.0 + float(current_wave - 1) * 0.28 + float(selected_world) * 0.22
	if current_wave > max_waves:
		scale_hp *= pow(1.22, float(current_wave - max_waves))

	var count: int = 7 + current_wave * 2
	for i in range(count):
		var kind: String = "wraith"
		if current_wave >= 6 and i == count - 1:
			kind = "orc_warlord"
		elif current_wave >= 5 and i % 4 == 2:
			kind = "orc_shaman"
		elif current_wave >= 3 and i % 3 == 1:
			kind = "orc_scout"
		elif current_wave >= 2 and i % 3 == 0:
			kind = "golem"
		wave_spawn_queue.append({
			"kind": kind,
			"hp_mult": scale_hp,
			"delay": 0.95 if kind != "orc_warlord" else 1.4
		})
	spawn_timer = 0.3


func on_wave_completed() -> void:
	wave_active = false
	save_manager.set_best_wave(selected_world, current_wave)
	var shard_gain: int = 8 + current_wave * 2 + selected_world * 3
	save_manager.add_shards(shard_gain)
	add_floating_text(Vector2(VIEW_W * 0.5, 190), "ONDA %d CONCLUÍDA! +%d Fragmentos" % [current_wave, shard_gain], Color(0.45, 0.95, 1.0))

	if not endless_mode and current_wave >= max_waves:
		game_state = STATE_VICTORY
		play_sfx("sfx_crit", 1.1)
		return

	if current_wave % 3 == 0:
		open_blessing_screen()
	else:
		wave_prep_timer = 6.0


func spawn_enemy(kind: String, hp_mult: float) -> void:
	var path: Array = WORLDS[selected_world]["path"]
	var start_pos: Vector2 = path[0]
	var base_hp: float = 95.0
	var spd: float = 64.0
	var reward: int = 14
	var armor_physical: float = 0.0
	var armor_magic: float = 0.0
	var is_heavy: bool = false
	var radius: float = 16.0
	var title: String = "Espectro da Fenda"

	if kind == "golem":
		title = "Golem de Pedra"
		base_hp = 195.0
		spd = 42.0
		reward = 22
		armor_physical = 0.35
		is_heavy = true
		radius = 20.0
	elif kind == "orc_scout":
		title = "Orc Batedor"
		base_hp = 135.0
		spd = 88.0
		reward = 20
		radius = 18.0
	elif kind == "orc_shaman":
		title = "Orc Xamã da Fenda"
		base_hp = 175.0
		spd = 54.0
		reward = 28
		armor_magic = 0.35
		radius = 19.0
	elif kind == "orc_warlord":
		title = "Krogar, Senhor da Guerra Orc"
		base_hp = 780.0
		spd = 38.0
		reward = 95
		armor_physical = 0.30
		is_heavy = true
		radius = 28.0

	var enemy: Dictionary = {
		"kind": kind,
		"title": title,
		"pos": start_pos,
		"facing": 1.0,
		"wp_idx": 1,
		"hp": base_hp * hp_mult,
		"max_hp": base_hp * hp_mult,
		"speed": spd,
		"reward": reward,
		"armor_phys": armor_physical,
		"armor_magic": armor_magic,
		"heavy": is_heavy,
		"radius": radius,
		"chill_timer": 0.0,
		"stun_timer": 0.0,
		"rage_timer": 0.0,
		"ability_cd": 3.5,
		"anim_t": rng.randf() * 6.28
	}
	enemies.append(enemy)

	if kind in ["orc_scout", "orc_shaman", "orc_warlord"] and not seen_orc_types.has(kind):
		seen_orc_types[kind] = true
		trigger_orc_triumphant_entrance(enemy)


func trigger_orc_triumphant_entrance(enemy: Dictionary) -> void:
	var kind: String = enemy["kind"]
	entrance_active = true
	entrance_timer = entrance_duration
	screen_shake = 14.0 if kind == "orc_warlord" else 8.0

	if kind == "orc_scout":
		play_sfx("animal_growl", 1.15)
		entrance_data = {
			"kind": kind,
			"badge": "NOVA TROPA ORC",
			"name": "ORC BATEDOR",
			"power": "GRITO DE FÚRIA (+45% Velocidade aos Aliados)",
			"tip": "DICA: Use Místico de Gelo ou o Golpe Sísmico do Herói!",
			"color": Color(0.35, 0.92, 0.38)
		}
		cast_orc_power(enemy, true)
	elif kind == "orc_shaman":
		play_sfx("animal_growl", 0.9)
		entrance_data = {
			"kind": kind,
			"badge": "CONJURADOR DA FENDA",
			"name": "ORC XAMÃ DA FENDA",
			"power": "AURA DE REGENERAÇÃO (Cura Monstros Próximos)",
			"tip": "DICA: Concentre Arqueiros ou lance Meteoro Arcano!",
			"color": Color(0.78, 0.38, 1.0)
		}
		cast_orc_power(enemy, true)
	elif kind == "orc_warlord":
		play_sfx("boss_roar", 0.95)
		entrance_data = {
			"kind": kind,
			"badge": "MINI-CHEFE NA ARENA",
			"name": "KROGAR, SENHOR DA GUERRA ORC",
			"power": "TERREMOTO ARCANO (Atordoa Torres e Empurra Herói)",
			"tip": "DICA: Combine Gelo + Pesado para ativar DANO EXTRA Estilhaçar!",
			"color": Color(1.0, 0.42, 0.18)
		}
		cast_orc_power(enemy, true)


func cast_orc_power(enemy: Dictionary, is_entrance: bool) -> void:
	var kind: String = enemy["kind"]
	var pos: Vector2 = enemy["pos"]
	if kind == "orc_scout":
		spawn_shockwave(pos, 140.0, Color(1.0, 0.35, 0.25), 0.65)
		add_floating_text(pos + Vector2(0, -28), "GRITO DE FÚRIA!", Color(1.0, 0.45, 0.25))
		for other in enemies:
			if other["pos"].distance_to(pos) <= 150.0:
				other["rage_timer"] = 3.5
	elif kind == "orc_shaman":
		spawn_shockwave(pos, 145.0, Color(0.35, 1.0, 0.65), 0.7)
		add_floating_text(pos + Vector2(0, -28), "AURA DE CURA!", Color(0.4, 1.0, 0.7))
		for other in enemies:
			if other["pos"].distance_to(pos) <= 155.0:
				other["hp"] = min(float(other["max_hp"]), float(other["hp"]) + float(other["max_hp"]) * 0.22)
	elif kind == "orc_warlord":
		spawn_shockwave(pos, 195.0, Color(1.0, 0.45, 0.15), 0.85)
		spawn_shockwave(pos, 120.0, Color(1.0, 0.85, 0.25), 0.6)
		add_floating_text(pos + Vector2(0, -34), "TERREMOTO ARCANO!", Color(1.0, 0.5, 0.2))
		for t in towers:
			if t["pos"].distance_to(pos) <= 190.0:
				t["disrupt_timer"] = 1.3 if is_entrance else 1.8
		if hero["respawn_timer"] <= 0.0 and hero["pos"].distance_to(pos) <= 210.0:
			hero["stun_timer"] = 1.1


func update_hero(dt: float) -> void:
	if hero["respawn_timer"] > 0.0:
		hero["respawn_timer"] = max(0.0, float(hero["respawn_timer"]) - dt)
		if hero["respawn_timer"] <= 0.0:
			hero["hp"] = hero["max_hp"]
			spawn_shockwave(hero["pos"], 64.0, Color(0.35, 0.95, 1.0), 0.5)
			add_floating_text(hero["pos"] + Vector2(0, -26), "HERÓI PRONTO!", Color(0.4, 0.95, 1.0))
		return

	if hero["stun_timer"] > 0.0:
		hero["stun_timer"] = max(0.0, float(hero["stun_timer"]) - dt)
		return

	if hero["moving"]:
		var to_target: Vector2 = hero["target_pos"] - hero["pos"]
		var dist: float = to_target.length()
		hero["still_timer"] = 0.0
		hero["shield_active"] = false
		if dist <= 6.0:
			hero["pos"] = hero["target_pos"]
			hero["moving"] = false
			trigger_hero_seismic_slam()
		else:
			hero["pos"] += to_target.normalized() * float(hero["speed"]) * dt
		return

	hero["still_timer"] = float(hero["still_timer"]) + dt
	if float(hero["still_timer"]) >= 2.0:
		hero["shield_active"] = true
		hero["hp"] = min(float(hero["max_hp"]), float(hero["hp"]) + 10.0 * dt)

	hero["attack_cd"] = max(0.0, float(hero["attack_cd"]) - dt)
	var target_enemy = null
	var best_d: float = 54.0
	for e in enemies:
		var d: float = hero["pos"].distance_to(e["pos"])
		if d <= best_d:
			best_d = d
			target_enemy = e

	if target_enemy != null and float(hero["attack_cd"]) <= 0.0:
		hero["attack_cd"] = 0.75
		hero["facing"] = 1.0 if target_enemy["pos"].x >= hero["pos"].x else -1.0
		var fury_mult: float = 1.0 + 0.25 * float(active_blessings.get("hero_fury", 0))
		damage_enemy(target_enemy, float(hero["damage"]) * fury_mult, "physical", false)
		spawn_particle(target_enemy["pos"], Vector2(rng.randf_range(-40, 40), -50), Color(0.4, 0.9, 1.0), 0.3, 4.0)


func trigger_hero_seismic_slam() -> void:
	var vigor_lvl: int = save_manager.get_forge_level("hero_vigor")
	var slam_dmg: float = 45.0 + float(vigor_lvl) * 22.0
	var slam_radius: float = 105.0
	spawn_shockwave(hero["pos"], slam_radius, Color(0.35, 0.92, 1.0), 0.5)
	spawn_shockwave(hero["pos"], slam_radius * 0.65, Color(1.0, 0.9, 0.35), 0.4)
	play_sfx("sfx_guardian", 0.95)
	var hit_any: bool = false
	for e in enemies:
		if e["pos"].distance_to(hero["pos"]) <= slam_radius:
			hit_any = true
			damage_enemy(e, slam_dmg, "physical", false)
			e["stun_timer"] = max(float(e["stun_timer"]), 1.4)
	if hit_any:
		add_floating_text(hero["pos"] + Vector2(0, -32), "GOLPE SÍSMICO!", Color(0.4, 0.95, 1.0))


func update_towers(dt: float) -> void:
	var rate_mult: float = 1.65 if overcharge_active_timer > 0.0 else 1.0
	for t in towers:
		if float(t["disrupt_timer"]) > 0.0:
			t["disrupt_timer"] = max(0.0, float(t["disrupt_timer"]) - dt)
			continue

		if t["type"] == "guardian" and int(t["level"]) == 3 and t["spec"] == "A":
			if hero["respawn_timer"] <= 0.0 and hero["pos"].distance_to(t["pos"]) <= float(t["range"]):
				hero["hp"] = min(float(hero["max_hp"]), float(hero["hp"]) + 12.0 * dt)

		var target = find_target_for_tower(t)
		if target != null:
			t["aim_angle"] = (target["pos"] - t["pos"]).angle()

		t["cd"] = max(0.0, float(t["cd"]) - dt * rate_mult)
		if float(t["cd"]) > 0.0 or target == null:
			continue

		t["cd"] = float(t["rate"])
		fire_tower(t, target)


func find_target_for_tower(t: Dictionary):
	var r: float = float(t["range"])
	var best = null
	var best_progress: float = -1.0
	for e in enemies:
		if e["pos"].distance_to(t["pos"]) <= r:
			var prog: float = float(e["wp_idx"]) * 1000.0 - e["pos"].distance_to(WORLDS[selected_world]["path"][min(int(e["wp_idx"]), WORLDS[selected_world]["path"].size() - 1)])
			if prog > best_progress:
				best_progress = prog
				best = e
	return best


func fire_tower(t: Dictionary, target: Dictionary) -> void:
	var t_type: String = t["type"]
	var lvl: int = int(t["level"])
	var spec: String = t["spec"]
	var crit_chance: float = 0.08 + 0.04 * float(save_manager.get_forge_level("crit_chance"))
	var is_crit: bool = rng.randf() < crit_chance
	var dmg: float = float(t["damage"]) * (1.85 if is_crit else 1.0)

	if t_type == "guardian":
		play_sfx("sfx_guardian", 1.05)
		spawn_shockwave(t["pos"], float(t["range"]) * 0.85, Color(0.3, 0.78, 1.0), 0.35)
		for e in enemies:
			if e["pos"].distance_to(t["pos"]) <= float(t["range"]):
				damage_enemy(e, dmg, "heavy", is_crit)
				if lvl == 3 and spec == "B":
					e["stun_timer"] = max(float(e["stun_timer"]), 0.75)
	elif t_type == "archer":
		play_sfx("sfx_archer", 1.05)
		spawn_projectile(t["pos"], target, dmg, "physical", Color(0.35, 0.95, 0.55), is_crit)
		if lvl == 3 and spec == "B":
			var extra_count: int = 0
			for e in enemies:
				if e != target and e["pos"].distance_to(t["pos"]) <= float(t["range"]):
					spawn_projectile(t["pos"], e, dmg * 0.75, "physical", Color(0.45, 1.0, 0.65), false)
					extra_count += 1
					if extra_count >= 2:
						break
	elif t_type == "mystic":
		play_sfx("sfx_mystic", 1.05)
		spawn_projectile(t["pos"], target, dmg, "frost", Color(0.75, 0.55, 1.0), is_crit)


func spawn_projectile(from_pos: Vector2, target: Dictionary, dmg: float, kind: String, col: Color, is_crit: bool) -> void:
	projectiles.append({
		"pos": from_pos,
		"prev_pos": from_pos,
		"target": target,
		"last_pos": target["pos"],
		"speed": 470.0,
		"damage": dmg,
		"kind": kind,
		"color": col,
		"crit": is_crit
	})


func update_projectiles(dt: float) -> void:
	var i: int = projectiles.size() - 1
	while i >= 0:
		var p: Dictionary = projectiles[i]
		p["prev_pos"] = p["pos"]
		var tgt = p["target"]
		if tgt != null and enemies.has(tgt):
			p["last_pos"] = tgt["pos"]
		var dest: Vector2 = p["last_pos"]
		var diff: Vector2 = dest - p["pos"]
		if diff.length() <= float(p["speed"]) * dt + 10.0:
			if tgt != null and enemies.has(tgt):
				damage_enemy(tgt, float(p["damage"]), p["kind"], bool(p["crit"]))
			projectiles.remove_at(i)
		else:
			p["pos"] += diff.normalized() * float(p["speed"]) * dt
		i -= 1


func damage_enemy(e: Dictionary, raw_dmg: float, dmg_type: String, is_crit: bool) -> void:
	var final_dmg: float = raw_dmg
	if dmg_type == "physical" or dmg_type == "heavy":
		final_dmg *= (1.0 - float(e["armor_phys"]))
	elif dmg_type == "frost" or dmg_type == "magic":
		final_dmg *= (1.0 - float(e["armor_magic"]))

	if dmg_type == "frost":
		var frost_bonus: float = float(active_blessings.get("frost_bite", 0)) * 0.8
		e["chill_timer"] = max(float(e["chill_timer"]), 2.8 + frost_bonus)
		play_sfx("sfx_ice", 1.1)

	if dmg_type == "heavy" and (float(e["chill_timer"]) > 0.0 or bool(e["heavy"])):
		var mastery_mult: float = 1.0 + 0.18 * float(save_manager.get_forge_level("elem_mastery"))
		var shatter_dmg: float = (24.0 + float(current_wave) * 4.5) * mastery_mult
		final_dmg += shatter_dmg
		e["chill_timer"] = max(0.0, float(e["chill_timer"]) - 1.0)
		play_sfx("sfx_shatter", 1.05)
		spawn_shockwave(e["pos"], 46.0, Color(0.55, 0.95, 1.0), 0.35)
		for s in range(6):
			var ang: float = float(s) * TAU / 6.0 + rng.randf_range(-0.2, 0.2)
			spawn_particle(e["pos"], Vector2(cos(ang), sin(ang)) * rng.randf_range(75.0, 125.0), Color(0.55, 0.96, 1.0), 0.38, 4.0)
		add_floating_text(e["pos"] + Vector2(0, -24), "ESTILHAÇAR! +%d" % int(round(shatter_dmg)), Color(0.65, 0.98, 1.0))
	elif is_crit:
		add_floating_text(e["pos"] + Vector2(0, -18), "CRÍTICO %d!" % int(round(final_dmg)), Color(1.0, 0.88, 0.25))

	e["hp"] = float(e["hp"]) - final_dmg
	spawn_particle(e["pos"], Vector2(rng.randf_range(-45, 45), rng.randf_range(-55, -15)), Color(1.0, 0.85, 0.4), 0.28, 3.5)


func update_enemies(dt: float) -> void:
	var path: Array = WORLDS[selected_world]["path"]
	var i: int = enemies.size() - 1
	while i >= 0:
		var e: Dictionary = enemies[i]
		e["anim_t"] = float(e["anim_t"]) + dt * 6.0

		if float(e["hp"]) <= 0.0:
			var reward_mult: float = 1.0 + 0.15 * float(active_blessings.get("war_gold", 0))
			var gain: int = int(round(float(e["reward"]) * reward_mult))
			gold += gain
			add_floating_text(e["pos"] + Vector2(0, -14), "+G$%d" % gain, Color(1.0, 0.88, 0.3))
			spawn_shockwave(e["pos"], 32.0, Color(0.95, 0.45, 0.35), 0.3)
			enemies.remove_at(i)
			i -= 1
			continue

		if float(e["chill_timer"]) > 0.0:
			e["chill_timer"] = max(0.0, float(e["chill_timer"]) - dt)
		if float(e["rage_timer"]) > 0.0:
			e["rage_timer"] = max(0.0, float(e["rage_timer"]) - dt)
		if float(e["stun_timer"]) > 0.0:
			e["stun_timer"] = max(0.0, float(e["stun_timer"]) - dt)
			i -= 1
			continue

		if e["kind"] in ["orc_scout", "orc_shaman", "orc_warlord"]:
			e["ability_cd"] = float(e["ability_cd"]) - dt
			if float(e["ability_cd"]) <= 0.0:
				e["ability_cd"] = 6.5 if e["kind"] == "orc_warlord" else 5.5
				cast_orc_power(e, false)

		if hero["respawn_timer"] <= 0.0 and hero["stun_timer"] <= 0.0 and not hero["moving"]:
			if e["pos"].distance_to(hero["pos"]) <= float(e["radius"]) + 20.0:
				var incoming_dps: float = 34.0 if e["kind"] == "orc_warlord" else 16.0
				if hero["shield_active"]:
					var shield_red: float = min(0.65, 0.35 + 0.05 * float(save_manager.get_forge_level("hero_vigor")))
					incoming_dps *= (1.0 - shield_red)
				hero["hp"] = float(hero["hp"]) - incoming_dps * dt
				if float(hero["hp"]) <= 0.0:
					hero["hp"] = 0.0
					hero["respawn_timer"] = 10.0
					hero["shield_active"] = false
					add_floating_text(hero["pos"] + Vector2(0, -24), "HERÓI CAÍDO (10s)", Color(1.0, 0.35, 0.35))
				i -= 1
				continue

		var wp_idx: int = int(e["wp_idx"])
		if wp_idx >= path.size():
			var life_loss: int = 3 if e["kind"] == "orc_warlord" else 1
			base_lives = max(0, base_lives - life_loss)
			screen_shake = 8.0
			add_floating_text(e["pos"] + Vector2(-40, -20), "-%d BASE!" % life_loss, Color(1.0, 0.3, 0.3))
			enemies.remove_at(i)
			if base_lives <= 0:
				game_state = STATE_GAMEOVER
			i -= 1
			continue

		var target_wp: Vector2 = path[wp_idx]
		var step_vec: Vector2 = target_wp - e["pos"]
		if absf(step_vec.x) > 1.0:
			e["facing"] = 1.0 if step_vec.x >= 0.0 else -1.0
		var spd_mult: float = 1.0
		if float(e["chill_timer"]) > 0.0:
			spd_mult *= 0.55
		if float(e["rage_timer"]) > 0.0:
			spd_mult *= 1.45

		var step_len: float = float(e["speed"]) * spd_mult * dt
		if step_vec.length() <= step_len:
			e["pos"] = target_wp
			e["wp_idx"] = wp_idx + 1
		else:
			e["pos"] += step_vec.normalized() * step_len
		i -= 1


func open_blessing_screen() -> void:
	var pool: Array = [
		{"key": "frost_bite", "title": "Gelo Eterno", "desc": "+0.8s duração de congelamento dos Místicos"},
		{"key": "war_gold", "title": "Saque de Guerra", "desc": "+15% Ouro ganho ao derrotar monstros"},
		{"key": "hero_fury", "title": "Fúria do Defensor", "desc": "+25% Dano corpo a corpo do Herói"},
		{"key": "rapid_relocate", "title": "Logística Arcana", "desc": "-2.0s Recarga no botão MOVER das torres"}
	]
	pool.shuffle()
	blessing_choices = pool.slice(0, 3)
	game_state = STATE_BLESSING


func handle_blessing_tap(pos: Vector2) -> void:
	for idx in range(blessing_choices.size()):
		var card: Rect2 = Rect2(140 + idx * 345, 220, 310, 260)
		if card.has_point(pos):
			var k: String = blessing_choices[idx]["key"]
			active_blessings[k] = int(active_blessings.get(k, 0)) + 1
			game_state = STATE_PLAYING
			wave_prep_timer = 5.0
			set_hint("Bênção ativada: %s!" % blessing_choices[idx]["title"], 3.0)
			play_sfx("sfx_crit", 1.1)
			return


func handle_menu_tap(pos: Vector2) -> void:
	for i in range(WORLDS.size()):
		var card: Rect2 = Rect2(80 + i * 285, 200, 265, 250)
		if card.has_point(pos):
			selected_world = i
			play_sfx("sfx_archer", 1.15)
			return

	var btn_play: Rect2 = Rect2(370, 505, 260, 74)
	var btn_forge: Rect2 = Rect2(660, 505, 250, 74)
	if btn_play.has_point(pos):
		start_match(selected_world)
	elif btn_forge.has_point(pos):
		game_state = STATE_FORGE


func handle_forge_tap(pos: Vector2) -> void:
	var btn_back: Rect2 = Rect2(40, 24, 150, 52)
	if btn_back.has_point(pos):
		game_state = STATE_MENU
		return

	for i in range(FORGE_ITEMS.size()):
		var col: int = i % 2
		var row: int = i / 2
		var rect: Rect2 = Rect2(70 + col * 580, 120 + row * 135, 550, 118)
		if rect.has_point(pos):
			var item: Dictionary = FORGE_ITEMS[i]
			var key: String = item["key"]
			var lvl: int = save_manager.get_forge_level(key)
			var cost: int = int(item["base_cost"]) * (lvl + 1)
			if save_manager.upgrade_forge(key, cost, 5):
				play_sfx("sfx_crit", 1.2)
				add_floating_text(rect.get_center(), "FORJADO! Nv.%d" % (lvl + 1), Color(0.4, 1.0, 0.6))
			else:
				play_sfx("sfx_guardian", 0.75)
			return


func handle_end_tap(pos: Vector2) -> void:
	var btn_menu: Rect2 = Rect2(360, 440, 250, 68)
	var btn_second: Rect2 = Rect2(650, 440, 270, 68)
	if btn_menu.has_point(pos):
		game_state = STATE_MENU
	elif btn_second.has_point(pos):
		if game_state == STATE_VICTORY:
			endless_mode = true
			game_state = STATE_PLAYING
			wave_prep_timer = 4.0
			set_hint("MODO INFINITO ATIVO! Sobreviva às hordas Orcs!", 4.0)
		else:
			start_match(selected_world)


func add_floating_text(pos: Vector2, txt: String, col: Color) -> void:
	var adjusted_pos: Vector2 = pos
	for ft in floating_texts:
		if ft["pos"].distance_to(adjusted_pos) < 28.0:
			adjusted_pos.y -= 22.0
	floating_texts.append({
		"pos": adjusted_pos,
		"text": txt,
		"color": col,
		"timer": 1.15
	})


func update_floating_texts(dt: float) -> void:
	var i: int = floating_texts.size() - 1
	while i >= 0:
		floating_texts[i]["pos"].y -= 24.0 * dt
		floating_texts[i]["timer"] -= dt
		if floating_texts[i]["timer"] <= 0.0:
			floating_texts.remove_at(i)
		i -= 1


func spawn_particle(pos: Vector2, vel: Vector2, col: Color, dur: float, sz: float) -> void:
	particles.append({"pos": pos, "vel": vel, "color": col, "timer": dur, "max_t": dur, "size": sz})


func update_particles(dt: float) -> void:
	var i: int = particles.size() - 1
	while i >= 0:
		particles[i]["pos"] += particles[i]["vel"] * dt
		particles[i]["timer"] -= dt
		if particles[i]["timer"] <= 0.0:
			particles.remove_at(i)
		i -= 1


func spawn_shockwave(pos: Vector2, max_r: float, col: Color, dur: float) -> void:
	shockwaves.append({"pos": pos, "max_r": max_r, "color": col, "timer": dur, "max_t": dur})


func update_shockwaves(dt: float) -> void:
	var i: int = shockwaves.size() - 1
	while i >= 0:
		shockwaves[i]["timer"] -= dt
		if shockwaves[i]["timer"] <= 0.0:
			shockwaves.remove_at(i)
		i -= 1


# ==============================================================================
# RENDERIZACAO 2D V4.0 (TERRENO TEXTURIZADO, SPRITES HD & HUD MEDIEVAL)
# ==============================================================================

func draw_medieval_box(rect: Rect2, fill: Color, gold_border: Color, thick: float = 2.0) -> void:
	draw_rect(Rect2(rect.position.x + 2, rect.position.y + 3, rect.size.x, rect.size.y), Color(0.01, 0.02, 0.03, 0.65), true)
	draw_rect(rect, fill, true)
	draw_line(rect.position + Vector2(2, 2), Vector2(rect.end.x - 2, rect.position.y + 2), fill.lightened(0.22), 1.5)
	draw_line(Vector2(rect.position.x + 2, rect.end.y - 2), rect.end - Vector2(2, 2), fill.darkened(0.32), 1.5)
	draw_rect(rect, gold_border, false, thick)
	var r_col: Color = gold_border.lightened(0.25)
	for corner in [
		rect.position + Vector2(4, 4),
		Vector2(rect.end.x - 4, rect.position.y + 4),
		Vector2(rect.position.x + 4, rect.end.y - 4),
		rect.end - Vector2(4, 4)
	]:
		draw_circle(corner, 2.2, r_col)


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	if game_state == STATE_MENU:
		draw_menu_screen(font)
		return
	elif game_state == STATE_FORGE:
		draw_forge_screen(font)
		return

	var shake_offset: Vector2 = Vector2.ZERO
	if screen_shake > 0.0:
		shake_offset = Vector2(rng.randf_range(-screen_shake, screen_shake), rng.randf_range(-screen_shake, screen_shake))
	draw_set_transform(shake_offset, 0.0, Vector2.ONE)

	var w: Dictionary = WORLDS[selected_world]
	draw_textured_arena_and_road(w)
	draw_craters()
	draw_towers(font)
	draw_placement_preview(font)
	draw_hero()
	draw_enemies(font)
	draw_projectiles()
	draw_shockwaves_and_particles()
	draw_weather_overlay()
	draw_floating_texts(font)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	draw_top_hud(font, w)
	draw_bottom_hud(font)

	if selected_tower_idx >= 0 and selected_tower_idx < towers.size():
		draw_tower_panel(font, towers[selected_tower_idx])

	if entrance_active:
		draw_orc_entrance_banner(font)

	if game_state == STATE_BLESSING:
		draw_blessing_overlay(font)
	elif game_state == STATE_VICTORY or game_state == STATE_GAMEOVER:
		draw_end_overlay(font)


func draw_textured_arena_and_road(w: Dictionary) -> void:
	var g_key: String = "ground_%d" % selected_world
	if art_textures.has(g_key):
		var g_tex: Texture2D = art_textures[g_key]
		for ty in range(0, int(VIEW_H), 128):
			for tx in range(0, int(VIEW_W), 128):
				draw_texture(g_tex, Vector2(float(tx), float(ty)))
	else:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), w["bg"], true)

	var path: Array = w["path"]
	for i in range(path.size() - 1):
		draw_line(path[i] + Vector2(0, 5), path[i + 1] + Vector2(0, 5), Color(0.02, 0.02, 0.03, 0.65), 62.0, true)
		draw_line(path[i], path[i + 1], w["road_border"], 54.0, true)
		draw_line(path[i], path[i + 1], w["road"], 44.0, true)

	var ca: Color = w["cobble_a"]
	var cb: Color = w["cobble_b"]
	for stone in cobblestones:
		var sp: Vector2 = stone["pos"]
		var rx: float = float(stone["rx"])
		var ry: float = float(stone["ry"])
		var scol: Color = ca if bool(stone["alt"]) else cb
		draw_rect(Rect2(sp.x - rx * 0.5, sp.y - ry * 0.5, rx, ry), scol, true)
		draw_line(Vector2(sp.x - rx * 0.5, sp.y - ry * 0.5), Vector2(sp.x + rx * 0.5, sp.y - ry * 0.5), scol.lightened(0.24), 1.0)

	var tree_key: String = "tree_%d" % selected_world
	if art_textures.has(tree_key):
		var t_tex: Texture2D = art_textures[tree_key]
		for sc_item in scenery_items:
			var sp2: Vector2 = sc_item["pos"]
			var sc: float = float(sc_item["scale"])
			var sz: Vector2 = Vector2(64.0, 64.0) * sc
			draw_texture_rect(t_tex, Rect2(sp2 - sz * 0.5, sz), false)

	var portal_pos: Vector2 = path[0]
	if art_textures.has("portal"):
		draw_texture(art_textures["portal"], portal_pos - Vector2(48, 48))
	var rot_p: float = anim_clock * 2.4
	draw_arc(portal_pos, 26.0, rot_p, rot_p + PI * 1.35, 28, Color(0.84, 0.45, 1.0, 0.9), 3.0)
	draw_arc(portal_pos, 16.0, -rot_p * 1.6, -rot_p * 1.6 + PI * 1.3, 24, Color(0.45, 0.92, 1.0, 0.9), 2.5)

	var gate_pos: Vector2 = path[path.size() - 1]
	if art_textures.has("fortress"):
		draw_texture(art_textures["fortress"], gate_pos - Vector2(48, 52))
	var torch_pulse: float = 0.82 + 0.18 * sin(anim_clock * 14.0)
	draw_circle(gate_pos + Vector2(-28, -14), 5.0 * torch_pulse, Color(1.0, 0.68, 0.18))
	draw_circle(gate_pos + Vector2(28, -14), 5.0 * torch_pulse, Color(1.0, 0.68, 0.18))


func draw_craters() -> void:
	for cr in craters:
		var a: float = clampf(float(cr["timer"]) / float(cr["max_t"]), 0.0, 1.0)
		var p: Vector2 = cr["pos"]
		draw_circle(p, 44.0, Color(0.08, 0.05, 0.04, 0.58 * a))
		draw_arc(p, 36.0, 0.0, TAU, 28, Color(1.0, 0.42, 0.12, 0.55 * a), 2.5)


func draw_placement_preview(font: Font) -> void:
	if build_tower_type != "" and preview_active:
		var def: Dictionary = TOWER_DEFS[build_tower_type]
		var r: float = float(def["range"])
		var col: Color = Color(0.32, 1.0, 0.55) if preview_valid else Color(1.0, 0.28, 0.28)
		draw_circle(preview_pos, r, Color(col.r, col.g, col.b, 0.15))
		draw_arc(preview_pos, r, 0.0, TAU, 48, col, 2.2)
		var ghost_key: String = "tower_%s_1" % build_tower_type
		if art_textures.has(ghost_key):
			draw_texture(art_textures[ghost_key], preview_pos - Vector2(32, 36), Color(1.0, 1.0, 1.0, 0.72) if preview_valid else Color(1.0, 0.35, 0.35, 0.72))
		var tag_rect: Rect2 = Rect2(preview_pos.x - 90, preview_pos.y - 64, 180, 26)
		draw_medieval_box(tag_rect, Color(0.08, 0.11, 0.16, 0.95), col, 1.5)
		var lbl: String = "TOQUE P/ CONSTRUIR" if preview_valid else "BLOQUEADO (ESTRADA)"
		draw_string(font, Vector2(tag_rect.position.x + 12, tag_rect.position.y + 18), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, col)

	if relocating_tower_idx >= 0 and relocate_preview_active:
		var col_m: Color = Color(0.35, 0.92, 1.0) if relocate_preview_valid else Color(1.0, 0.28, 0.28)
		var tr: float = float(towers[relocating_tower_idx]["range"])
		draw_circle(relocate_preview_pos, tr, Color(col_m.r, col_m.g, col_m.b, 0.15))
		draw_arc(relocate_preview_pos, tr, 0.0, TAU, 48, col_m, 2.2)
		var m_rect: Rect2 = Rect2(relocate_preview_pos.x - 86, relocate_preview_pos.y - 62, 172, 26)
		draw_medieval_box(m_rect, Color(0.08, 0.11, 0.16, 0.95), col_m, 1.5)
		var m_lbl: String = "TOQUE P/ MOVER AQUI" if relocate_preview_valid else "LOCAL INVÁLIDO"
		draw_string(font, Vector2(m_rect.position.x + 14, m_rect.position.y + 18), m_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, col_m)


func draw_towers(font: Font) -> void:
	for i in range(towers.size()):
		var t: Dictionary = towers[i]
		var p: Vector2 = t["pos"]
		var t_type: String = t["type"]
		var def: Dictionary = TOWER_DEFS[t_type]
		var col: Color = def["color"]
		var lvl: int = int(t["level"])

		if i == selected_tower_idx:
			draw_circle(p, float(t["range"]), Color(col.r, col.g, col.b, 0.14))
			draw_arc(p, float(t["range"]), 0.0, TAU, 48, col, 2.2)

		var tex_key: String = "tower_%s_%d" % [t_type, lvl]
		if art_textures.has(tex_key):
			var bob_y: float = sin(anim_clock * 4.0 + float(i)) * 2.0 if t_type == "mystic" else 0.0
			draw_texture(art_textures[tex_key], p - Vector2(32, 36 - bob_y))

		if t_type == "archer" and art_textures.has("turret_crossbow"):
			draw_set_transform(p + Vector2(0, -14), float(t["aim_angle"]), Vector2.ONE)
			draw_texture(art_textures["turret_crossbow"], Vector2(-24, -24))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		if t_type == "guardian" and lvl >= 2:
			var ang: float = anim_clock * 3.4
			draw_circle(p + Vector2(cos(ang), sin(ang)) * 24.0, 4.0, Color(0.55, 0.92, 1.0))
			draw_circle(p - Vector2(cos(ang), sin(ang)) * 24.0, 4.0, Color(0.55, 0.92, 1.0))

		if lvl == 3:
			draw_arc(p, 29.0, 0.0, TAU, 28, Color(1.0, 0.85, 0.25, 0.85), 2.0)

		draw_circle(p + Vector2(0, 22), 9.0, Color(0.08, 0.10, 0.14, 0.9))
		draw_arc(p + Vector2(0, 22), 9.0, 0.0, TAU, 16, Color(0.88, 0.72, 0.28), 1.5)
		draw_string(font, Vector2(p.x - 4, p.y + 27), str(lvl), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.92, 0.55))

		if lvl < 3 and gold >= get_upgrade_cost(t):
			draw_string(font, Vector2(p.x - 6, p.y - 34), "▲", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.35, 1.0, 0.5))

		if float(t["disrupt_timer"]) > 0.0:
			draw_string(font, Vector2(p.x - 26, p.y - 36), "ATORDOADA", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.4, 0.3))


func draw_hero() -> void:
	if hero["respawn_timer"] > 0.0:
		return
	var p: Vector2 = hero["pos"]
	var f: float = float(hero.get("facing", 1.0))

	if hero_selected:
		draw_arc(p, 32.0, 0.0, TAU, 32, Color(0.35, 0.95, 1.0), 3.0)
	if hero["shield_active"]:
		draw_arc(p, 27.0, 0.0, TAU, 6, Color(0.45, 0.92, 1.0, 0.9), 2.8)

	if art_textures.has("hero"):
		draw_set_transform(p, 0.0, Vector2(f, 1.0))
		draw_texture(art_textures["hero"], Vector2(-32, -38))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var hp_ratio: float = clampf(float(hero["hp"]) / float(hero["max_hp"]), 0.0, 1.0)
	draw_rect(Rect2(p.x - 22, p.y - 36, 44, 6), Color(0.10, 0.12, 0.16), true)
	draw_rect(Rect2(p.x - 21, p.y - 35, 42 * hp_ratio, 4), Color(0.35, 0.92, 1.0), true)


func draw_enemies(font: Font) -> void:
	for e in enemies:
		var p: Vector2 = e["pos"]
		var r: float = float(e["radius"])
		var kind: String = e["kind"]
		var f: float = float(e.get("facing", 1.0))
		var bob: float = sin(float(e["anim_t"])) * 2.5

		var tint: Color = Color(1, 1, 1, 1)
		if float(e["chill_timer"]) > 0.0:
			tint = Color(0.55, 0.92, 1.0, 1.0)
		elif float(e["rage_timer"]) > 0.0:
			tint = Color(1.0, 0.65, 0.55, 1.0)

		var tex_key: String = "enemy_" + kind
		if art_textures.has(tex_key):
			var half: float = 40.0 if kind == "orc_warlord" else 32.0
			draw_set_transform(p + Vector2(0, bob), 0.0, Vector2(f, 1.0))
			draw_texture(art_textures[tex_key], Vector2(-half, -half - 4.0), tint)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		if float(e["chill_timer"]) > 0.0:
			draw_string(font, Vector2(p.x - 22, p.y - r - 20), "❄ +DANO", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.55, 0.96, 1.0))

		var hp_ratio: float = clampf(float(e["hp"]) / float(e["max_hp"]), 0.0, 1.0)
		var bar_w: float = r * 2.2
		draw_rect(Rect2(p.x - bar_w * 0.5, p.y - r - 12, bar_w, 6), Color(0.08, 0.09, 0.12), true)
		draw_rect(Rect2(p.x - bar_w * 0.5 + 1.0, p.y - r - 11, (bar_w - 2.0) * hp_ratio, 4), Color(0.28, 0.95, 0.42), true)


func draw_projectiles() -> void:
	for p in projectiles:
		var c: Color = p["color"]
		draw_line(p["prev_pos"], p["pos"], Color(c.r, c.g, c.b, 0.55), 3.5)
		draw_circle(p["pos"], 5.0, c)
		draw_circle(p["pos"], 2.2, Color(1, 1, 1, 0.9))


func draw_shockwaves_and_particles() -> void:
	for sw in shockwaves:
		var prog: float = 1.0 - (float(sw["timer"]) / float(sw["max_t"]))
		var cur_r: float = float(sw["max_r"]) * prog
		var c: Color = sw["color"]
		c.a = (1.0 - prog) * 0.85
		draw_arc(sw["pos"], cur_r, 0.0, TAU, 36, c, 3.0)
	for pt in particles:
		var c: Color = pt["color"]
		c.a = clampf(float(pt["timer"]) / float(pt["max_t"]), 0.0, 1.0)
		draw_circle(pt["pos"], float(pt["size"]), c)


func draw_weather_overlay() -> void:
	if rain_active:
		for r in rain_drops:
			var p: Vector2 = r["pos"]
			draw_line(p, p + Vector2(-4.0, float(r["len"])), Color(0.65, 0.82, 1.0, 0.38), 1.5)
	if lightning_alpha > 0.0:
		draw_rect(Rect2(0, 72, VIEW_W, VIEW_H - 168), Color(0.85, 0.92, 1.0, lightning_alpha), true)


func draw_floating_texts(font: Font) -> void:
	for ft in floating_texts:
		var c: Color = ft["color"]
		c.a = clampf(float(ft["timer"]), 0.0, 1.0)
		draw_string(font, ft["pos"] + Vector2(1, 1), ft["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0, 0, 0, c.a * 0.85))
		draw_string(font, ft["pos"], ft["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, c)


func draw_top_hud(font: Font, w: Dictionary) -> void:
	draw_rect(Rect2(0, 0, VIEW_W, 74), Color(0.08, 0.09, 0.12, 0.98), true)
	draw_line(Vector2(0, 73), Vector2(VIEW_W, 73), Color(0.82, 0.66, 0.26), 2.5)

	draw_tower_btn(font, BTN_GUARDIAN, "guardian")
	draw_tower_btn(font, BTN_ARCHER, "archer")
	draw_tower_btn(font, BTN_MYSTIC, "mystic")

	var res_box: Rect2 = Rect2(400, 10, 404, 54)
	draw_medieval_box(res_box, Color(0.11, 0.13, 0.17), Color(0.76, 0.62, 0.25), 1.8)

	draw_circle(Vector2(418, 28), 7.0, Color(1.0, 0.84, 0.22))
	draw_string(font, Vector2(430, 34), "%d" % gold, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1.0, 0.92, 0.55))

	draw_circle(Vector2(495, 28), 7.0, Color(0.95, 0.32, 0.35))
	draw_string(font, Vector2(507, 34), "%d/%d" % [base_lives, max_base_lives], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1.0, 0.88, 0.88))

	var wave_str: String = "%d/∞" % current_wave if endless_mode else "%d/%d" % [current_wave, max_waves]
	draw_string(font, Vector2(582, 34), "Onda: %s" % wave_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.95, 0.96, 1.0))
	draw_string(font, Vector2(692, 34), "✦ %d" % save_manager.get_shards(), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.45, 0.94, 1.0))

	draw_string(font, Vector2(412, 56), "%s  •  Toque livre na arena" % w["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.76, 0.82, 0.90))

	draw_hud_btn(font, BTN_SPEED, "%dx" % speed_mult, Color(0.45, 0.82, 1.0))
	draw_hud_btn(font, BTN_PAUSE, "VOLTAR" if paused else "PAUSA", Color(1.0, 0.78, 0.28) if paused else Color(0.76, 0.64, 0.30))
	draw_hud_btn(font, BTN_RAIN, "CHUVA" if rain_active else "LIMPO", Color(0.45, 0.85, 1.0) if rain_active else Color(0.65, 0.72, 0.80))
	draw_hud_btn(font, BTN_MUTE, "MUDO" if save_manager.is_muted() else "SOM", Color(0.95, 0.4, 0.4) if save_manager.is_muted() else Color(0.4, 0.9, 0.6))
	draw_hud_btn(font, BTN_MENU_BACK, "MENU", Color(0.76, 0.64, 0.30))
	draw_hud_btn(font, BTN_WAVE_STATUS, "ONDA" if wave_active else "PRONTO", Color(0.35, 0.95, 0.55))


func draw_tower_btn(font: Font, rect: Rect2, t_type: String) -> void:
	var def: Dictionary = TOWER_DEFS[t_type]
	var is_sel: bool = (build_tower_type == t_type)
	var col: Color = def["color"]
	draw_medieval_box(rect, Color(0.16, 0.26, 0.34) if is_sel else Color(0.11, 0.14, 0.19), Color(1.0, 0.88, 0.28) if is_sel else col, 2.2)
	var icon_key: String = "tower_%s_1" % t_type
	if art_textures.has(icon_key):
		draw_texture_rect(art_textures[icon_key], Rect2(rect.position.x + 6, rect.position.y + 8, 38, 38), false)
	draw_string(font, Vector2(rect.position.x + 48, rect.position.y + 25), def["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.96, 0.98, 1.0))
	draw_string(font, Vector2(rect.position.x + 48, rect.position.y + 45), "G$%d" % int(def["cost"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.86, 0.32))


func draw_hud_btn(font: Font, rect: Rect2, label: String, border: Color) -> void:
	draw_medieval_box(rect, Color(0.11, 0.13, 0.18), border, 1.8)
	draw_string(font, Vector2(rect.position.x + 10, rect.position.y + 32), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.94, 0.96, 1.0))


func draw_bottom_hud(font: Font) -> void:
	draw_rect(Rect2(0, 624, VIEW_W, 96), Color(0.08, 0.09, 0.12, 0.98), true)
	draw_line(Vector2(0, 625), Vector2(VIEW_W, 625), Color(0.82, 0.66, 0.26), 2.5)

	var pulse_alert: float = 0.72 + 0.28 * sin(anim_clock * 6.0)

	var m_ready: bool = meteor_cd <= 0.0
	draw_medieval_box(BTN_SPELL_METEOR, Color(0.24, 0.13, 0.08) if m_ready else Color(0.10, 0.11, 0.14), Color(1.0, 0.62, 0.22, pulse_alert) if m_ready else Color(0.38, 0.40, 0.46), 2.2)
	draw_circle(Vector2(BTN_SPELL_METEOR.position.x + 22, BTN_SPELL_METEOR.position.y + 34), 12.0, Color(1.0, 0.42, 0.15) if m_ready else Color(0.3, 0.3, 0.35))
	draw_circle(Vector2(BTN_SPELL_METEOR.position.x + 22, BTN_SPELL_METEOR.position.y + 34), 6.0, Color(1.0, 0.88, 0.3))
	draw_string(font, Vector2(BTN_SPELL_METEOR.position.x + 42, BTN_SPELL_METEOR.position.y + 26), "METEORO ARCANO", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.94, 0.85))
	draw_string(font, Vector2(BTN_SPELL_METEOR.position.x + 42, BTN_SPELL_METEOR.position.y + 49), "★ DANO EXTRA PRONTO!" if m_ready else "Recarga: %.1fs" % meteor_cd, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.78, 0.32))

	var o_ready: bool = overcharge_cd <= 0.0
	draw_medieval_box(BTN_SPELL_OVERCHARGE, Color(0.22, 0.18, 0.08) if o_ready else Color(0.10, 0.11, 0.14), Color(1.0, 0.88, 0.25, pulse_alert) if o_ready else Color(0.38, 0.40, 0.46), 2.2)
	draw_circle(Vector2(BTN_SPELL_OVERCHARGE.position.x + 22, BTN_SPELL_OVERCHARGE.position.y + 34), 12.0, Color(0.95, 0.80, 0.20) if o_ready else Color(0.3, 0.3, 0.35))
	draw_string(font, Vector2(BTN_SPELL_OVERCHARGE.position.x + 17, BTN_SPELL_OVERCHARGE.position.y + 40), "⚡", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.1, 0.08, 0.02))
	draw_string(font, Vector2(BTN_SPELL_OVERCHARGE.position.x + 42, BTN_SPELL_OVERCHARGE.position.y + 26), "SOBRECARGA", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.96, 0.85))
	draw_string(font, Vector2(BTN_SPELL_OVERCHARGE.position.x + 42, BTN_SPELL_OVERCHARGE.position.y + 49), "★ DANO EXTRA PRONTO!" if o_ready else "Recarga: %.1fs" % overcharge_cd, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.9, 0.35))

	draw_medieval_box(BTN_HERO_MOVE, Color(0.14, 0.24, 0.32) if hero_selected else Color(0.11, 0.14, 0.19), Color(0.35, 0.95, 1.0) if hero_selected else Color(0.76, 0.64, 0.30), 2.0)
	if art_textures.has("hero"):
		draw_texture_rect(art_textures["hero"], Rect2(BTN_HERO_MOVE.position.x + 4, BTN_HERO_MOVE.position.y + 12, 42, 42), false)
	draw_string(font, Vector2(BTN_HERO_MOVE.position.x + 48, BTN_HERO_MOVE.position.y + 26), "MOVER HERÓI", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.94, 0.98, 1.0))
	var hp_txt: String = "Caído (%.0fs)" % hero["respawn_timer"] if hero["respawn_timer"] > 0.0 else "HP: %d/%d" % [int(hero["hp"]), int(hero["max_hp"])]
	draw_string(font, Vector2(BTN_HERO_MOVE.position.x + 48, BTN_HERO_MOVE.position.y + 49), hp_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.45, 0.9, 1.0))

	var info_box: Rect2 = Rect2(624, 636, 402, 68)
	var extra_ready: bool = m_ready or o_ready
	draw_medieval_box(info_box, Color(0.14, 0.13, 0.16) if extra_ready else Color(0.10, 0.12, 0.16), Color(1.0, 0.84, 0.28) if extra_ready else Color(0.62, 0.54, 0.32), 2.0)
	var top_notice: String = "⚡ AVISO: DANO EXTRA DISPONÍVEL!" if extra_ready else "📜 CRÔNICA DA ARENA:"
	var center_msg: String = flash_message if flash_timer > 0.0 else get_wave_preview_text(current_wave + 1)
	draw_string(font, Vector2(info_box.position.x + 12, info_box.position.y + 25), top_notice, HORIZONTAL_ALIGNMENT_LEFT, 380, 13, Color(1.0, 0.86, 0.32) if extra_ready else Color(0.65, 0.84, 1.0))
	draw_string(font, Vector2(info_box.position.x + 12, info_box.position.y + 49), center_msg, HORIZONTAL_ALIGNMENT_LEFT, 380, 13, Color(0.92, 0.95, 1.0))

	var can_call: bool = (not wave_active) and (current_wave < (999 if endless_mode else max_waves))
	draw_medieval_box(BTN_CALL_EARLY, Color(0.11, 0.28, 0.17) if can_call else Color(0.10, 0.11, 0.14), Color(0.38, 0.96, 0.55) if can_call else Color(0.35, 0.38, 0.44), 2.2)
	var call_lbl: String = "⚔ CHAMAR CEDO (+G$)" if can_call else "ONDA EM CURSO"
	draw_string(font, Vector2(BTN_CALL_EARLY.position.x + 16, BTN_CALL_EARLY.position.y + 40), call_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.94, 1.0, 0.95))


func draw_tower_panel(font: Font, t: Dictionary) -> void:
	draw_medieval_box(PANEL_UPGRADE, Color(0.09, 0.11, 0.16, 0.97), Color(0.86, 0.70, 0.28), 2.5)

	draw_medieval_box(BTN_CLOSE_UPGRADE, Color(0.38, 0.14, 0.16), Color(1.0, 0.45, 0.45), 1.8)
	draw_string(font, Vector2(BTN_CLOSE_UPGRADE.position.x + 14, BTN_CLOSE_UPGRADE.position.y + 26), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.92, 0.92))

	var def: Dictionary = TOWER_DEFS[t["type"]]
	var lvl: int = int(t["level"])
	draw_string(font, Vector2(70, 136), "%s — Nível %d" % [def["name"], lvl], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1.0, 0.92, 0.55))
	draw_string(font, Vector2(70, 168), "Dano: %d   |   Alcance: %d" % [int(round(float(t["damage"]))), int(round(float(t["range"])))], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.75, 0.88, 1.0))

	if lvl == 1:
		var cost: int = get_upgrade_cost(t)
		draw_medieval_box(BTN_UPGRADE_MAIN, Color(0.14, 0.34, 0.20), Color(0.35, 1.0, 0.55), 2.0)
		draw_string(font, Vector2(BTN_UPGRADE_MAIN.position.x + 18, BTN_UPGRADE_MAIN.position.y + 34), "EVOLUIR (G$%d)" % cost, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.95, 1.0, 0.95))
	elif lvl == 2:
		var scost: int = get_upgrade_cost(t)
		draw_medieval_box(BTN_SPEC_A, Color(0.14, 0.22, 0.36), Color(0.45, 0.82, 1.0), 2.0)
		draw_string(font, Vector2(BTN_SPEC_A.position.x + 12, BTN_SPEC_A.position.y + 28), "%s (G$%d)" % [def["spec_a"][0], scost], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.9, 0.35))
		draw_string(font, Vector2(BTN_SPEC_A.position.x + 12, BTN_SPEC_A.position.y + 52), def["spec_a"][1], HORIZONTAL_ALIGNMENT_LEFT, 245, 12, Color(0.85, 0.92, 1.0))

		draw_medieval_box(BTN_SPEC_B, Color(0.24, 0.16, 0.34), Color(0.82, 0.52, 1.0), 2.0)
		draw_string(font, Vector2(BTN_SPEC_B.position.x + 12, BTN_SPEC_B.position.y + 28), "%s (G$%d)" % [def["spec_b"][0], scost], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.9, 0.35))
		draw_string(font, Vector2(BTN_SPEC_B.position.x + 12, BTN_SPEC_B.position.y + 52), def["spec_b"][1], HORIZONTAL_ALIGNMENT_LEFT, 245, 12, Color(0.92, 0.85, 1.0))
	else:
		var sname: String = def["spec_a"][0] if t["spec"] == "A" else def["spec_b"][0]
		draw_string(font, Vector2(70, 215), "Especialização Ativa: %s" % sname, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.88, 0.3))

	var move_ready: bool = relocate_cooldown <= 0.0
	draw_medieval_box(BTN_RELOCATE_TOWER, Color(0.12, 0.28, 0.38) if move_ready else Color(0.14, 0.15, 0.18), Color(0.35, 0.92, 1.0) if move_ready else Color(0.4, 0.42, 0.48), 2.0)
	var move_txt: String = "MOVER TORRE" if move_ready else "MOVER (%.1fs)" % relocate_cooldown
	draw_string(font, Vector2(BTN_RELOCATE_TOWER.position.x + 16, BTN_RELOCATE_TOWER.position.y + 34), move_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.92, 0.98, 1.0))

	var refund: int = int(round(float(t["invested"]) * 0.75))
	draw_medieval_box(BTN_SELL_TOWER, Color(0.34, 0.14, 0.14), Color(1.0, 0.42, 0.42), 2.0)
	draw_string(font, Vector2(BTN_SELL_TOWER.position.x + 14, BTN_SELL_TOWER.position.y + 34), "VENDER +G$%d" % refund, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.9, 0.9))


func draw_orc_entrance_banner(font: Font) -> void:
	draw_rect(Rect2(0, 74, VIEW_W, 550), Color(0.02, 0.02, 0.04, 0.65), true)
	var col: Color = entrance_data.get("color", Color(1.0, 0.45, 0.2))
	var banner: Rect2 = Rect2(140, 225, 1000, 240)
	draw_medieval_box(banner, Color(0.08, 0.07, 0.11, 0.97), col, 3.5)

	var pc: Vector2 = Vector2(265, 345)
	draw_circle(pc, 72.0, Color(col.r * 0.3, col.g * 0.3, col.b * 0.3, 0.9))
	draw_arc(pc, 72.0, 0.0, TAU, 36, col, 3.5)
	var portrait_key: String = "enemy_" + str(entrance_data.get("kind", "orc_scout"))
	if art_textures.has(portrait_key):
		draw_texture_rect(art_textures[portrait_key], Rect2(pc.x - 56, pc.y - 56, 112, 112), false)

	draw_string(font, Vector2(365, 268), entrance_data.get("badge", "NOVA AMEAÇA"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col)
	draw_string(font, Vector2(365, 308), entrance_data.get("name", "ORC"), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1.0, 0.98, 0.95))
	draw_string(font, Vector2(365, 348), "PODER: " + entrance_data.get("power", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.86, 0.32))
	draw_string(font, Vector2(365, 384), entrance_data.get("tip", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.75, 0.92, 1.0))
	draw_string(font, Vector2(365, 434), "[ TOQUE NA TELA PARA PULAR ]", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.75, 0.78, 0.85))


func draw_blessing_overlay(font: Font) -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.03, 0.04, 0.07, 0.84), true)
	draw_string(font, Vector2(410, 160), "ESCOLHA UMA BÊNÇÃO DA FENDA", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(1.0, 0.88, 0.35))
	for i in range(blessing_choices.size()):
		var b: Dictionary = blessing_choices[i]
		var card: Rect2 = Rect2(140 + i * 345, 220, 310, 260)
		draw_medieval_box(card, Color(0.10, 0.14, 0.22), Color(0.86, 0.72, 0.28), 2.8)
		draw_string(font, Vector2(card.position.x + 22, card.position.y + 52), b["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1.0, 0.9, 0.4))
		draw_string(font, Vector2(card.position.x + 22, card.position.y + 105), b["desc"], HORIZONTAL_ALIGNMENT_LEFT, 266, 16, Color(0.88, 0.94, 1.0))
		draw_string(font, Vector2(card.position.x + 22, card.position.y + 225), "TOQUE PARA ATIVAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.4, 1.0, 0.65))


func draw_end_overlay(font: Font) -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.03, 0.04, 0.07, 0.86), true)
	var is_win: bool = (game_state == STATE_VICTORY)
	var title: String = "VITÓRIA NA ARENA!" if is_win else "A BASE FOI ROMPIDA!"
	var col: Color = Color(0.35, 1.0, 0.55) if is_win else Color(1.0, 0.38, 0.38)
	draw_string(font, Vector2(455, 260), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, col)
	draw_string(font, Vector2(465, 320), "Onda Alcançada: %d   |   Fragmentos: %d" % [current_wave, save_manager.get_shards()], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.92, 0.95, 1.0))

	var btn_menu: Rect2 = Rect2(360, 440, 250, 68)
	var btn_second: Rect2 = Rect2(650, 440, 270, 68)
	draw_medieval_box(btn_menu, Color(0.14, 0.18, 0.25), Color(0.76, 0.64, 0.30), 2.4)
	draw_string(font, Vector2(btn_menu.position.x + 48, btn_menu.position.y + 42), "MENU INICIAL", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.95, 0.97, 1.0))

	draw_medieval_box(btn_second, Color(0.14, 0.34, 0.20), Color(0.35, 1.0, 0.55), 2.4)
	var sec_lbl: String = "MODO INFINITO" if is_win else "JOGAR NOVAMENTE"
	draw_string(font, Vector2(btn_second.position.x + 44, btn_second.position.y + 42), sec_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.95, 1.0, 0.95))


func draw_menu_screen(font: Font) -> void:
	var g_key: String = "ground_%d" % selected_world
	if art_textures.has(g_key):
		var g_tex: Texture2D = art_textures[g_key]
		for ty in range(0, int(VIEW_H), 128):
			for tx in range(0, int(VIEW_W), 128):
				draw_texture(g_tex, Vector2(float(tx), float(ty)))
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.03, 0.04, 0.07, 0.72), true)

	draw_string(font, Vector2(80, 86), "GUARDIAN RIFT TD — V4.0", HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(1.0, 0.88, 0.35))
	draw_string(font, Vector2(80, 122), "Edição Visual Completa: Terreno Texturizado, Sprites HD & HUD Medieval", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.82, 0.88, 0.96))

	var frag_box: Rect2 = Rect2(945, 56, 255, 52)
	draw_medieval_box(frag_box, Color(0.11, 0.14, 0.20), Color(0.88, 0.72, 0.28), 2.0)
	draw_string(font, Vector2(frag_box.position.x + 22, frag_box.position.y + 34), "✦ Fragmentos: %d" % save_manager.get_shards(), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.48, 0.94, 1.0))

	for i in range(WORLDS.size()):
		var w: Dictionary = WORLDS[i]
		var card: Rect2 = Rect2(80 + i * 285, 200, 265, 250)
		var is_sel: bool = (selected_world == i)
		draw_medieval_box(card, Color(0.14, 0.22, 0.30) if is_sel else Color(0.10, 0.13, 0.19), Color(1.0, 0.88, 0.3) if is_sel else w["accent"], 3.2 if is_sel else 2.0)

		var preview_rect: Rect2 = Rect2(card.position.x + 16, card.position.y + 16, 233, 64)
		var bg_k: String = "ground_%d" % i
		if art_textures.has(bg_k):
			draw_texture_rect(art_textures[bg_k], preview_rect, true)
		var tr_k: String = "tree_%d" % i
		if art_textures.has(tr_k):
			draw_texture_rect(art_textures[tr_k], Rect2(preview_rect.position.x + 18, preview_rect.position.y + 8, 48, 48), false)
			draw_texture_rect(art_textures[tr_k], Rect2(preview_rect.position.x + 165, preview_rect.position.y + 10, 44, 44), false)
		draw_rect(preview_rect, Color(0.82, 0.68, 0.28), false, 1.5)

		draw_string(font, Vector2(card.position.x + 16, card.position.y + 108), w["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.98, 0.96, 0.88))
		draw_string(font, Vector2(card.position.x + 16, card.position.y + 136), w["subtitle"], HORIZONTAL_ALIGNMENT_LEFT, 233, 13, Color(0.78, 0.86, 0.95))
		draw_string(font, Vector2(card.position.x + 16, card.position.y + 228), "Recorde: Onda %d" % save_manager.get_best_wave(i), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, w["accent"])

	var btn_play: Rect2 = Rect2(370, 505, 260, 74)
	var btn_forge: Rect2 = Rect2(660, 505, 250, 74)
	draw_medieval_box(btn_play, Color(0.14, 0.38, 0.22), Color(0.38, 1.0, 0.56), 3.0)
	draw_string(font, Vector2(btn_play.position.x + 36, btn_play.position.y + 45), "⚔ INICIAR BATALHA", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.96, 1.0, 0.96))

	draw_medieval_box(btn_forge, Color(0.24, 0.18, 0.10), Color(1.0, 0.84, 0.30), 3.0)
	draw_string(font, Vector2(btn_forge.position.x + 42, btn_forge.position.y + 45), "⚒ FORJA ARCANA", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(1.0, 0.92, 0.75))


func draw_forge_screen(font: Font) -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.06, 0.07, 0.11), true)
	var btn_back: Rect2 = Rect2(40, 24, 150, 52)
	draw_medieval_box(btn_back, Color(0.14, 0.18, 0.26), Color(0.82, 0.68, 0.28), 2.0)
	draw_string(font, Vector2(btn_back.position.x + 34, btn_back.position.y + 33), "VOLTAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.95, 0.97, 1.0))

	draw_string(font, Vector2(230, 58), "FORJA ARCANA — MELHORIAS PERMANENTES", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1.0, 0.86, 0.32))
	draw_string(font, Vector2(970, 58), "✦ Fragmentos: %d" % save_manager.get_shards(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.45, 0.95, 1.0))

	for i in range(FORGE_ITEMS.size()):
		var item: Dictionary = FORGE_ITEMS[i]
		var col_idx: int = i % 2
		var row_idx: int = i / 2
		var rect: Rect2 = Rect2(70 + col_idx * 580, 120 + row_idx * 135, 550, 118)
		var lvl: int = save_manager.get_forge_level(item["key"])
		var cost: int = int(item["base_cost"]) * (lvl + 1)
		var maxed: bool = lvl >= 5

		draw_medieval_box(rect, Color(0.10, 0.14, 0.21), Color(1.0, 0.85, 0.3) if maxed else Color(0.76, 0.62, 0.28), 2.2)
		draw_string(font, Vector2(rect.position.x + 20, rect.position.y + 36), "%s  (Nv. %d/5)" % [item["name"], lvl], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.96, 0.98, 1.0))
		draw_string(font, Vector2(rect.position.x + 20, rect.position.y + 68), item["desc"], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.75, 0.85, 0.95))
		var cost_lbl: String = "MÁXIMO" if maxed else "MELHORAR: %d Fragmentos" % cost
		var cost_col: Color = Color(0.4, 1.0, 0.6) if maxed else (Color(1.0, 0.88, 0.3) if save_manager.get_shards() >= cost else Color(0.65, 0.68, 0.75))
		draw_string(font, Vector2(rect.position.x + 20, rect.position.y + 98), cost_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, cost_col)
