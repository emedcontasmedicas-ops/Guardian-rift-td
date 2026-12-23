extends Node2D

# ==============================================================================
# GUARDIAN RIFT TD - V3.0 COMPLETE EDITION (Fantasia Arcana & Imersao Total)
# 4 Mundos (incl. Santuario da Tempestade com Chuva, Pingos d'Agua e Raios),
# Sons reais de animais/ambientes/combate (.wav), Especializacoes Nv.3,
# Combo Elemental Estilhacar, Bencaos Roguelike, Magias Touch e Forja Salva.
# ==============================================================================

const SaveManagerScript = preload("res://scripts/SaveManager.gd")
const SoundManagerScript = preload("res://scripts/SoundManager.gd")

const VIEW_W: float = 1280.0
const VIEW_H: float = 720.0

# Retangulos do HUD de Combate
const BTN_GUARDIAN: Rect2 = Rect2(14, 10, 118, 56)
const BTN_ARCHER: Rect2 = Rect2(138, 10, 118, 56)
const BTN_MYSTIC: Rect2 = Rect2(262, 10, 118, 56)

const BTN_SPEED: Rect2 = Rect2(818, 12, 62, 52)
const BTN_PAUSE: Rect2 = Rect2(886, 12, 68, 52)
const BTN_RAIN: Rect2 = Rect2(960, 12, 76, 52)
const BTN_MUTE: Rect2 = Rect2(1042, 12, 56, 52)
const BTN_MENU_BACK: Rect2 = Rect2(1104, 12, 64, 52)
const BTN_START_WAVE: Rect2 = Rect2(1174, 12, 94, 52)

# Barra Inferior (Magias + Heroi + Info)
const BTN_SPELL_METEOR: Rect2 = Rect2(16, 636, 195, 68)
const BTN_SPELL_OVERCHARGE: Rect2 = Rect2(222, 636, 205, 68)
const BTN_HERO_MOVE: Rect2 = Rect2(438, 636, 170, 68)
const BTN_CALL_EARLY: Rect2 = Rect2(1038, 636, 226, 68)

# Painel de Upgrade / Especializacao
const PANEL_UPGRADE: Rect2 = Rect2(56, 106, 560, 310)
const BTN_CLOSE_UPGRADE: Rect2 = Rect2(564, 116, 40, 40)
const BTN_UPGRADE_MAIN: Rect2 = Rect2(78, 342, 240, 54)
const BTN_SELL_TOWER: Rect2 = Rect2(334, 342, 165, 54)
const BTN_SPEC_A: Rect2 = Rect2(78, 250, 248, 80)
const BTN_SPEC_B: Rect2 = Rect2(342, 250, 248, 80)

# Paineis de Bencao e Forja / Menu
const BTN_MENU_PLAY: Rect2 = Rect2(455, 588, 370, 74)
const BTN_MENU_MODE: Rect2 = Rect2(120, 594, 295, 62)
const BTN_MENU_FORGE: Rect2 = Rect2(865, 594, 295, 62)
const BTN_MENU_MUTE: Rect2 = Rect2(1156, 22, 102, 44)
const BTN_CLOSE_MODAL: Rect2 = Rect2(1080, 106, 44, 44)
const BTN_RESTART: Rect2 = Rect2(390, 480, 235, 60)
const BTN_TO_MENU: Rect2 = Rect2(655, 480, 235, 60)

var save_mgr: Node
var sound_mgr: Node
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Estado Global
var screen_state: String = "menu" # "menu" ou "playing"
var modal_state: String = "" # "", "upgrade", "blessing", "forge", "gameover"
var selected_biome: int = 3 # Comeca destacando o novo Santuario da Tempestade!
var infinite_mode: bool = false
var game_speed: float = 1.0
var is_paused: bool = false
var weather_rain: bool = true

# Variaveis da Partida
var gold: int = 500
var lives: int = 20
var max_lives: int = 20
var wave: int = 0
var wave_active: bool = false
var spawn_left: int = 0
var spawn_timer: float = 0.0
var boss_wave: bool = false
var total_kills: int = 0
var shards_earned_run: int = 0

var selected_tower: String = "guardian"
var selected_tower_index: int = -1
var active_tool: String = "build" # "build", "meteor", "move_hero"
var hover_pos: Vector2 = Vector2(-1000, -1000)

# Temporizadores e Efeitos de Tela
var time_elapsed: float = 0.0
var shake_amount: float = 0.0
var lightning_flash: float = 0.0
var lightning_timer: float = 3.2
var overcharge_timer: float = 0.0
var meteor_cd: float = 0.0
var meteor_max_cd: float = 14.0
var overcharge_cd: float = 0.0
var overcharge_max_cd: float = 18.0

# Entidades
var current_path: Array = []
var enemies: Array = []
var towers: Array = []
var projectiles: Array = []
var beams: Array = []
var particles: Array = []
var shockwaves: Array = []
var floating_texts: Array = []
var lightning_bolts: Array = []
var raindrops: Array = []
var rain_splashes: Array = []
var ambient_motes: Array = []
var biome_props: Array = []
var puddles: Array = []
var blessing_choices: Array = []

# Modificadores de Bencaos Roguelike da Partida
var mods: Dictionary = {
	"dmg_mult": 1.0,
	"rate_mult": 1.0,
	"range_mult": 1.0,
	"crit_chance": 0.14,
	"crit_gold": 0,
	"gold_mult": 1.0,
	"extra_chains": 0,
	"shatter_bonus": 0.35,
	"slow_bonus": 0.0,
	"spell_cd_mult": 1.0
}

# Heroi Paladino (Guardiao da Fenda - Reposicionavel com 1 Toque!)
var hero: Dictionary = {
	"pos": Vector2(640, 360),
	"target_pos": Vector2(640, 360),
	"hp": 320.0,
	"max_hp": 320.0,
	"damage": 48.0,
	"cooldown": 0.0,
	"respawn": 0.0,
	"swing": 0.0
}

# Definicoes dos 4 Biomas / Mundos
const BIOMES: Array = [
	{
		"name": "Ruinas do Crepusculo",
		"sub": "Floresta Noturna - Corujas e Lobos",
		"bg": Color(0.055, 0.095, 0.105),
		"bg_dark": Color(0.035, 0.06, 0.075),
		"road_outer": Color(0.15, 0.17, 0.18),
		"road_inner": Color(0.28, 0.27, 0.24),
		"accent": Color(0.30, 0.90, 0.85),
		"default_rain": false,
		"path": [
			Vector2(76, 360), Vector2(270, 360), Vector2(270, 178),
			Vector2(550, 178), Vector2(550, 505), Vector2(860, 505),
			Vector2(860, 295), Vector2(1176, 295)
		]
	},
	{
		"name": "Cidadela de Cristal Gelido",
		"sub": "Fortaleza de Gelo - Vento e Lobos",
		"bg": Color(0.065, 0.11, 0.175),
		"bg_dark": Color(0.035, 0.06, 0.115),
		"road_outer": Color(0.16, 0.26, 0.38),
		"road_inner": Color(0.32, 0.44, 0.56),
		"accent": Color(0.45, 0.88, 1.0),
		"default_rain": false,
		"path": [
			Vector2(76, 215), Vector2(360, 215), Vector2(360, 495),
			Vector2(660, 495), Vector2(660, 195), Vector2(935, 195),
			Vector2(935, 420), Vector2(1176, 420)
		]
	},
	{
		"name": "Forja do Abismo",
		"sub": "Caverna Vulcanica - Magma e Feras",
		"bg": Color(0.085, 0.062, 0.068),
		"bg_dark": Color(0.048, 0.032, 0.038),
		"road_outer": Color(0.22, 0.12, 0.10),
		"road_inner": Color(0.26, 0.22, 0.22),
		"accent": Color(1.0, 0.48, 0.15),
		"default_rain": false,
		"path": [
			Vector2(76, 470), Vector2(280, 470), Vector2(280, 225),
			Vector2(540, 225), Vector2(540, 455), Vector2(820, 455),
			Vector2(820, 200), Vector2(1010, 200), Vector2(1010, 345), Vector2(1176, 345)
		]
	},
	{
		"name": "Santuario da Tempestade",
		"sub": "Chuva, Pingos d'Agua, Raios e Sapos",
		"bg": Color(0.048, 0.075, 0.105),
		"bg_dark": Color(0.028, 0.045, 0.070),
		"road_outer": Color(0.13, 0.17, 0.21),
		"road_inner": Color(0.23, 0.26, 0.29),
		"accent": Color(0.55, 0.85, 1.0),
		"default_rain": true,
		"path": [
			Vector2(76, 390), Vector2(250, 390), Vector2(315, 205),
			Vector2(590, 205), Vector2(640, 495), Vector2(920, 495),
			Vector2(985, 290), Vector2(1176, 290)
		]
	}
]

const TOWER_DATA: Dictionary = {
	"guardian": {
		"name": "Guardiao", "cost": 70, "range": 132.0, "damage": 24.0, "rate": 0.92,
		"color": Color(0.25, 0.82, 1.0),
		"spec_a": {"id": "seismic", "name": "Martelo Sismico", "desc": "Explosao AoE + Atordoa + Estilhacar"},
		"spec_b": {"id": "altar", "name": "Altar de Guerra", "desc": "Aura dourada: +30% vel. torres vizinhas"}
	},
	"archer": {
		"name": "Arqueiro", "cost": 90, "range": 205.0, "damage": 30.0, "rate": 0.78,
		"color": Color(0.32, 0.95, 0.45),
		"spec_a": {"id": "volley", "name": "Chuva de Flechas", "desc": "Dispara 3 flechas rapidas simultaneas"},
		"spec_b": {"id": "ballista", "name": "Balista Perfurante", "desc": "Tiro longo perfurante + Estilhacar"}
	},
	"mystic": {
		"name": "Mistico", "cost": 110, "range": 165.0, "damage": 20.0, "rate": 0.68,
		"color": Color(0.82, 0.42, 1.0),
		"spec_a": {"id": "storm", "name": "Tempestade Arcana", "desc": "Raio em cadeia salta entre 4 alvos"},
		"spec_b": {"id": "frost", "name": "Obelisco de Gelo", "desc": "Congela area (-48% vel.) p/ Estilhacar"}
	}
}

const BLESSINGS_POOL: Array = [
	{"id": "dmg", "title": "Furia das Runas", "desc": "+22% Dano em todas as torres", "color": Color(1.0, 0.45, 0.35)},
	{"id": "rate", "title": "Ventos Arcanos", "desc": "+18% Velocidade de ataque", "color": Color(0.35, 0.95, 0.65)},
	{"id": "crit", "title": "Olho Elfico", "desc": "+14% Chance de Critico e +4 Ouro/Crit", "color": Color(1.0, 0.88, 0.28)},
	{"id": "chain", "title": "Condutor da Fenda", "desc": "Raios do Mistico saltam +2 alvos", "color": Color(0.82, 0.45, 1.0)},
	{"id": "shatter", "title": "Cristal Quebrado", "desc": "Combo Estilhacar causa +45% dano extra", "color": Color(0.35, 0.90, 1.0)},
	{"id": "gold", "title": "Tesouro dos Guardioes", "desc": "+30% Ouro por abates e +120 Ouro agora", "color": Color(1.0, 0.82, 0.25)},
	{"id": "range", "title": "Torres Elevadas", "desc": "+16% Alcance em todas as torres", "color": Color(0.45, 0.85, 0.55)},
	{"id": "spells", "title": "Mestre dos Feiticos", "desc": "-25% Recarga do Meteoro e Sobrecarga", "color": Color(1.0, 0.55, 0.22)},
	{"id": "heal", "title": "Bencao do Santuario", "desc": "+4 Vidas na Base e cura total do Heroi", "color": Color(0.35, 0.95, 0.45)}
]

const FORGE_ITEMS: Array = [
	{"key": "start_gold", "name": "Cofre de Guerra", "desc": "+55 Ouro inicial por nivel"},
	{"key": "tower_dmg", "name": "Runas Afiadas", "desc": "+8% Dano permanente das torres"},
	{"key": "crit_chance", "name": "Mira Ancestral", "desc": "+4% Chance de Critico permanente"},
	{"key": "base_lives", "name": "Muralha Reforcada", "desc": "+3 Vidas extras na Base"},
	{"key": "spell_cd", "name": "Foco da Fenda", "desc": "-8% Recarga das magias taticas"}
]


func _ready() -> void:
	rng.randomize()

	save_mgr = SaveManagerScript.new()
	add_child(save_mgr)
	save_mgr.load_data()

	sound_mgr = SoundManagerScript.new()
	add_child(sound_mgr)
	sound_mgr.set_muted(bool(save_mgr.data["muted"]))

	_setup_biome_visuals(selected_biome)
	sound_mgr.set_biome_ambient(selected_biome, weather_rain)
	queue_redraw()


func _setup_biome_visuals(biome_idx: int) -> void:
	selected_biome = clampi(biome_idx, 0, BIOMES.size() - 1)
	var b: Dictionary = BIOMES[selected_biome]
	current_path = b["path"]
	weather_rain = bool(b["default_rain"])

	# Gera decoracoes estaticas (ruinas, cristais, lava, pocas) fora da estrada
	biome_props.clear()
	puddles.clear()
	var prop_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	prop_rng.seed = 1000 + selected_biome * 777

	for i in range(28):
		var px: float = prop_rng.randf_range(55.0, VIEW_W - 65.0)
		var py: float = prop_rng.randf_range(108.0, 590.0)
		var p: Vector2 = Vector2(px, py)
		if not is_on_path(p, 58.0):
			biome_props.append({
				"pos": p,
				"size": prop_rng.randf_range(12.0, 26.0),
				"kind": prop_rng.randi() % 3,
				"phase": prop_rng.randf_range(0.0, TAU)
			})

	# Pocas d'agua para reflexo e pingos de chuva!
	for i in range(18):
		var px2: float = prop_rng.randf_range(95.0, VIEW_W - 115.0)
		var py2: float = prop_rng.randf_range(118.0, 585.0)
		puddles.append({
			"pos": Vector2(px2, py2),
			"rx": prop_rng.randf_range(24.0, 54.0),
			"ry": prop_rng.randf_range(11.0, 22.0)
		})

	# Particulas ambientais (vagalumes, neve ou brasas)
	ambient_motes.clear()
	for i in range(42):
		ambient_motes.append({
			"pos": Vector2(rng.randf_range(20.0, VIEW_W - 20.0), rng.randf_range(90.0, 610.0)),
			"vel": Vector2(rng.randf_range(-16.0, 16.0), rng.randf_range(-14.0, 14.0)),
			"size": rng.randf_range(2.0, 4.2),
			"phase": rng.randf_range(0.0, TAU)
		})

	# Gotas de chuva (140 faixas diagonais rapidas)
	raindrops.clear()
	for i in range(145):
		raindrops.append({
			"pos": Vector2(rng.randf_range(0.0, VIEW_W + 180.0), rng.randf_range(0.0, VIEW_H)),
			"speed": rng.randf_range(580.0, 880.0),
			"len": rng.randf_range(14.0, 28.0),
			"alpha": rng.randf_range(0.24, 0.58)
		})
	rain_splashes.clear()
	lightning_bolts.clear()
	lightning_flash = 0.0
	lightning_timer = rng.randf_range(2.4, 5.2)


func _start_new_run() -> void:
	screen_state = "playing"
	modal_state = ""
	is_paused = false
	game_speed = 1.0
	active_tool = "build"
	selected_tower = "guardian"
	selected_tower_index = -1

	_setup_biome_visuals(selected_biome)
	sound_mgr.set_biome_ambient(selected_biome, weather_rain)

	# Aplica melhorias permanentes da Forja
	var f_gold: int = save_mgr.get_forge_level("start_gold")
	var f_dmg: int = save_mgr.get_forge_level("tower_dmg")
	var f_crit: int = save_mgr.get_forge_level("crit_chance")
	var f_lives: int = save_mgr.get_forge_level("base_lives")
	var f_cd: int = save_mgr.get_forge_level("spell_cd")

	gold = 340 + f_gold * 55
	max_lives = 20 + f_lives * 3
	lives = max_lives
	wave = 0
	wave_active = false
	spawn_left = 0
	spawn_timer = 0.0
	boss_wave = false
	total_kills = 0
	shards_earned_run = 0

	mods = {
		"dmg_mult": 1.0 + float(f_dmg) * 0.08,
		"rate_mult": 1.0,
		"range_mult": 1.0,
		"crit_chance": 0.14 + float(f_crit) * 0.04,
		"crit_gold": 0,
		"gold_mult": 1.0,
		"extra_chains": 0,
		"shatter_bonus": 0.35,
		"slow_bonus": 0.0,
		"spell_cd_mult": maxf(0.55, 1.0 - float(f_cd) * 0.08)
	}

	enemies.clear()
	towers.clear()
	projectiles.clear()
	beams.clear()
	particles.clear()
	shockwaves.clear()
	floating_texts.clear()

	overcharge_timer = 0.0
	meteor_cd = 0.0
	overcharge_cd = 0.0

	var mid_pt: Vector2 = current_path[int(current_path.size() / 2)]
	hero["pos"] = mid_pt + Vector2(0, -18)
	hero["target_pos"] = hero["pos"]
	hero["max_hp"] = 320.0
	hero["hp"] = 320.0
	hero["damage"] = 48.0
	hero["cooldown"] = 0.0
	hero["respawn"] = 0.0
	hero["swing"] = 0.0

	add_floating_text(Vector2(VIEW_W * 0.5, 145), "Defenda o Santuario! Posicione suas torres", Color(0.55, 0.92, 1.0), 2.4)


func _process(delta: float) -> void:
	time_elapsed += delta
	shake_amount = maxf(0.0, shake_amount - delta * 26.0)
	lightning_flash = maxf(0.0, lightning_flash - delta * 2.6)

	# Clima, chuva, pingos d'agua e raios continuam vivos no menu e na batalha!
	_update_atmosphere(delta)

	if screen_state != "playing":
		queue_redraw()
		return

	if is_paused or modal_state == "blessing" or modal_state == "gameover":
		_update_visual_fx(delta * 0.35)
		queue_redraw()
		return

	var sim_dt: float = delta * game_speed
	overcharge_timer = maxf(0.0, overcharge_timer - sim_dt)
	meteor_cd = maxf(0.0, meteor_cd - sim_dt)
	overcharge_cd = maxf(0.0, overcharge_cd - sim_dt)

	_update_spawning(sim_dt)
	_update_hero(sim_dt)
	_update_enemies(sim_dt)
	_update_towers(sim_dt)
	_update_projectiles(sim_dt)
	_update_visual_fx(sim_dt)

	queue_redraw()


func _update_atmosphere(delta: float) -> void:
	# Particulas especificas do bioma (vagalumes, neve ou brasas)
	for m in ambient_motes:
		var pos: Vector2 = m["pos"]
		var vel: Vector2 = m["vel"]
		if selected_biome == 1:
			# Neve caindo na diagonal
			pos += Vector2(-32.0 + sin(time_elapsed * 1.5 + float(m["phase"])) * 18.0, 56.0) * delta
		elif selected_biome == 2:
			# Brasas subindo devagar
			pos += Vector2(sin(time_elapsed * 2.2 + float(m["phase"])) * 22.0, -44.0) * delta
		else:
			# Vagalumes suaves
			pos += (vel + Vector2(sin(time_elapsed + float(m["phase"])) * 10.0, cos(time_elapsed * 0.8 + float(m["phase"])) * 10.0)) * delta

		if pos.x < 10.0:
			pos.x = VIEW_W - 15.0
		elif pos.x > VIEW_W - 10.0:
			pos.x = 15.0
		if pos.y < 88.0:
			pos.y = 605.0
		elif pos.y > 610.0:
			pos.y = 90.0
		m["pos"] = pos

	# Sistema completo de CHUVA + PINGOS D'AGUA + RAIOS CAINDO
	if weather_rain:
		var wind_dx: float = -165.0
		for r in raindrops:
			var rpos: Vector2 = r["pos"]
			var spd: float = float(r["speed"])
			rpos += Vector2(wind_dx, spd) * delta
			if rpos.y > VIEW_H or rpos.x < -30.0:
				# Spawna pingo d'agua (ondulacao concentrica) ao atingir o chao!
				if rpos.y > 95.0 and rpos.y < 618.0 and rng.randf() < 0.24:
					rain_splashes.append({
						"pos": Vector2(clampf(rpos.x, 30.0, VIEW_W - 30.0), clampf(rpos.y, 100.0, 610.0)),
						"life": 0.42,
						"max_life": 0.42,
						"max_r": rng.randf_range(9.0, 20.0)
					})
				rpos = Vector2(rng.randf_range(0.0, VIEW_W + 220.0), rng.randf_range(-80.0, 0.0))
			r["pos"] = rpos

		# Pingos extras nas pocas para deixar a agua super viva
		if rng.randf() < delta * 14.0 and not puddles.is_empty():
			var pd: Dictionary = puddles[rng.randi() % puddles.size()]
			var ppos: Vector2 = pd["pos"] + Vector2(rng.randf_range(-float(pd["rx"]) * 0.65, float(pd["rx"]) * 0.65), rng.randf_range(-float(pd["ry"]) * 0.55, float(pd["ry"]) * 0.55))
			rain_splashes.append({"pos": ppos, "life": 0.52, "max_life": 0.52, "max_r": rng.randf_range(13.0, 25.0)})

		# Raios naturais caindo do ceu com trovao sincronizado!
		lightning_timer -= delta
		if lightning_timer <= 0.0:
			lightning_timer = rng.randf_range(5.2, 10.8)
			_trigger_storm_lightning()

	for i in range(rain_splashes.size() - 1, -1, -1):
		var sp: Dictionary = rain_splashes[i]
		sp["life"] = float(sp["life"]) - delta
		if float(sp["life"]) <= 0.0:
			rain_splashes.remove_at(i)

	for i in range(lightning_bolts.size() - 1, -1, -1):
		var lb: Dictionary = lightning_bolts[i]
		lb["life"] = float(lb["life"]) - delta
		if float(lb["life"]) <= 0.0:
			lightning_bolts.remove_at(i)


func _trigger_storm_lightning() -> void:
	var strike_pos: Vector2 = Vector2(rng.randf_range(120.0, VIEW_W - 120.0), rng.randf_range(135.0, 565.0))
	var close_strike: bool = rng.randf() < 0.72

	# Se houver inimigos em combate, 45% de chance do raio cair perto da horda!
	if screen_state == "playing" and not enemies.is_empty() and rng.randf() < 0.45:
		var pick_e: Dictionary = enemies[rng.randi() % enemies.size()]
		strike_pos = pick_e["pos"] + Vector2(rng.randf_range(-42.0, 42.0), rng.randf_range(-42.0, 42.0))
		close_strike = true

	var pts: Array = _build_jagged_bolt(Vector2(strike_pos.x + rng.randf_range(-110.0, 110.0), 76.0), strike_pos, 9)
	var branch: Array = []
	if pts.size() >= 5:
		var mid_b: Vector2 = pts[4]
		branch = _build_jagged_bolt(mid_b, mid_b + Vector2(rng.randf_range(-85.0, 85.0), rng.randf_range(55.0, 110.0)), 4)

	lightning_bolts.append({
		"pts": pts,
		"branch": branch,
		"impact": strike_pos,
		"life": 0.48,
		"max_life": 0.48
	})
	lightning_flash = 0.65 if close_strike else 0.30
	if close_strike:
		shake_amount = maxf(shake_amount, 7.5)
		shockwaves.append({"pos": strike_pos, "r": 10.0, "max_r": 85.0, "color": Color(0.68, 0.90, 1.0), "life": 0.34, "max_life": 0.34})
		_spawn_particles(strike_pos, Color(0.75, 0.95, 1.0), 14, 150.0)

	sound_mgr.play_thunder(close_strike)

	# Dano eletrico ambiental se atingir monstros durante a batalha!
	if screen_state == "playing" and not is_paused and modal_state == "":
		var hit_any: bool = false
		for e in enemies.duplicate():
			if enemies.has(e) and Vector2(e["pos"]).distance_to(strike_pos) <= 82.0:
				hit_any = true
				var zap_dmg: float = 26.0 + float(wave) * 5.0
				_damage_enemy(e, zap_dmg, Color(0.72, 0.94, 1.0), false, false, false)
				e["stun"] = maxf(float(e["stun"]), 0.45)
		if hit_any:
			add_floating_text(strike_pos + Vector2(0, -18), "RAIO!", Color(0.75, 0.95, 1.0), 0.95)


func _build_jagged_bolt(a: Vector2, b: Vector2, segs: int) -> Array:
	var pts: Array = [a]
	var perp: Vector2 = (b - a).orthogonal().normalized()
	for i in range(1, segs):
		var t: float = float(i) / float(segs)
		var base_p: Vector2 = a.lerp(b, t)
		var jitter: float = rng.randf_range(-28.0, 28.0)
		pts.append(base_p + perp * jitter)
	pts.append(b)
	return pts


func _input(event: InputEvent) -> void:
	if screen_state == "playing":
		if event.is_action_pressed("pause_toggle") and modal_state == "":
			is_paused = not is_paused
			sound_mgr.play_sfx("sfx_ui_click", -8.0)
			return
		if event.is_action_pressed("ability") and modal_state == "":
			_cast_overcharge()
			return

	var local_event: InputEvent = make_input_local(event)

	if local_event is InputEventMouseMotion:
		hover_pos = local_event.position

	if local_event is InputEventScreenTouch and local_event.device != InputEvent.DEVICE_ID_EMULATION:
		if local_event.pressed:
			_handle_tap(local_event.position)
		return

	if local_event is InputEventMouseButton and local_event.device != InputEvent.DEVICE_ID_EMULATION:
		if local_event.button_index == MOUSE_BUTTON_RIGHT and local_event.pressed:
			modal_state = ""
			active_tool = "build"
			return
		if local_event.button_index == MOUSE_BUTTON_LEFT and local_event.pressed:
			_handle_tap(local_event.position)


func _handle_tap(p: Vector2) -> void:
	if screen_state == "menu":
		_handle_menu_tap(p)
		return

	# Modais abertos tem prioridade
	if modal_state == "gameover":
		if BTN_RESTART.has_point(p):
			sound_mgr.play_sfx("sfx_ui_click", -6.0)
			_start_new_run()
		elif BTN_TO_MENU.has_point(p):
			sound_mgr.play_sfx("sfx_ui_click", -6.0)
			screen_state = "menu"
			modal_state = ""
		return

	if modal_state == "blessing":
		for i in range(blessing_choices.size()):
			var card: Rect2 = Rect2(140 + i * 340, 210, 315, 290)
			if card.has_point(p):
				_apply_blessing(blessing_choices[i])
				modal_state = ""
				return
		return

	if modal_state == "upgrade":
		if BTN_CLOSE_UPGRADE.has_point(p) or not PANEL_UPGRADE.has_point(p):
			modal_state = ""
			return
		if selected_tower_index >= 0 and selected_tower_index < towers.size():
			var t: Dictionary = towers[selected_tower_index]
			if int(t["level"]) == 2 and str(t["spec"]) == "":
				if BTN_SPEC_A.has_point(p):
					_upgrade_tower_spec("a")
					return
				if BTN_SPEC_B.has_point(p):
					_upgrade_tower_spec("b")
					return
			else:
				if BTN_UPGRADE_MAIN.has_point(p):
					_upgrade_tower_normal()
					return
			if BTN_SELL_TOWER.has_point(p):
				_sell_selected_tower()
				return
		return

	# HUD Superior
	if BTN_GUARDIAN.has_point(p):
		selected_tower = "guardian"
		active_tool = "build"
		sound_mgr.play_sfx("sfx_ui_click", -8.0)
		return
	if BTN_ARCHER.has_point(p):
		selected_tower = "archer"
		active_tool = "build"
		sound_mgr.play_sfx("sfx_ui_click", -8.0)
		return
	if BTN_MYSTIC.has_point(p):
		selected_tower = "mystic"
		active_tool = "build"
		sound_mgr.play_sfx("sfx_ui_click", -8.0)
		return
	if BTN_SPEED.has_point(p):
		game_speed = 2.0 if game_speed < 1.5 else 1.0
		sound_mgr.play_sfx("sfx_ui_click", -7.0)
		return
	if BTN_PAUSE.has_point(p):
		is_paused = not is_paused
		sound_mgr.play_sfx("sfx_ui_click", -7.0)
		return
	if BTN_RAIN.has_point(p):
		weather_rain = not weather_rain
		sound_mgr.set_biome_ambient(selected_biome, weather_rain)
		sound_mgr.play_sfx("sfx_ui_click", -7.0)
		return
	if BTN_MUTE.has_point(p):
		var new_mute: bool = not sound_mgr.muted
		sound_mgr.set_muted(new_mute)
		save_mgr.data["muted"] = new_mute
		save_mgr.save_data()
		return
	if BTN_MENU_BACK.has_point(p):
		sound_mgr.play_sfx("sfx_ui_click", -7.0)
		screen_state = "menu"
		modal_state = ""
		return
	if BTN_START_WAVE.has_point(p):
		_start_wave(false)
		return

	# HUD Inferior (Magias e Heroi)
	if BTN_SPELL_METEOR.has_point(p):
		if meteor_cd <= 0.0:
			active_tool = "build" if active_tool == "meteor" else "meteor"
			sound_mgr.play_sfx("sfx_ui_click", -7.0)
		else:
			add_floating_text(BTN_SPELL_METEOR.position + Vector2(90, -10), "Meteoro em recarga!", Color(1.0, 0.55, 0.35), 0.9)
		return
	if BTN_SPELL_OVERCHARGE.has_point(p):
		_cast_overcharge()
		return
	if BTN_HERO_MOVE.has_point(p):
		active_tool = "build" if active_tool == "move_hero" else "move_hero"
		sound_mgr.play_sfx("sfx_ui_click", -7.0)
		return
	if BTN_CALL_EARLY.has_point(p):
		if wave_active and spawn_left == 0:
			_start_wave(true)
		elif not wave_active:
			_start_wave(false)
		return

	# Interacao na Arena (y entre 82 e 624)
	if p.y > 82.0 and p.y < 624.0:
		if active_tool == "meteor":
			_cast_meteor_at(p)
			active_tool = "build"
			return

		if active_tool == "move_hero":
			hero["target_pos"] = Vector2(clampf(p.x, 45.0, VIEW_W - 45.0), clampf(p.y, 108.0, 595.0))
			shockwaves.append({"pos": hero["target_pos"], "r": 4.0, "max_r": 28.0, "color": Color(1.0, 0.88, 0.3), "life": 0.28, "max_life": 0.28})
			sound_mgr.play_sfx("sfx_ui_click", -7.0)
			active_tool = "build"
			return

		# Toque direto no Heroi ativa o modo de reposicionar
		if float(hero["respawn"]) <= 0.0 and p.distance_to(Vector2(hero["pos"])) <= 28.0:
			active_tool = "move_hero"
			add_floating_text(Vector2(hero["pos"]) + Vector2(0, -34), "Toque onde enviar o Heroi!", Color(1.0, 0.9, 0.35), 1.2)
			sound_mgr.play_sfx("sfx_ui_click", -7.0)
			return

		# Toque em uma torre existente abre painel de Upgrade / Especializacao
		for i in range(towers.size()):
			if p.distance_to(Vector2(towers[i]["pos"])) <= 34.0:
				selected_tower_index = i
				modal_state = "upgrade"
				sound_mgr.play_sfx("sfx_ui_click", -7.0)
				return

		# Caso contrario, constroi torre no ponto tocado
		_place_tower(p)


func _handle_menu_tap(p: Vector2) -> void:
	if modal_state == "forge":
		if BTN_CLOSE_MODAL.has_point(p):
			modal_state = ""
			sound_mgr.play_sfx("sfx_ui_click", -7.0)
			return
		for i in range(FORGE_ITEMS.size()):
			var row: Rect2 = Rect2(190, 190 + i * 82, 900, 68)
			if row.has_point(p):
				var key: String = str(FORGE_ITEMS[i]["key"])
				if save_mgr.buy_forge(key):
					sound_mgr.play_sfx("sfx_upgrade", -4.0)
					_vibrate(35)
				else:
					sound_mgr.play_sfx("sfx_ui_click", -10.0, 0.05, 0.7)
				return
		return

	if BTN_MENU_MUTE.has_point(p):
		var nm: bool = not sound_mgr.muted
		sound_mgr.set_muted(nm)
		save_mgr.data["muted"] = nm
		save_mgr.save_data()
		return

	# Selecionar um dos 4 Mundos
	for i in range(4):
		var card: Rect2 = Rect2(68 + i * 292, 232, 272, 290)
		if card.has_point(p):
			_setup_biome_visuals(i)
			sound_mgr.set_biome_ambient(i, weather_rain)
			sound_mgr.play_sfx("sfx_ui_click", -6.0)
			return

	if BTN_MENU_MODE.has_point(p):
		infinite_mode = not infinite_mode
		sound_mgr.play_sfx("sfx_ui_click", -6.0)
		return

	if BTN_MENU_FORGE.has_point(p):
		modal_state = "forge"
		sound_mgr.play_sfx("sfx_ui_click", -6.0)
		return

	if BTN_MENU_PLAY.has_point(p):
		sound_mgr.play_sfx("sfx_upgrade", -5.0)
		_start_new_run()


func _start_wave(early_bonus: bool) -> void:
	if wave_active and not early_bonus:
		return
	if early_bonus:
		var bonus: int = 35 + wave * 6
		gold += bonus
		sound_mgr.play_coin()
		add_floating_text(Vector2(VIEW_W * 0.5, 130), "Onda Antecipada! +G$%d" % bonus, Color(1.0, 0.9, 0.3), 1.4)

	wave += 1
	spawn_left += (8 + wave * 2) if not infinite_mode else (11 + wave * 2)
	boss_wave = (wave % 5 == 0)
	if boss_wave:
		spawn_left += 1
		sound_mgr.play_sfx("boss_roar", -2.5, 0.04)
		shake_amount = maxf(shake_amount, 9.0)
		add_floating_text(Vector2(VIEW_W * 0.5, 140), "CHEFÃO DA FENDA SE APROXIMA!", Color(1.0, 0.42, 0.18), 2.2)
		_vibrate(80)
	else:
		# Som de lobos/feras ao iniciar onda
		sound_mgr.play_sfx("animal_growl" if wave % 2 == 0 else "animal_wolf", -8.0, 0.08)

	wave_active = true
	spawn_timer = 0.15


func _update_spawning(delta: float) -> void:
	spawn_timer -= delta
	if wave_active and spawn_left > 0 and spawn_timer <= 0.0:
		_spawn_enemy()
		spawn_timer = maxf(0.24, 0.80 - float(wave) * 0.015)

	if wave_active and spawn_left == 0 and enemies.is_empty():
		wave_active = false
		var w_gold: int = int(round((70 + wave * 12) * float(mods["gold_mult"])))
		gold += w_gold
		var w_shards: int = 12 + wave * 2 + (20 if boss_wave else 0)
		shards_earned_run += w_shards
		save_mgr.add_shards(w_shards)
		save_mgr.update_best_wave(selected_biome, wave)

		sound_mgr.play_sfx("sfx_upgrade", -5.5)
		add_floating_text(Vector2(VIEW_W * 0.5, 145), "Onda %d Vencida! +G$%d  +%d Frag." % [wave, w_gold, w_shards], Color(0.42, 0.98, 0.55), 1.8)

		# A cada 3 ondas ou apos Chefe: escolha de 1 entre 3 Bencaos Roguelike!
		if wave % 3 == 0:
			_open_blessing_choice()


func _open_blessing_choice() -> void:
	blessing_choices.clear()
	var pool: Array = BLESSINGS_POOL.duplicate()
	for i in range(3):
		if pool.is_empty():
			break
		var idx: int = rng.randi() % pool.size()
		blessing_choices.append(pool[idx])
		pool.remove_at(idx)
	modal_state = "blessing"


func _apply_blessing(card: Dictionary) -> void:
	var id: String = str(card["id"])
	if id == "dmg":
		mods["dmg_mult"] = float(mods["dmg_mult"]) + 0.22
	elif id == "rate":
		mods["rate_mult"] = float(mods["rate_mult"]) + 0.18
	elif id == "crit":
		mods["crit_chance"] = minf(0.75, float(mods["crit_chance"]) + 0.14)
		mods["crit_gold"] = int(mods["crit_gold"]) + 4
	elif id == "chain":
		mods["extra_chains"] = int(mods["extra_chains"]) + 2
	elif id == "shatter":
		mods["shatter_bonus"] = float(mods["shatter_bonus"]) + 0.45
	elif id == "gold":
		mods["gold_mult"] = float(mods["gold_mult"]) + 0.30
		gold += 120
	elif id == "range":
		mods["range_mult"] = float(mods["range_mult"]) + 0.16
	elif id == "spells":
		mods["spell_cd_mult"] = maxf(0.40, float(mods["spell_cd_mult"]) * 0.75)
	elif id == "heal":
		max_lives += 4
		lives = min(max_lives, lives + 4)
		hero["hp"] = hero["max_hp"]

	sound_mgr.play_sfx("sfx_overcharge", -5.0)
	add_floating_text(Vector2(VIEW_W * 0.5, 175), "Bencao Ativa: %s!" % str(card["title"]), card["color"], 1.8)


func _spawn_enemy() -> void:
	var biome_scale: float = 1.0 + float(selected_biome) * 0.08
	var hp: float = (62.0 + float(wave) * 20.0 + float(wave * wave) * 0.9) * biome_scale
	var kind: String = "raider"
	var speed: float = 52.0 + float(wave) * 2.2
	var dmg: float = 14.0 + float(wave) * 1.4

	if boss_wave and spawn_left == 1:
		kind = "boss"
		hp = (920.0 + float(wave) * 210.0) * biome_scale
		speed = 31.0 + float(wave) * 0.8
		dmg = 38.0
	elif wave >= 3 and rng.randi() % 4 == 0:
		kind = "brute"
		hp *= 2.55
		speed *= 0.62
		dmg *= 1.65

	enemies.append({
		"pos": current_path[0],
		"seg": 0,
		"prog": 0.0,
		"hp": hp,
		"max_hp": hp,
		"speed": speed,
		"kind": kind,
		"dmg": dmg,
		"atk_cd": 0.0,
		"hit_flash": 0.0,
		"chill": 0.0,
		"chill_power": 0.0,
		"stun": 0.0,
		"anim": rng.randf_range(0.0, TAU)
	})
	spawn_left -= 1


func _place_tower(pos: Vector2) -> void:
	var d: Dictionary = TOWER_DATA[selected_tower]
	var cost: int = int(d["cost"])
	if pos.x < 42.0 or pos.x > VIEW_W - 42.0 or pos.y < 105.0 or pos.y > 596.0:
		return
	if gold < cost:
		add_floating_text(pos, "Ouro insuficiente!", Color(1.0, 0.35, 0.35), 1.0)
		return
	if is_on_path(pos, 46.0):
		add_floating_text(pos, "Nao pode sobre a rota!", Color(1.0, 0.65, 0.25), 1.0)
		return
	for t in towers:
		if Vector2(t["pos"]).distance_to(pos) < 56.0:
			add_floating_text(pos, "Muito perto de outra torre!", Color(1.0, 0.65, 0.25), 1.0)
			return

	gold -= cost
	towers.append({
		"pos": pos,
		"id": selected_tower,
		"name": str(d["name"]),
		"range": float(d["range"]),
		"damage": float(d["damage"]),
		"rate": float(d["rate"]),
		"cooldown": 0.0,
		"level": 1,
		"spec": "",
		"invested": cost,
		"color": d["color"],
		"recoil": 0.0,
		"angle": 0.0
	})
	sound_mgr.play_sfx("sfx_build", -4.5)
	_vibrate(25)
	shockwaves.append({"pos": pos, "r": 10.0, "max_r": 46.0, "color": d["color"], "life": 0.28, "max_life": 0.28})
	_spawn_particles(pos, d["color"], 10, 95.0)


func _upgrade_tower_normal() -> void:
	if selected_tower_index < 0 or selected_tower_index >= towers.size():
		return
	var t: Dictionary = towers[selected_tower_index]
	var lvl: int = int(t["level"])
	if lvl >= 5:
		return
	var cost: int = 85 + lvl * 70
	if gold < cost:
		add_floating_text(Vector2(t["pos"]), "Ouro insuficiente!", Color(1.0, 0.35, 0.35), 1.0)
		return
	gold -= cost
	t["invested"] = int(t["invested"]) + cost
	t["level"] = lvl + 1
	t["damage"] = float(t["damage"]) * 1.32
	t["range"] = float(t["range"]) + 14.0
	t["rate"] = float(t["rate"]) * 0.89
	sound_mgr.play_sfx("sfx_upgrade", -4.5)
	_vibrate(35)
	shockwaves.append({"pos": t["pos"], "r": 12.0, "max_r": 58.0, "color": Color(1.0, 0.9, 0.35), "life": 0.35, "max_life": 0.35})
	add_floating_text(Vector2(t["pos"]) + Vector2(0, -24), "Nivel %d!" % int(t["level"]), Color(0.45, 1.0, 0.55), 1.1)


func _upgrade_tower_spec(choice: String) -> void:
	if selected_tower_index < 0 or selected_tower_index >= towers.size():
		return
	var t: Dictionary = towers[selected_tower_index]
	var cost: int = 210
	if gold < cost:
		add_floating_text(Vector2(t["pos"]), "Precisa de G$210!", Color(1.0, 0.35, 0.35), 1.0)
		return
	var base: Dictionary = TOWER_DATA[str(t["id"])]
	var sp: Dictionary = base["spec_a"] if choice == "a" else base["spec_b"]
	gold -= cost
	t["invested"] = int(t["invested"]) + cost
	t["level"] = 3
	t["spec"] = str(sp["id"])
	t["name"] = str(sp["name"])
	t["damage"] = float(t["damage"]) * 1.38
	t["range"] = float(t["range"]) + 24.0
	if str(sp["id"]) == "ballista":
		t["range"] = float(t["range"]) + 38.0
		t["damage"] = float(t["damage"]) * 1.25
	elif str(sp["id"]) == "altar":
		t["color"] = Color(1.0, 0.84, 0.28)
	elif str(sp["id"]) == "frost":
		t["color"] = Color(0.38, 0.88, 1.0)

	sound_mgr.play_sfx("sfx_upgrade", -3.0)
	_vibrate(50)
	shockwaves.append({"pos": t["pos"], "r": 14.0, "max_r": 78.0, "color": t["color"], "life": 0.42, "max_life": 0.42})
	_spawn_particles(Vector2(t["pos"]), t["color"], 18, 130.0)
	add_floating_text(Vector2(t["pos"]) + Vector2(0, -28), str(sp["name"]).to_upper() + "!", Color(1.0, 0.92, 0.35), 1.4)
	modal_state = ""


func _sell_selected_tower() -> void:
	if selected_tower_index < 0 or selected_tower_index >= towers.size():
		return
	var t: Dictionary = towers[selected_tower_index]
	var refund: int = int(round(float(t["invested"]) * 0.65))
	gold += refund
	sound_mgr.play_coin()
	add_floating_text(Vector2(t["pos"]), "+G$%d" % refund, Color(1.0, 0.88, 0.3), 1.1)
	towers.remove_at(selected_tower_index)
	selected_tower_index = -1
	modal_state = ""


func _cast_meteor_at(p: Vector2) -> void:
	meteor_cd = meteor_max_cd * float(mods["spell_cd_mult"])
	var radius: float = 155.0
	var dmg: float = (180.0 + float(wave) * 32.0) * float(mods["dmg_mult"])

	beams.append({"pts": [p + Vector2(-95, -260), p], "color": Color(1.0, 0.55, 0.16), "width": 12.0, "life": 0.32, "max_life": 0.32})
	shockwaves.append({"pos": p, "r": 18.0, "max_r": radius, "color": Color(1.0, 0.48, 0.15), "life": 0.48, "max_life": 0.48})
	shockwaves.append({"pos": p, "r": 10.0, "max_r": radius * 0.65, "color": Color(1.0, 0.92, 0.45), "life": 0.36, "max_life": 0.36})
	_spawn_particles(p, Color(1.0, 0.55, 0.18), 26, 210.0)
	shake_amount = maxf(shake_amount, 12.0)
	sound_mgr.play_sfx("sfx_meteor", -2.5, 0.05)
	_vibrate(70)

	for e in enemies.duplicate():
		if enemies.has(e) and Vector2(e["pos"]).distance_to(p) <= radius:
			_damage_enemy(e, dmg, Color(1.0, 0.62, 0.2), false, true, true)


func _cast_overcharge() -> void:
	if overcharge_cd > 0.0:
		add_floating_text(BTN_SPELL_OVERCHARGE.position + Vector2(95, -10), "Sobrecarga em recarga!", Color(0.65, 0.85, 1.0), 0.9)
		return
	overcharge_timer = 6.0
	overcharge_cd = overcharge_max_cd * float(mods["spell_cd_mult"])
	sound_mgr.play_sfx("sfx_overcharge", -3.5)
	_vibrate(45)
	for t in towers:
		shockwaves.append({"pos": t["pos"], "r": 12.0, "max_r": 62.0, "color": Color(1.0, 0.88, 0.3), "life": 0.45, "max_life": 0.45})
	add_floating_text(Vector2(VIEW_W * 0.5, 155), "SOBRECARGA RUNICA! Torres +80% Vel.", Color(1.0, 0.9, 0.3), 1.6)


func _update_hero(delta: float) -> void:
	hero["swing"] = maxf(0.0, float(hero["swing"]) - delta * 4.0)
	if float(hero["respawn"]) > 0.0:
		hero["respawn"] = maxf(0.0, float(hero["respawn"]) - delta)
		if float(hero["respawn"]) <= 0.0:
			hero["hp"] = hero["max_hp"]
			add_floating_text(Vector2(hero["pos"]), "Paladino retornou!", Color(1.0, 0.9, 0.35), 1.2)
		return

	hero["hp"] = minf(float(hero["max_hp"]), float(hero["hp"]) + 6.0 * delta)
	hero["cooldown"] = maxf(0.0, float(hero["cooldown"]) - delta)

	# Movimento por teclado (WASD/Setas) OU destino de 1 toque
	var key_dir: Vector2 = Vector2.ZERO
	if Input.is_action_pressed("hero_up"):
		key_dir.y -= 1.0
	if Input.is_action_pressed("hero_down"):
		key_dir.y += 1.0
	if Input.is_action_pressed("hero_left"):
		key_dir.x -= 1.0
	if Input.is_action_pressed("hero_right"):
		key_dir.x += 1.0

	var pos: Vector2 = hero["pos"]
	if key_dir.length() > 0.0:
		pos += key_dir.normalized() * 230.0 * delta
		hero["target_pos"] = pos
	else:
		var tgt: Vector2 = hero["target_pos"]
		var diff: Vector2 = tgt - pos
		if diff.length() > 5.0:
			pos += diff.normalized() * minf(diff.length(), 240.0 * delta)

	pos.x = clampf(pos.x, 38.0, VIEW_W - 38.0)
	pos.y = clampf(pos.y, 102.0, 600.0)
	hero["pos"] = pos

	# Ataque automatico do Paladino
	if float(hero["cooldown"]) <= 0.0:
		var best_e = null
		var best_d: float = 160.0
		for e in enemies:
			var d: float = Vector2(e["pos"]).distance_to(pos)
			if d < best_d:
				best_d = d
				best_e = e
		if best_e != null:
			hero["cooldown"] = 0.68
			hero["swing"] = 1.0
			var h_dmg: float = (float(hero["damage"]) + float(wave) * 3.5) * float(mods["dmg_mult"])
			projectiles.append({
				"pos": pos,
				"target": best_e,
				"last_pos": best_e["pos"],
				"speed": 640.0,
				"damage": h_dmg,
				"color": Color(1.0, 0.90, 0.35),
				"kind": "hero",
				"heavy": false,
				"trail": [pos]
			})
			sound_mgr.play_sfx("sfx_archer", -10.5, 0.08, 0.85)


func _update_enemies(delta: float) -> void:
	for e in enemies.duplicate():
		if not enemies.has(e):
			continue
		e["hit_flash"] = maxf(0.0, float(e["hit_flash"]) - delta * 6.0)
		e["chill"] = maxf(0.0, float(e["chill"]) - delta)
		e["stun"] = maxf(0.0, float(e["stun"]) - delta)
		e["atk_cd"] = maxf(0.0, float(e["atk_cd"]) - delta)
		e["anim"] = float(e["anim"]) + delta * 9.0

		var seg: int = int(e["seg"])
		if seg >= current_path.size() - 1:
			var loss: int = 4 if str(e["kind"]) == "boss" else 1
			enemies.erase(e)
			lives = max(0, lives - loss)
			sound_mgr.play_sfx("sfx_base_hit", -3.0)
			shake_amount = maxf(shake_amount, 9.5)
			_vibrate(65)
			add_floating_text(current_path[-1] + Vector2(-40, -28), "-%d Base!" % loss, Color(1.0, 0.25, 0.25), 1.3)
			if lives <= 0:
				_trigger_game_over()
				return
			continue

		# Combate corpo a corpo se o Heroi bloquear a estrada
		var blocked_by_hero: bool = false
		if float(hero["respawn"]) <= 0.0 and Vector2(e["pos"]).distance_to(Vector2(hero["pos"])) <= 38.0:
			blocked_by_hero = (str(e["kind"]) != "boss")
			if float(e["atk_cd"]) <= 0.0:
				e["atk_cd"] = 0.85
				hero["hp"] = maxf(0.0, float(hero["hp"]) - float(e["dmg"]))
				_spawn_particles(Vector2(hero["pos"]), Color(1.0, 0.35, 0.35), 5, 65.0)
				if float(hero["hp"]) <= 0.0:
					hero["respawn"] = 5.5
					add_floating_text(Vector2(hero["pos"]), "Heroi abatido! (5.5s)", Color(1.0, 0.35, 0.35), 1.4)

		if float(e["stun"]) > 0.0 or blocked_by_hero:
			continue

		var spd: float = float(e["speed"])
		if float(e["chill"]) > 0.0:
			spd *= clampf(1.0 - float(e["chill_power"]), 0.35, 0.85)

		var a: Vector2 = current_path[seg]
		var b: Vector2 = current_path[seg + 1]
		var dist: float = maxf(1.0, a.distance_to(b))
		e["prog"] = float(e["prog"]) + (spd * delta) / dist
		e["pos"] = a.lerp(b, minf(1.0, float(e["prog"])))
		if float(e["prog"]) >= 1.0:
			e["seg"] = seg + 1
			e["prog"] = 0.0


func _update_towers(delta: float) -> void:
	for t in towers:
		t["recoil"] = maxf(0.0, float(t["recoil"]) - delta * 5.0)
		t["cooldown"] = maxf(0.0, float(t["cooldown"]) - delta)
		if float(t["cooldown"]) <= 0.0:
			_fire_tower(t)


func _get_altar_buff(tower: Dictionary) -> Dictionary:
	var spd_bonus: float = 0.0
	var dmg_bonus: float = 0.0
	for other in towers:
		if other != tower and str(other["spec"]) == "altar":
			if Vector2(other["pos"]).distance_to(Vector2(tower["pos"])) <= float(other["range"]) * float(mods["range_mult"]):
				spd_bonus = 0.30
				dmg_bonus = 0.15
				break
	return {"spd": spd_bonus, "dmg": dmg_bonus}


func _fire_tower(t: Dictionary) -> void:
	var eff_range: float = float(t["range"]) * float(mods["range_mult"])
	var targets: Array = []
	for e in enemies:
		if Vector2(e["pos"]).distance_to(Vector2(t["pos"])) <= eff_range:
			targets.append(e)
	if targets.is_empty():
		return

	# Ordena por progresso na estrada (ataca quem esta mais perto do portao!)
	targets.sort_custom(func(a, b): return (int(a["seg"]) + float(a["prog"])) > (int(b["seg"]) + float(b["prog"])))
	var primary: Dictionary = targets[0]

	var buff: Dictionary = _get_altar_buff(t)
	var oc_mult: float = 1.80 if overcharge_timer > 0.0 else 1.0
	var total_rate_mult: float = (float(mods["rate_mult"]) + float(buff["spd"])) * oc_mult
	t["cooldown"] = float(t["rate"]) / maxf(0.25, total_rate_mult)
	t["recoil"] = 1.0
	t["angle"] = (Vector2(primary["pos"]) - Vector2(t["pos"])).angle()

	var dmg: float = float(t["damage"]) * (float(mods["dmg_mult"]) + float(buff["dmg"]))
	var tid: String = str(t["id"])
	var spec: String = str(t["spec"])

	if tid == "guardian":
		# Onda de choque pesada / Martelo Sismico
		var aoe: float = 95.0 if spec == "seismic" else 56.0
		var hit_p: Vector2 = primary["pos"]
		shockwaves.append({"pos": hit_p, "r": 10.0, "max_r": aoe, "color": t["color"], "life": 0.30, "max_life": 0.30})
		beams.append({"pts": [Vector2(t["pos"]) + Vector2(0, -18), hit_p], "color": t["color"], "width": 5.5, "life": 0.16, "max_life": 0.16})
		sound_mgr.play_sfx("sfx_guardian", -5.5, 0.08)
		if spec == "seismic":
			shake_amount = maxf(shake_amount, 4.5)
		for e in enemies.duplicate():
			if enemies.has(e) and Vector2(e["pos"]).distance_to(hit_p) <= aoe:
				var falloff: float = 1.0 if e == primary else (0.85 if spec == "seismic" else 0.50)
				_damage_enemy(e, dmg * falloff, t["color"], true, true, false)
				if spec == "seismic":
					e["stun"] = maxf(float(e["stun"]), 0.45)

	elif tid == "archer":
		sound_mgr.play_sfx("sfx_archer", -6.5, 0.10)
		if spec == "ballista":
			# Tiro perfurante em linha reta!
			var dir: Vector2 = (Vector2(primary["pos"]) - Vector2(t["pos"])).normalized()
			var end_p: Vector2 = Vector2(t["pos"]) + dir * (eff_range + 45.0)
			beams.append({"pts": [t["pos"], end_p], "color": Color(0.45, 1.0, 0.55), "width": 5.0, "life": 0.22, "max_life": 0.22})
			for e in enemies.duplicate():
				if enemies.has(e):
					var closest: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2(e["pos"]), Vector2(t["pos"]), end_p)
					if closest.distance_to(Vector2(e["pos"])) <= 26.0:
						_damage_enemy(e, dmg, Color(0.45, 1.0, 0.55), true, true, false)
		else:
			var shot_count: int = 3 if spec == "volley" else 1
			for s_idx in range(min(shot_count, targets.size())):
				var tgt: Dictionary = targets[s_idx]
				projectiles.append({
					"pos": Vector2(t["pos"]) + Vector2(0, -14),
					"target": tgt,
					"last_pos": tgt["pos"],
					"speed": 740.0,
					"damage": dmg * (0.72 if spec == "volley" else 1.0),
					"color": Color(0.38, 1.0, 0.48),
					"kind": "arrow",
					"heavy": false,
					"trail": [Vector2(t["pos"]) + Vector2(0, -14)]
				})

	elif tid == "mystic":
		if spec == "frost":
			# Obelisco de Gelo: congela e desacelera area!
			var hit_p: Vector2 = primary["pos"]
			var frost_r: float = 108.0
			shockwaves.append({"pos": hit_p, "r": 12.0, "max_r": frost_r, "color": Color(0.45, 0.92, 1.0), "life": 0.36, "max_life": 0.36})
			beams.append({"pts": [Vector2(t["pos"]) + Vector2(0, -22), hit_p], "color": Color(0.55, 0.95, 1.0), "width": 4.5, "life": 0.20, "max_life": 0.20})
			sound_mgr.play_sfx("sfx_ice", -6.0, 0.08)
			for e in enemies.duplicate():
				if enemies.has(e) and Vector2(e["pos"]).distance_to(hit_p) <= frost_r:
					e["chill"] = maxf(float(e["chill"]), 3.2)
					e["chill_power"] = maxf(float(e["chill_power"]), 0.48 + float(mods["slow_bonus"]))
					_damage_enemy(e, dmg * 0.92, Color(0.45, 0.92, 1.0), false, false, false)
		else:
			# Raio Arcano em Cadeia!
			var max_chains: int = (4 if spec == "storm" else 2) + int(mods["extra_chains"])
			var hit_list: Array = []
			var curr_pos: Vector2 = Vector2(t["pos"]) + Vector2(0, -22)
			var curr_target = primary
			sound_mgr.play_sfx("sfx_mystic", -6.5, 0.12)

			for c_idx in range(max_chains):
				if curr_target == null or not enemies.has(curr_target):
					break
				hit_list.append(curr_target)
				var tgt_pos: Vector2 = curr_target["pos"]
				beams.append({"pts": _build_jagged_bolt(curr_pos, tgt_pos, 5), "color": Color(0.86, 0.52, 1.0), "width": 3.5, "life": 0.22, "max_life": 0.22})
				curr_target["chill"] = maxf(float(curr_target["chill"]), 1.6)
				curr_target["chill_power"] = maxf(float(curr_target["chill_power"]), 0.26 + float(mods["slow_bonus"]))
				_damage_enemy(curr_target, dmg * pow(0.85, float(c_idx)), Color(0.86, 0.52, 1.0), false, false, false)
				curr_pos = tgt_pos

				# Busca proximo inimigo proximo ainda nao atingido
				var next_e = null
				var best_d: float = 125.0
				for cand in enemies:
					if not hit_list.has(cand):
						var cd: float = Vector2(cand["pos"]).distance_to(curr_pos)
						if cd < best_d:
							best_d = cd
							next_e = cand
				curr_target = next_e


func _update_projectiles(delta: float) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var pr: Dictionary = projectiles[i]
		if enemies.has(pr["target"]):
			pr["last_pos"] = pr["target"]["pos"]
		var pos: Vector2 = pr["pos"]
		var target_pos: Vector2 = pr["last_pos"]
		var diff: Vector2 = target_pos - pos
		var step: float = float(pr["speed"]) * delta
		if diff.length() <= step + 10.0:
			if enemies.has(pr["target"]):
				_damage_enemy(pr["target"], float(pr["damage"]), pr["color"], true, bool(pr["heavy"]), false)
			_spawn_particles(target_pos, pr["color"], 5, 80.0)
			projectiles.remove_at(i)
		else:
			pos += diff.normalized() * step
			pr["pos"] = pos
			var tr: Array = pr["trail"]
			tr.append(pos)
			if tr.size() > 6:
				tr.remove_at(0)


func _damage_enemy(e: Dictionary, base_dmg: float, col: Color, can_crit: bool, triggers_shatter: bool, is_spell: bool) -> void:
	if not enemies.has(e):
		return
	var final_dmg: float = base_dmg
	var is_crit: bool = false
	var shattered: bool = false

	# Combo Elemental ESTILHACAR! (Gelo/Lentidao + Golpe Pesado)
	if triggers_shatter and float(e["chill"]) > 0.0:
		shattered = true
		final_dmg *= (1.0 + float(mods["shatter_bonus"]))
		e["chill"] = 0.0
		sound_mgr.play_sfx("sfx_shatter", -5.0, 0.08)
		_spawn_particles(Vector2(e["pos"]), Color(0.55, 0.96, 1.0), 14, 155.0)
		add_floating_text(Vector2(e["pos"]) + Vector2(0, -28), "ESTILHACAR! %.0f" % final_dmg, Color(0.55, 0.98, 1.0), 1.05)

	if can_crit and rng.randf() < float(mods["crit_chance"]):
		is_crit = true
		final_dmg *= 1.75
		sound_mgr.play_sfx("sfx_crit", -7.5, 0.08)
		_spawn_particles(Vector2(e["pos"]), Color(1.0, 0.92, 0.3), 8, 120.0)
		if int(mods["crit_gold"]) > 0:
			gold += int(mods["crit_gold"])
		if not shattered:
			add_floating_text(Vector2(e["pos"]) + Vector2(0, -22), "CRIT %.0f!" % final_dmg, Color(1.0, 0.92, 0.32), 0.95)
	elif not shattered and (is_spell or final_dmg >= 45.0):
		add_floating_text(Vector2(e["pos"]) + Vector2(rng.randf_range(-10, 10), -18), "%.0f" % final_dmg, col, 0.65)

	e["hp"] = float(e["hp"]) - final_dmg
	e["hit_flash"] = 1.0
	if float(e["hp"]) <= 0.0:
		_kill_enemy(e)


func _kill_enemy(e: Dictionary) -> void:
	if not enemies.has(e):
		return
	var pos: Vector2 = e["pos"]
	var kind: String = str(e["kind"])
	enemies.erase(e)
	total_kills += 1

	var base_g: int = 13 + wave
	var death_col: Color = Color(0.85, 0.35, 0.45)
	var pcount: int = 10
	if kind == "brute":
		base_g += 16
		death_col = Color(0.75, 0.38, 1.0)
		pcount = 16
	elif kind == "boss":
		base_g += 110
		death_col = Color(1.0, 0.55, 0.18)
		pcount = 32
		shake_amount = maxf(shake_amount, 11.0)
		_vibrate(85)

	var reward: int = int(round(float(base_g) * float(mods["gold_mult"])))
	gold += reward
	sound_mgr.play_coin()
	_spawn_particles(pos, death_col, pcount, 145.0)
	add_floating_text(pos, "+G$%d" % reward, Color(1.0, 0.90, 0.32), 0.95)


func _spawn_particles(pos: Vector2, col: Color, count: int, spd: float) -> void:
	for i in range(count):
		var ang: float = rng.randf_range(0.0, TAU)
		var mag: float = rng.randf_range(spd * 0.35, spd)
		particles.append({
			"pos": pos,
			"vel": Vector2(cos(ang), sin(ang)) * mag,
			"color": col,
			"size": rng.randf_range(2.5, 5.5),
			"life": rng.randf_range(0.24, 0.52),
			"max_life": 0.52
		})


func _update_visual_fx(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var pt: Dictionary = particles[i]
		pt["pos"] = Vector2(pt["pos"]) + Vector2(pt["vel"]) * delta
		pt["vel"] = Vector2(pt["vel"]) * 0.92
		pt["life"] = float(pt["life"]) - delta
		if float(pt["life"]) <= 0.0:
			particles.remove_at(i)

	for i in range(shockwaves.size() - 1, -1, -1):
		var sw: Dictionary = shockwaves[i]
		sw["life"] = float(sw["life"]) - delta
		if float(sw["life"]) <= 0.0:
			shockwaves.remove_at(i)

	for i in range(beams.size() - 1, -1, -1):
		var bm: Dictionary = beams[i]
		bm["life"] = float(bm["life"]) - delta
		if float(bm["life"]) <= 0.0:
			beams.remove_at(i)

	for i in range(floating_texts.size() - 1, -1, -1):
		var ft: Dictionary = floating_texts[i]
		ft["life"] = float(ft["life"]) - delta
		ft["pos"] = Vector2(ft["pos"]) + Vector2(0.0, -32.0 * delta)
		if float(ft["life"]) <= 0.0:
			floating_texts.remove_at(i)


func add_floating_text(pos: Vector2, text: String, color: Color, dur: float = 1.1) -> void:
	floating_texts.append({"pos": pos, "text": text, "color": color, "life": dur, "max_life": dur})


func is_on_path(p: Vector2, margin: float = 46.0) -> bool:
	for i in range(current_path.size() - 1):
		if Geometry2D.get_closest_point_to_segment(p, current_path[i], current_path[i + 1]).distance_to(p) < margin:
			return true
	return false


func _trigger_game_over() -> void:
	wave_active = false
	modal_state = "gameover"
	save_mgr.update_best_wave(selected_biome, wave)
	var bonus_shards: int = max(10, wave * 5)
	shards_earned_run += bonus_shards
	save_mgr.add_shards(bonus_shards)


func _vibrate(ms: int) -> void:
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)


# ==============================================================================
# RENDERIZACAO ESTILIZADA DE FANTASIA ARCANA + CHUVA + PINGOS + RAIOS
# ==============================================================================

func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	var shake_off: Vector2 = Vector2.ZERO
	if shake_amount > 0.2:
		shake_off = Vector2(rng.randf_range(-shake_amount, shake_amount), rng.randf_range(-shake_amount, shake_amount))

	draw_set_transform(shake_off, 0.0, Vector2.ONE)
	_draw_battlefield_background()

	if screen_state == "menu":
		_draw_weather_overlay()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_draw_main_menu(font)
		return

	# Entidades da Batalha
	_draw_rift_portal(current_path[0])
	_draw_sanctuary_gate(current_path[-1])

	# Preview de construcao no PC
	if modal_state == "" and active_tool == "build" and hover_pos.y > 84.0 and hover_pos.y < 620.0:
		var td: Dictionary = TOWER_DATA[selected_tower]
		var can_build: bool = (gold >= int(td["cost"]) and not is_on_path(hover_pos, 46.0))
		var pcol: Color = Color(0.35, 1.0, 0.55, 0.16) if can_build else Color(1.0, 0.25, 0.25, 0.18)
		draw_circle(hover_pos, float(td["range"]) * float(mods["range_mult"]), pcol)

	for i in range(towers.size()):
		_draw_tower(font, towers[i], i == selected_tower_index and modal_state == "upgrade")

	for e in enemies:
		_draw_enemy(e)

	_draw_hero(font)

	# Projeteis com rastro luminoso
	for pr in projectiles:
		var tr: Array = pr["trail"]
		for k in range(tr.size() - 1):
			var c_tr: Color = pr["color"]
			c_tr.a = float(k + 1) / float(tr.size()) * 0.75
			draw_line(tr[k], tr[k + 1], c_tr, 3.2, true)
		draw_circle(pr["pos"], 5.5, pr["color"])
		draw_circle(pr["pos"], 2.4, Color.WHITE)

	# Raios e Feixes
	for bm in beams:
		var pts: Array = bm["pts"]
		var prog: float = clampf(float(bm["life"]) / maxf(0.01, float(bm["max_life"])), 0.0, 1.0)
		var bcol: Color = bm["color"]
		bcol.a = prog
		for k in range(pts.size() - 1):
			draw_line(pts[k], pts[k + 1], bcol, float(bm["width"]) * prog, true)
			draw_line(pts[k], pts[k + 1], Color(1.0, 1.0, 1.0, prog * 0.85), maxf(1.5, float(bm["width"]) * 0.4 * prog), true)

	# Ondas de Choque
	for sw in shockwaves:
		var t_p: float = 1.0 - float(sw["life"]) / maxf(0.01, float(sw["max_life"]))
		var r_now: float = lerpf(float(sw["r"]), float(sw["max_r"]), t_p)
		var scol: Color = sw["color"]
		scol.a = clampf(1.0 - t_p, 0.0, 1.0)
		draw_arc(sw["pos"], r_now, 0.0, TAU, 40, scol, 3.5, true)

	# Particulas
	for pt in particles:
		var pc: Color = pt["color"]
		pc.a = clampf(float(pt["life"]) / float(pt["max_life"]), 0.0, 1.0)
		draw_circle(pt["pos"], float(pt["size"]), pc)

	# Chuva, Pingos d'Agua e Raios Caindo!
	_draw_weather_overlay()

	# Textos flutuantes
	for ft in floating_texts:
		var fc: Color = ft["color"]
		fc.a = clampf(float(ft["life"]) / maxf(0.01, float(ft["max_life"])), 0.0, 1.0)
		draw_string(font, Vector2(ft["pos"]) + Vector2(-52, 0), str(ft["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, fc)

	# Restaura transform para desenhar HUD nitido (sem tremer)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_combat_hud(font)

	if modal_state == "upgrade":
		_draw_upgrade_modal(font)
	elif modal_state == "blessing":
		_draw_blessing_modal(font)
	elif modal_state == "gameover":
		_draw_gameover_modal(font)


func _draw_battlefield_background() -> void:
	var b: Dictionary = BIOMES[selected_biome]
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), b["bg_dark"])
	draw_rect(Rect2(12, 82, VIEW_W - 24, 542), b["bg"])

	# Decoracoes do Bioma (ruinas, cristais de gelo, fendas de lava ou monolitos)
	for pr in biome_props:
		var pos: Vector2 = pr["pos"]
		var sz: float = float(pr["size"])
		var kind: int = int(pr["kind"])
		if selected_biome == 0:
			# Pedras musgosas e runas brilhantes
			draw_circle(pos, sz * 0.72, Color(0.11, 0.16, 0.17))
			if kind == 0:
				var glow: float = 0.25 + 0.20 * sin(time_elapsed * 2.2 + float(pr["phase"]))
				draw_arc(pos, sz * 0.42, 0.0, TAU, 16, Color(0.28, 0.90, 0.88, glow), 2.0, true)
		elif selected_biome == 1:
			# Cristais de gelo azul brilhantes
			var tri: PackedVector2Array = PackedVector2Array([pos + Vector2(0, -sz), pos + Vector2(sz * 0.55, sz * 0.45), pos + Vector2(-sz * 0.55, sz * 0.45)])
			draw_colored_polygon(tri, Color(0.25, 0.68, 0.92, 0.55))
			draw_polyline(tri, Color(0.75, 0.96, 1.0, 0.7), 1.5, true)
		elif selected_biome == 2:
			# Pocas de magma contido e rochas de basalto
			if kind == 0:
				var pulse: float = 0.72 + 0.25 * sin(time_elapsed * 2.6 + float(pr["phase"]))
				draw_circle(pos, sz * 0.75, Color(0.95 * pulse, 0.30 * pulse, 0.08, 0.55))
				draw_circle(pos, sz * 0.38, Color(1.0, 0.75, 0.2, 0.65))
			else:
				draw_circle(pos, sz * 0.68, Color(0.14, 0.11, 0.12))
		else:
			# Monolitos e pedras molhadas do Santuario da Tempestade
			draw_rect(Rect2(pos - Vector2(sz * 0.5, sz * 0.5), Vector2(sz, sz * 0.85)), Color(0.11, 0.15, 0.19))
			if kind == 0:
				draw_arc(pos, sz * 0.36, 0.0, TAU, 14, Color(0.45, 0.82, 1.0, 0.35), 2.0, true)

	# Estrada principal com borda de pedra
	for i in range(current_path.size() - 1):
		draw_line(current_path[i], current_path[i + 1], b["road_outer"], 74.0, true)
	for i in range(current_path.size() - 1):
		draw_line(current_path[i], current_path[i + 1], b["road_inner"], 58.0, true)
		# Traco central sutil de paralelepipedos
		draw_line(current_path[i], current_path[i + 1], Color(1.0, 1.0, 1.0, 0.05), 34.0, true)

	# Pocas d'agua reflexivas (quando estiver chovendo ou no Santuario da Tempestade)
	if weather_rain or selected_biome == 3:
		var flash_boost: float = lightning_flash * 0.35
		for pd in puddles:
			var ppos: Vector2 = pd["pos"]
			var rx: float = float(pd["rx"])
			var ry: float = float(pd["ry"])
			var pts_oval: PackedVector2Array = PackedVector2Array()
			for k in range(18):
				var a: float = float(k) / 18.0 * TAU
				pts_oval.append(ppos + Vector2(cos(a) * rx, sin(a) * ry))
			draw_colored_polygon(pts_oval, Color(0.16 + flash_boost, 0.29 + flash_boost, 0.42 + flash_boost, 0.42))
			draw_polyline(pts_oval, Color(0.55, 0.82, 1.0, 0.24 + flash_boost * 0.5), 1.5, true)


func _draw_weather_overlay() -> void:
	# Particulas do bioma (vagalumes, neve ou brasas)
	for m in ambient_motes:
		var mp: Vector2 = m["pos"]
		var sz: float = float(m["size"])
		var alpha: float = 0.45 + 0.45 * sin(time_elapsed * 2.5 + float(m["phase"]))
		if selected_biome == 0:
			draw_circle(mp, sz, Color(1.0, 0.92, 0.42, alpha * 0.7))
		elif selected_biome == 1:
			draw_circle(mp, sz, Color(0.88, 0.96, 1.0, 0.72))
		elif selected_biome == 2:
			draw_circle(mp, sz, Color(1.0, 0.52, 0.16, alpha * 0.85))
		else:
			draw_circle(mp, sz * 0.8, Color(0.55, 0.88, 1.0, alpha * 0.42))

	if not weather_rain:
		return

	# Pingos d'agua (ondulacoes concentricas se expandindo no chao e nas pocas!)
	for sp in rain_splashes:
		var t_p: float = 1.0 - float(sp["life"]) / maxf(0.01, float(sp["max_life"]))
		var r_now: float = lerpf(2.0, float(sp["max_r"]), t_p)
		var a_col: Color = Color(0.72, 0.90, 1.0, (1.0 - t_p) * 0.65)
		var spos: Vector2 = sp["pos"]
		# Desenha elipse horizontal simulando perspectiva top-down 3/4!
		var ring: PackedVector2Array = PackedVector2Array()
		for k in range(17):
			var ang: float = float(k) / 16.0 * TAU
			ring.append(spos + Vector2(cos(ang) * r_now, sin(ang) * r_now * 0.46))
		draw_polyline(ring, a_col, 1.6, true)
		if t_p < 0.35:
			# Pequenas goticulas saltando para cima no impacto do pingo!
			draw_circle(spos + Vector2(-r_now * 0.4, -r_now * 0.6), 1.6, a_col)
			draw_circle(spos + Vector2(r_now * 0.4, -r_now * 0.5), 1.5, a_col)

	# Faixas diagonais de chuva intensa
	for r in raindrops:
		var rp: Vector2 = r["pos"]
		var rlen: float = float(r["len"])
		var col: Color = Color(0.72, 0.88, 1.0, float(r["alpha"]) + lightning_flash * 0.25)
		draw_line(rp, rp + Vector2(-rlen * 0.26, rlen), col, 1.4, true)

	# Raios caindo do ceu!
	for lb in lightning_bolts:
		var prog: float = clampf(float(lb["life"]) / maxf(0.01, float(lb["max_life"])), 0.0, 1.0)
		var pts: Array = lb["pts"]
		for k in range(pts.size() - 1):
			draw_line(pts[k], pts[k + 1], Color(0.45, 0.80, 1.0, prog * 0.55), 11.0 * prog, true)
			draw_line(pts[k], pts[k + 1], Color(0.88, 0.97, 1.0, prog), 3.6 * prog, true)
		var br: Array = lb["branch"]
		for k in range(br.size() - 1):
			draw_line(br[k], br[k + 1], Color(0.65, 0.90, 1.0, prog * 0.75), 2.2 * prog, true)
		draw_circle(lb["impact"], 22.0 * prog, Color(0.85, 0.96, 1.0, prog * 0.75))

	# Claridade atmosferica do relampago
	if lightning_flash > 0.01:
		draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.76, 0.90, 1.0, lightning_flash * 0.36))


func _draw_rift_portal(pos: Vector2) -> void:
	var pulse: float = 1.0 + 0.12 * sin(time_elapsed * 4.0)
	draw_circle(pos, 34.0 * pulse, Color(0.55, 0.16, 0.95, 0.35))
	draw_circle(pos, 24.0, Color(0.10, 0.03, 0.18))
	draw_arc(pos, 26.0 * pulse, time_elapsed * 2.0, time_elapsed * 2.0 + TAU * 0.75, 28, Color(0.82, 0.42, 1.0), 4.0, true)
	draw_arc(pos, 18.0, -time_elapsed * 3.0, -time_elapsed * 3.0 + TAU * 0.6, 20, Color(0.45, 0.92, 1.0), 2.5, true)


func _draw_sanctuary_gate(pos: Vector2) -> void:
	# Muralha e Portao do Santuario com lanternas douradas
	draw_rect(Rect2(pos + Vector2(-28, -44), Vector2(58, 88)), Color(0.32, 0.35, 0.40))
	draw_rect(Rect2(pos + Vector2(-28, -44), Vector2(58, 88)), Color(0.14, 0.16, 0.20), false, 2.5)
	# Porta de madeira
	draw_rect(Rect2(pos + Vector2(-18, -22), Vector2(36, 44)), Color(0.36, 0.22, 0.12))
	draw_line(pos + Vector2(0, -22), pos + Vector2(0, 22), Color(0.18, 0.10, 0.06), 2.0)
	# Lanternas quentes pulsando
	var flicker: float = 0.85 + 0.15 * sin(time_elapsed * 9.0)
	for dy in [-30.0, 30.0]:
		var lp: Vector2 = pos + Vector2(-22, dy)
		draw_circle(lp, 15.0 * flicker, Color(1.0, 0.72, 0.20, 0.26))
		draw_circle(lp, 5.5, Color(1.0, 0.88, 0.35))


func _draw_tower(font: Font, t: Dictionary, is_selected: bool) -> void:
	var pos: Vector2 = t["pos"]
	var col: Color = t["color"]
	var tid: String = str(t["id"])
	var spec: String = str(t["spec"])
	var lvl: int = int(t["level"])
	var eff_r: float = float(t["range"]) * float(mods["range_mult"])

	# Aura de Alcance / Altar de Guerra / Sobrecarga
	if is_selected:
		draw_circle(pos, eff_r, Color(col.r, col.g, col.b, 0.13))
		draw_arc(pos, eff_r, 0.0, TAU, 48, Color(col.r, col.g, col.b, 0.65), 2.0, true)
	elif spec == "altar":
		draw_arc(pos, eff_r, 0.0, TAU, 44, Color(1.0, 0.85, 0.28, 0.24), 2.0, true)

	if overcharge_timer > 0.0:
		draw_arc(pos, 31.0 + sin(time_elapsed * 12.0) * 3.0, 0.0, TAU, 28, Color(1.0, 0.90, 0.30, 0.8), 3.0, true)

	var recoil_y: float = float(t["recoil"]) * -4.0

	# Base arquitetonica estilizada da torre
	draw_circle(pos + Vector2(0, 8), 26.0, Color(0.0, 0.0, 0.0, 0.38))
	if tid == "guardian":
		draw_circle(pos, 23.0, Color(0.28, 0.34, 0.42))
		draw_arc(pos, 23.0, 0.0, TAU, 24, col, 3.0, true)
		# Mini-Cavaleiro Anao + Martelo Runico
		draw_circle(pos + Vector2(0, -5 + recoil_y), 11.0, Color(0.45, 0.55, 0.68))
		draw_rect(Rect2(pos + Vector2(8, -17 + recoil_y), Vector2(10, 8)), col)
		draw_line(pos + Vector2(12, -9 + recoil_y), pos + Vector2(12, 3 + recoil_y), Color(0.7, 0.78, 0.85), 2.5)
	elif tid == "archer":
		draw_rect(Rect2(pos + Vector2(-20, -18), Vector2(40, 38)), Color(0.36, 0.24, 0.14))
		draw_rect(Rect2(pos + Vector2(-20, -18), Vector2(40, 38)), col, false, 2.5)
		# Mini-Arqueira Elfica encapuzada + Arco
		draw_circle(pos + Vector2(0, -6 + recoil_y), 10.5, Color(0.18, 0.62, 0.26))
		draw_arc(pos + Vector2(8, -6 + recoil_y), 9.0, -1.2, 1.2, 12, Color(0.65, 1.0, 0.55), 2.5, true)
	else:
		# Pinaculo de Obsidiana + Mistico Levitando com Cristais
		var spire: PackedVector2Array = PackedVector2Array([pos + Vector2(-21, 14), pos + Vector2(21, 14), pos + Vector2(14, -14), pos + Vector2(-14, -14)])
		draw_colored_polygon(spire, Color(0.16, 0.12, 0.24))
		draw_polyline(spire, col, 2.5, true)
		var hover_y: float = sin(time_elapsed * 4.5 + pos.x) * 3.0
		draw_circle(pos + Vector2(0, -9 + hover_y), 10.0, Color(0.32, 0.14, 0.48))
		draw_circle(pos + Vector2(-3, -10 + hover_y), 2.0, Color(1.0, 0.9, 0.35))
		draw_circle(pos + Vector2(3, -10 + hover_y), 2.0, Color(1.0, 0.9, 0.35))
		for k in range(3):
			var oa: float = time_elapsed * 2.8 + float(k) * TAU / 3.0
			draw_circle(pos + Vector2(cos(oa) * 20.0, -6 + sin(oa) * 9.0), 3.8, col)

	# Nivel e Badge de Especializacao
	draw_circle(pos + Vector2(-18, 16), 9.5, Color(0.05, 0.07, 0.11))
	draw_arc(pos + Vector2(-18, 16), 9.5, 0.0, TAU, 16, Color(1.0, 0.88, 0.35) if lvl >= 3 else col, 1.8, true)
	draw_string(font, pos + Vector2(-22, 21), str(lvl), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)


func _draw_enemy(e: Dictionary) -> void:
	var pos: Vector2 = e["pos"]
	var kind: String = str(e["kind"])
	var flash: float = float(e["hit_flash"])
	var bob: float = abs(sin(float(e["anim"]))) * -3.5
	var r: float = 15.0

	draw_circle(pos + Vector2(0, 10), 16.0 if kind == "raider" else (24.0 if kind == "brute" else 34.0), Color(0, 0, 0, 0.38))

	if kind == "raider":
		r = 15.0
		var body_col: Color = Color(0.14, 0.15, 0.20).lerp(Color.WHITE, flash * 0.8)
		draw_circle(pos + Vector2(0, bob), 14.0, body_col)
		# Orelhas de lobo e olhos vermelhos brilhantes
		draw_colored_polygon(PackedVector2Array([pos + Vector2(-9, -9 + bob), pos + Vector2(-4, -20 + bob), pos + Vector2(0, -11 + bob)]), body_col)
		draw_colored_polygon(PackedVector2Array([pos + Vector2(9, -9 + bob), pos + Vector2(4, -20 + bob), pos + Vector2(0, -11 + bob)]), body_col)
		draw_circle(pos + Vector2(4, -3 + bob), 2.5, Color(1.0, 0.22, 0.18))
		draw_circle(pos + Vector2(10, -2 + bob), 2.5, Color(1.0, 0.22, 0.18))
	elif kind == "brute":
		r = 22.0
		var b_col: Color = Color(0.24, 0.20, 0.32).lerp(Color.WHITE, flash * 0.8)
		draw_rect(Rect2(pos + Vector2(-20, -20 + bob * 0.5), Vector2(40, 38)), b_col)
		draw_rect(Rect2(pos + Vector2(-20, -20 + bob * 0.5), Vector2(40, 38)), Color(0.72, 0.32, 1.0), false, 2.2)
		# Nucleo roxo brilhante no peito
		draw_circle(pos + Vector2(0, -2 + bob * 0.5), 6.5, Color(0.85, 0.40, 1.0))
	else:
		r = 32.0
		var m_col: Color = Color(0.22, 0.14, 0.14).lerp(Color.WHITE, flash * 0.8)
		draw_circle(pos + Vector2(0, bob * 0.4), 30.0, m_col)
		draw_arc(pos + Vector2(0, bob * 0.4), 30.0, 0.0, TAU, 28, Color(1.0, 0.48, 0.14), 3.5, true)
		# Chifres e coroa de magma
		draw_colored_polygon(PackedVector2Array([pos + Vector2(-18, -18), pos + Vector2(-28, -38), pos + Vector2(-8, -24)]), Color(1.0, 0.55, 0.15))
		draw_colored_polygon(PackedVector2Array([pos + Vector2(18, -18), pos + Vector2(28, -38), pos + Vector2(8, -24)]), Color(1.0, 0.55, 0.15))
		draw_circle(pos + Vector2(0, -2), 9.0, Color(1.0, 0.62, 0.18))

	# Efeito visual de Congelamento (Chill) e Atordoamento (Stun)
	if float(e["chill"]) > 0.0:
		draw_arc(pos, r + 5.0, 0.0, TAU, 20, Color(0.45, 0.94, 1.0, 0.85), 2.5, true)
	if float(e["stun"]) > 0.0:
		draw_arc(pos + Vector2(0, -r - 8), 8.0, time_elapsed * 6.0, time_elapsed * 6.0 + PI, 12, Color(1.0, 0.92, 0.3), 2.5, true)

	# Barra de Vida nitida
	var hp_ratio: float = clampf(float(e["hp"]) / maxf(1.0, float(e["max_hp"])), 0.0, 1.0)
	var bw: float = 42.0 if kind == "raider" else (54.0 if kind == "brute" else 76.0)
	draw_rect(Rect2(pos + Vector2(-bw * 0.5, -r - 15), Vector2(bw, 6)), Color(0.06, 0.06, 0.08))
	draw_rect(Rect2(pos + Vector2(-bw * 0.5, -r - 15), Vector2(bw * hp_ratio, 6)), Color(0.28, 0.92, 0.40) if kind != "boss" else Color(1.0, 0.42, 0.18))


func _draw_hero(font: Font) -> void:
	var pos: Vector2 = hero["pos"]
	if float(hero["respawn"]) > 0.0:
		draw_string(font, pos + Vector2(-42, 0), "HEROI: %.1fs" % float(hero["respawn"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.5, 0.4))
		return

	var tgt: Vector2 = hero["target_pos"]
	if pos.distance_to(tgt) > 10.0:
		draw_line(pos, tgt, Color(1.0, 0.88, 0.35, 0.45), 2.0, true)
		draw_circle(tgt, 5.0, Color(1.0, 0.88, 0.35, 0.65))

	# Paladino Dourado
	draw_circle(pos + Vector2(0, 10), 20.0, Color(0, 0, 0, 0.4))
	draw_arc(pos, 26.0, 0.0, TAU, 28, Color(1.0, 0.86, 0.28, 0.55 if active_tool != "move_hero" else 0.95), 3.0, true)
	draw_circle(pos, 18.0, Color(0.95, 0.92, 0.85))
	draw_circle(pos, 18.0, Color(1.0, 0.82, 0.22), false, 3.0)
	# Espada Luminosa
	var sw_ang: float = -0.7 + float(hero["swing"]) * 1.4
	var sw_end: Vector2 = pos + Vector2(cos(sw_ang), sin(sw_ang)) * 28.0
	draw_line(pos + Vector2(6, -2), sw_end, Color(1.0, 0.95, 0.45), 4.5, true)

	var h_ratio: float = clampf(float(hero["hp"]) / maxf(1.0, float(hero["max_hp"])), 0.0, 1.0)
	draw_rect(Rect2(pos + Vector2(-24, -34), Vector2(48, 6)), Color(0.06, 0.06, 0.08))
	draw_rect(Rect2(pos + Vector2(-24, -34), Vector2(48.0 * h_ratio, 6)), Color(0.28, 0.88, 1.0))


func _draw_combat_hud(font: Font) -> void:
	# Barra Superior
	draw_rect(Rect2(0, 0, VIEW_W, 78), Color(0.024, 0.032, 0.052, 0.96))
	draw_line(Vector2(0, 78), Vector2(VIEW_W, 78), Color(0.25, 0.42, 0.58, 0.65), 2.0)

	var t_btns: Array = [
		[BTN_GUARDIAN, "guardian", "Guardiao", "G$70"],
		[BTN_ARCHER, "archer", "Arqueiro", "G$90"],
		[BTN_MYSTIC, "mystic", "Mistico", "G$110"]
	]
	for tb in t_btns:
		var r: Rect2 = tb[0]
		var id: String = str(tb[1])
		var col: Color = TOWER_DATA[id]["color"]
		var active: bool = (active_tool == "build" and selected_tower == id)
		draw_rect(r, Color(0.14, 0.22, 0.30) if active else Color(0.08, 0.11, 0.16))
		draw_rect(r, col, false, 3.0 if active else 1.5)
		draw_string(font, r.position + Vector2(10, 24), str(tb[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
		draw_string(font, r.position + Vector2(10, 46), str(tb[3]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, col)

	# Status Central
	var bname: String = str(BIOMES[selected_biome]["name"])
	draw_string(font, Vector2(396, 30), "Ouro: %d   |   Base: %d/%d   |   Onda: %d" % [gold, lives, max_lives, wave], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.96, 0.85))
	draw_string(font, Vector2(396, 56), "%s  |  Frag: %d  |  Combo: Gelo + Pesado" % [bname, save_mgr.get_shards()], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.65, 0.82, 0.95))

	# Botoes de Controle
	_draw_btn(font, BTN_SPEED, "2x" if game_speed > 1.5 else "1x", Color(0.22, 0.42, 0.24) if game_speed > 1.5 else Color(0.10, 0.14, 0.20), Color(0.4, 0.95, 0.55))
	_draw_btn(font, BTN_PAUSE, "CONT." if is_paused else "PAUSA", Color(0.45, 0.28, 0.12) if is_paused else Color(0.10, 0.14, 0.20), Color(1.0, 0.82, 0.35))
	_draw_btn(font, BTN_RAIN, "CHUVA" if weather_rain else "LIMPO", Color(0.14, 0.30, 0.48) if weather_rain else Color(0.10, 0.14, 0.20), Color(0.55, 0.88, 1.0))
	_draw_btn(font, BTN_MUTE, "MUDO" if sound_mgr.muted else "SOM", Color(0.38, 0.15, 0.15) if sound_mgr.muted else Color(0.10, 0.18, 0.24), Color(0.75, 0.88, 1.0))
	_draw_btn(font, BTN_MENU_BACK, "MENU", Color(0.12, 0.15, 0.22), Color(0.55, 0.65, 0.80))
	_draw_btn(font, BTN_START_WAVE, "ONDA!" if not wave_active else "ATIVO", Color(0.16, 0.44, 0.22) if not wave_active else Color(0.16, 0.18, 0.22), Color(0.42, 1.0, 0.55))

	# Barra Inferior
	draw_rect(Rect2(0, 626, VIEW_W, 94), Color(0.024, 0.032, 0.052, 0.96))
	draw_line(Vector2(0, 626), Vector2(VIEW_W, 626), Color(0.25, 0.42, 0.58, 0.65), 2.0)

	# Magia 1: Meteoro
	var m_ready: bool = (meteor_cd <= 0.0)
	var m_bg: Color = Color(0.48, 0.22, 0.10) if active_tool == "meteor" else (Color(0.28, 0.14, 0.10) if m_ready else Color(0.10, 0.11, 0.14))
	draw_rect(BTN_SPELL_METEOR, m_bg)
	draw_rect(BTN_SPELL_METEOR, Color(1.0, 0.55, 0.20) if m_ready else Color(0.35, 0.35, 0.4), false, 2.5)
	draw_string(font, BTN_SPELL_METEOR.position + Vector2(12, 28), "METEORO ARCANO", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	var m_sub: String = "TOQUE NO MAPA!" if active_tool == "meteor" else ("PRONTO (Toque)" if m_ready else "Recarga: %.1fs" % meteor_cd)
	draw_string(font, BTN_SPELL_METEOR.position + Vector2(12, 52), m_sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.78, 0.42))

	# Magia 2: Sobrecarga
	var o_ready: bool = (overcharge_cd <= 0.0)
	draw_rect(BTN_SPELL_OVERCHARGE, Color(0.36, 0.28, 0.08) if overcharge_timer > 0.0 else (Color(0.14, 0.22, 0.32) if o_ready else Color(0.10, 0.11, 0.14)))
	draw_rect(BTN_SPELL_OVERCHARGE, Color(1.0, 0.88, 0.30) if (o_ready or overcharge_timer > 0.0) else Color(0.35, 0.35, 0.4), false, 2.5)
	draw_string(font, BTN_SPELL_OVERCHARGE.position + Vector2(12, 28), "SOBRECARGA (E)", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	var o_sub: String = "ATIVO: %.1fs (+80%%)" % overcharge_timer if overcharge_timer > 0.0 else ("PRONTO (Todas Torres)" if o_ready else "Recarga: %.1fs" % overcharge_cd)
	draw_string(font, BTN_SPELL_OVERCHARGE.position + Vector2(12, 52), o_sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.92, 0.45))

	# Botao Mover Heroi
	draw_rect(BTN_HERO_MOVE, Color(0.32, 0.28, 0.10) if active_tool == "move_hero" else Color(0.10, 0.15, 0.22))
	draw_rect(BTN_HERO_MOVE, Color(1.0, 0.86, 0.30), false, 2.5 if active_tool == "move_hero" else 1.5)
	draw_string(font, BTN_HERO_MOVE.position + Vector2(12, 28), "MOVER HEROI", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	var h_sub: String = "TOQUE NO MAPA!" if active_tool == "move_hero" else "HP: %.0f/%.0f" % [float(hero["hp"]), float(hero["max_hp"])]
	draw_string(font, BTN_HERO_MOVE.position + Vector2(12, 52), h_sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.55, 0.90, 1.0))

	# Dica contextual central
	var tip: String = "Toque numa torre para Evoluir (Especializacao no Nivel 3!)"
	if active_tool == "meteor":
		tip = "MIRA DO METEORO: toque em qualquer ponto da batalha!"
	elif active_tool == "move_hero":
		tip = "MIRA DO HEROI: toque onde o Paladino deve guardar!"
	elif is_paused:
		tip = "PAUSA TATICA: voce pode construir e evoluir torres com calma!"
	draw_string(font, Vector2(624, 675), tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.76, 0.86, 0.95))

	# Botao Chamar Onda Cedo / Proxima Onda
	var can_early: bool = (wave_active and spawn_left == 0)
	var w_bg: Color = Color(0.16, 0.38, 0.22) if (not wave_active or can_early) else Color(0.10, 0.12, 0.16)
	draw_rect(BTN_CALL_EARLY, w_bg)
	draw_rect(BTN_CALL_EARLY, Color(0.42, 0.98, 0.55) if (not wave_active or can_early) else Color(0.3, 0.35, 0.4), false, 2.0)
	var w_lbl: String = "CHAMAR CEDO (+G$)" if can_early else ("INICIAR ONDA %d" % (wave + 1) if not wave_active else "INIMIGOS: %d" % (enemies.size() + spawn_left))
	draw_string(font, BTN_CALL_EARLY.position + Vector2(16, 40), w_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)


func _draw_btn(font: Font, rect: Rect2, txt: String, bg: Color, border: Color) -> void:
	draw_rect(rect, bg)
	draw_rect(rect, border, false, 1.8)
	draw_string(font, rect.position + Vector2(10, 32), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)


func _draw_upgrade_modal(font: Font) -> void:
	if selected_tower_index < 0 or selected_tower_index >= towers.size():
		modal_state = ""
		return
	var t: Dictionary = towers[selected_tower_index]
	var lvl: int = int(t["level"])
	var col: Color = t["color"]

	draw_rect(PANEL_UPGRADE, Color(0.035, 0.048, 0.075, 0.97))
	draw_rect(PANEL_UPGRADE, col, false, 2.5)
	draw_rect(BTN_CLOSE_UPGRADE, Color(0.55, 0.16, 0.16))
	draw_string(font, BTN_CLOSE_UPGRADE.position + Vector2(13, 27), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE)

	draw_string(font, Vector2(78, 148), "%s — NIVEL %d/5" % [str(t["name"]).to_upper(), lvl], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color.WHITE)
	draw_string(font, Vector2(78, 184), "Dano: %.0f   |   Alcance: %.0f   |   Cadencia: %.2fs" % [float(t["damage"]), float(t["range"]) * float(mods["range_mult"]), float(t["rate"])], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.82, 0.90, 0.96))

	if lvl == 2 and str(t["spec"]) == "":
		draw_string(font, Vector2(78, 224), "ESCOLHA A ESPECIALIZACAO DE NIVEL 3 (G$210):", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1.0, 0.90, 0.35))
		var base: Dictionary = TOWER_DATA[str(t["id"])]
		var sa: Dictionary = base["spec_a"]
		var sb: Dictionary = base["spec_b"]
		var can_sp: bool = (gold >= 210)
		draw_rect(BTN_SPEC_A, Color(0.14, 0.28, 0.24) if can_sp else Color(0.14, 0.15, 0.18))
		draw_rect(BTN_SPEC_A, col, false, 2.0)
		draw_string(font, BTN_SPEC_A.position + Vector2(12, 28), str(sa["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
		draw_string(font, BTN_SPEC_A.position + Vector2(12, 54), str(sa["desc"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.75, 0.95, 0.88))

		draw_rect(BTN_SPEC_B, Color(0.14, 0.24, 0.32) if can_sp else Color(0.14, 0.15, 0.18))
		draw_rect(BTN_SPEC_B, Color(1.0, 0.86, 0.30), false, 2.0)
		draw_string(font, BTN_SPEC_B.position + Vector2(12, 28), str(sb["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
		draw_string(font, BTN_SPEC_B.position + Vector2(12, 54), str(sb["desc"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.88, 0.92, 0.98))
	else:
		var cost: int = 85 + lvl * 70
		var can_up: bool = (lvl < 5 and gold >= cost)
		draw_rect(BTN_UPGRADE_MAIN, Color(0.16, 0.40, 0.22) if can_up else Color(0.16, 0.18, 0.22))
		var lbl: String = "NIVEL MAXIMO" if lvl >= 5 else "EVOLUIR (G$%d)" % cost
		draw_string(font, BTN_UPGRADE_MAIN.position + Vector2(36, 33), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)

	var refund: int = int(round(float(t["invested"]) * 0.65))
	draw_rect(BTN_SELL_TOWER, Color(0.45, 0.16, 0.16))
	draw_string(font, BTN_SELL_TOWER.position + Vector2(16, 33), "VENDER (+G$%d)" % refund, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)


func _draw_blessing_modal(font: Font) -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.72))
	draw_string(font, Vector2(390, 145), "BENCAOS DA FENDA — ESCOLHA 1 PODER", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(1.0, 0.90, 0.35))
	draw_string(font, Vector2(455, 180), "Toque em uma carta para fortalecer toda a partida", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.78, 0.88, 0.96))

	for i in range(blessing_choices.size()):
		var c: Dictionary = blessing_choices[i]
		var card: Rect2 = Rect2(140 + i * 340, 210, 315, 290)
		var col: Color = c["color"]
		draw_rect(card, Color(0.055, 0.075, 0.12, 0.98))
		draw_rect(card, col, false, 3.0)
		draw_circle(card.position + Vector2(157, 74), 34.0, Color(col.r, col.g, col.b, 0.25))
		draw_arc(card.position + Vector2(157, 74), 34.0, 0.0, TAU, 28, col, 3.0, true)
		draw_string(font, card.position + Vector2(22, 152), str(c["title"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, col)
		draw_string(font, card.position + Vector2(22, 196), str(c["desc"]), HORIZONTAL_ALIGNMENT_LEFT, 275, 15, Color.WHITE)
		draw_string(font, card.position + Vector2(74, 260), "TOQUE PARA ESCOLHER", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.48, 0.98, 0.58))


func _draw_gameover_modal(font: Font) -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.78))
	var box: Rect2 = Rect2(350, 155, 580, 415)
	draw_rect(box, Color(0.05, 0.07, 0.11, 0.98))
	draw_rect(box, Color(0.92, 0.30, 0.28), false, 3.0)

	draw_string(font, Vector2(532, 225), "FIM DE JOGO", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(1.0, 0.38, 0.35))
	draw_string(font, Vector2(430, 284), "Cenario: %s" % str(BIOMES[selected_biome]["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE)
	draw_string(font, Vector2(430, 322), "Ondas Sobrevividas: %d   (Recorde: %d)" % [wave, save_mgr.get_best_wave(selected_biome)], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.80, 0.90, 1.0))
	draw_string(font, Vector2(430, 358), "Inimigos Abatidos: %d" % total_kills, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.80, 0.90, 1.0))
	draw_string(font, Vector2(430, 405), "Fragmentos da Fenda Ganhos: +%d  (Total: %d)" % [shards_earned_run, save_mgr.get_shards()], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.88, 0.32))
	draw_string(font, Vector2(430, 438), "Use seus Fragmentos na Forja Permanente do Menu!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.55, 0.95, 0.65))

	_draw_btn(font, BTN_RESTART, "   JOGAR NOVAMENTE", Color(0.16, 0.44, 0.22), Color(0.42, 1.0, 0.55))
	_draw_btn(font, BTN_TO_MENU, "      MENU / FORJA", Color(0.14, 0.22, 0.34), Color(0.55, 0.85, 1.0))


func _draw_main_menu(font: Font) -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0.02, 0.03, 0.055, 0.58))

	draw_string(font, Vector2(360, 102), "GUARDIAN RIFT TD", HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color(1.0, 0.88, 0.35))
	draw_string(font, Vector2(355, 140), "V3.0 COMPLETE — Fantasia Arcana, Clima Vivo & Sons Naturais", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.75, 0.90, 1.0))
	draw_string(font, Vector2(455, 198), "ESCOLHA O CENARIO PARA JOGAR:", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE)

	# Botao Mute no canto
	_draw_btn(font, BTN_MENU_MUTE, "SOM: OFF" if sound_mgr.muted else "SOM: ON", Color(0.35, 0.14, 0.14) if sound_mgr.muted else Color(0.12, 0.24, 0.34), Color(0.55, 0.88, 1.0))

	# 4 Cards de Cenarios
	for i in range(4):
		var b: Dictionary = BIOMES[i]
		var card: Rect2 = Rect2(68 + i * 292, 232, 272, 290)
		var sel: bool = (i == selected_biome)
		var acc: Color = b["accent"]
		draw_rect(card, Color(0.05, 0.08, 0.13, 0.94))
		draw_rect(card, acc if sel else Color(0.25, 0.32, 0.42), false, 4.0 if sel else 1.8)

		# Mini-preview visual do bioma no topo do card
		var prev: Rect2 = Rect2(card.position + Vector2(14, 14), Vector2(244, 102))
		draw_rect(prev, b["bg"])
		draw_line(prev.position + Vector2(14, 52), prev.position + Vector2(230, 52), b["road_inner"], 14.0, true)
		draw_circle(prev.position + Vector2(32, 52), 14.0, Color(0.78, 0.38, 1.0))
		draw_circle(prev.position + Vector2(214, 52), 14.0, Color(1.0, 0.78, 0.25))
		if i == 3:
			draw_line(prev.position + Vector2(120, 4), prev.position + Vector2(138, 42), Color(0.78, 0.95, 1.0), 3.0)
			draw_line(prev.position + Vector2(138, 42), prev.position + Vector2(124, 88), Color(0.78, 0.95, 1.0), 3.0)
			draw_string(font, prev.position + Vector2(10, 22), "NOVO!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.92, 0.32))

		draw_string(font, card.position + Vector2(16, 152), "MUNDO %d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, acc)
		draw_string(font, card.position + Vector2(16, 178), str(b["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		draw_string(font, card.position + Vector2(16, 206), str(b["sub"]), HORIZONTAL_ALIGNMENT_LEFT, 240, 13, Color(0.72, 0.84, 0.94))
		draw_string(font, card.position + Vector2(16, 250), "Recorde: Onda %d" % save_mgr.get_best_wave(i), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.88, 0.35))
		if sel:
			draw_string(font, card.position + Vector2(16, 276), "SELECIONADO", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.42, 1.0, 0.55))

	# Botoes Inferiores do Menu
	_draw_btn(font, BTN_MENU_MODE, "  MODO: INFINITO" if infinite_mode else "  MODO: CAMPANHA", Color(0.16, 0.30, 0.22) if infinite_mode else Color(0.12, 0.18, 0.26), Color(0.45, 0.95, 0.60))
	_draw_btn(font, BTN_MENU_FORGE, "  FORJA (%d FRAG.)" % save_mgr.get_shards(), Color(0.28, 0.20, 0.10), Color(1.0, 0.84, 0.30))

	draw_rect(BTN_MENU_PLAY, Color(0.16, 0.48, 0.24))
	draw_rect(BTN_MENU_PLAY, Color(0.45, 1.0, 0.58), false, 3.0)
	draw_string(font, BTN_MENU_PLAY.position + Vector2(96, 47), "JOGAR AGORA", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)

	if modal_state == "forge":
		_draw_forge_modal(font)


func _draw_forge_modal(font: Font) -> void:
	draw_rect(Rect2(0, 0, VIEW_W, VIEW_H), Color(0, 0, 0, 0.80))
	var panel: Rect2 = Rect2(150, 90, 990, 540)
	draw_rect(panel, Color(0.05, 0.068, 0.105, 0.98))
	draw_rect(panel, Color(1.0, 0.84, 0.30), false, 3.0)

	draw_rect(BTN_CLOSE_MODAL, Color(0.55, 0.16, 0.16))
	draw_string(font, BTN_CLOSE_MODAL.position + Vector2(15, 30), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)

	draw_string(font, Vector2(190, 142), "FORJA PERMANENTE DA FENDA — Fragmentos: %d" % save_mgr.get_shards(), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.88, 0.35))
	draw_string(font, Vector2(190, 172), "Melhorias salvas automaticamente no seu dispositivo para todas as partidas!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.75, 0.86, 0.95))

	for i in range(FORGE_ITEMS.size()):
		var it: Dictionary = FORGE_ITEMS[i]
		var key: String = str(it["key"])
		var lvl: int = save_mgr.get_forge_level(key)
		var cost: int = save_mgr.get_forge_cost(key)
		var can_buy: bool = (lvl < 5 and save_mgr.get_shards() >= cost)
		var row: Rect2 = Rect2(190, 190 + i * 82, 900, 68)

		draw_rect(row, Color(0.11, 0.18, 0.24) if can_buy else Color(0.08, 0.10, 0.14))
		draw_rect(row, Color(1.0, 0.86, 0.32) if can_buy else Color(0.28, 0.32, 0.40), false, 2.0)
		draw_string(font, row.position + Vector2(20, 28), "%s  (Nivel %d/5)" % [str(it["name"]), lvl], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		draw_string(font, row.position + Vector2(20, 52), str(it["desc"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.62, 0.88, 0.96))

		var act: String = "MAXIMO" if lvl >= 5 else "MELHORAR (%d Frag.)" % cost
		var acol: Color = Color(1.0, 0.86, 0.30) if lvl >= 5 else (Color(0.42, 1.0, 0.55) if can_buy else Color(0.55, 0.58, 0.65))
		draw_string(font, row.position + Vector2(680, 40), act, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, acol)
