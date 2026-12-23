extends Node2D

const MAP_W: int = 1280
const MAP_H: int = 720

var save_manager: RefCounted
var art: RefCounted
var tex: Dictionary = {}

var fragments: int = 0
var game_running: bool = false
var wave_current: int = 0
var wave_max: int = 8
var castle_hp: int = 20
var castle_max: int = 20
var gold: int = 350

var enemies: Array = []
var towers: Array = []
var projectiles: Array = []
var particles: Array = []

var selected_tower_pos: Vector2 = Vector2.ZERO
var selected_tower_type: String = ""
var tower_placement_preview: bool = false

var hero_pos: Vector2 = Vector2(400, 360)
var hero_target: Vector2 = Vector2(400, 360)
var hero_hp: int = 150
var hero_max_hp: int = 150
var hero_strike_cd: float = 0.0

var selected_world: int = 0
var road_points: Array = []
var tower_slots: Array = []

# Definição dos 6 Inimigos (Monstros da Floresta + Orcs)
var enemy_defs: Dictionary = {
	"wolf": {
		"name": "Lobo Sombrio", "hp": 40, "speed": 105.0, "fragments": 1,
		"color": Color(0.2, 0.25, 0.35), "size": 18, "desc": "Matilha veloz"
	},
	"spider": {
		"name": "Aranha Venenosa", "hp": 65, "speed": 78.0, "fragments": 2,
		"color": Color(0.3, 0.85, 0.25), "size": 22, "desc": "Veneno debilita torres"
	},
	"orc_scout": {
		"name": "Orc Batedor", "hp": 75, "speed": 86.0, "fragments": 2,
		"color": Color(0.28, 0.72, 0.32), "size": 20, "desc": "Esquiva ágil"
	},
	"orc_shaman": {
		"name": "Orc Xamã", "hp": 130, "speed": 55.0, "fragments": 4,
		"color": Color(0.48, 0.18, 0.70), "size": 22, "desc": "Cura aliados"
	},
	"ent": {
		"name": "Ent Corrompido", "hp": 290, "speed": 38.0, "fragments": 8,
		"color": Color(0.32, 0.22, 0.14), "size": 32, "desc": "Mini-Chefe Resistente"
	},
	"orc_warlord": {
		"name": "Senhor da Guerra", "hp": 550, "speed": 32.0, "fragments": 16,
		"color": Color(0.68, 0.22, 0.18), "size": 36, "desc": "Chefe da Horda"
	}
}

var wave_spawn_queue: Array = []
var spawn_timer: float = 0.0

var upgrade_costs: Dictionary = {
	"atk": 12, "spd": 15, "range": 15, "gold": 20,
	"hero_hp": 15, "hero_dmg": 18, "castle": 25, "mana": 30
}

var upgrade_levels: Dictionary = {
	"atk": 0, "spd": 0, "range": 0, "gold": 0,
	"hero_hp": 0, "hero_dmg": 0, "castle": 0, "mana": 0
}

func _ready() -> void:
	if ResourceLoader.exists("res://scripts/SaveManager.gd"):
		save_manager = load("res://scripts/SaveManager.gd").new()
		var sdata: Dictionary = save_manager.load_game()
		fragments = sdata.get("fragments", 0)
		upgrade_levels = sdata.get("upgrades", upgrade_levels.duplicate())
	
	art = load("res://scripts/VisualArt.gd").new()
	tex = art.build_all()
	
	_load_world(0)

func _load_world(idx: int) -> void:
	selected_world = idx
	road_points.clear()
	tower_slots.clear()
	
	road_points = [
		Vector2(140, 480), Vector2(340, 480), Vector2(340, 220),
		Vector2(650, 220), Vector2(650, 470), Vector2(920, 470),
		Vector2(920, 280), Vector2(1160, 280)
	]
	
	tower_slots = [
		Vector2(250, 360), Vector2(440, 290), Vector2(520, 400),
		Vector2(780, 210), Vector2(790, 410), Vector2(1040, 360)
	]

func _process(delta: float) -> void:
	if not game_running:
		queue_redraw()
		return
	
	hero_strike_cd = max(0.0, hero_strike_cd - delta)
	
	# Spawn de Inimigos
	if wave_spawn_queue.size() > 0:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			var etype: String = wave_spawn_queue.pop_front()
			_spawn_enemy(etype)
			spawn_timer = 0.9
	
	# Movimento do Herói
	if hero_pos.distance_to(hero_target) > 5.0:
		var dir: Vector2 = (hero_target - hero_pos).normalized()
		hero_pos += dir * 120.0 * delta
	
	# Combate do Herói
	if hero_strike_cd <= 0.0 and enemies.size() > 0:
		var best_e: Dictionary = {}
		var best_d: float = 9999.0
		for e in enemies:
			var d: float = hero_pos.distance_to(e.pos)
			if d < 65.0 and d < best_d:
				best_d = d
				best_e = e
		if best_e.size() > 0:
			var base_dmg: int = 18 + upgrade_levels["hero_dmg"] * 4
			best_e.hp -= base_dmg
			hero_strike_cd = 1.1
			_add_spark(best_e.pos, Color(1.0, 0.85, 0.2), 12)
	
	# Atualizar Inimigos
	var i: int = enemies.size() - 1
	while i >= 0:
		var e: Dictionary = enemies[i]
		
		# Cura do Xamã
		if e.type == "orc_shaman":
			for ally in enemies:
				if ally != e and e.pos.distance_to(ally.pos) < 120.0:
					ally.hp = min(ally.max_hp, ally.hp + int(5.0 * delta))
		
		var path_speed: float = e.speed
		var target_pt: Vector2 = road_points[e.pt_idx]
		var step: float = path_speed * delta
		var dist: float = e.pos.distance_to(target_pt)
		
		if dist <= step:
			e.pos = target_pt
			e.pt_idx += 1
			if e.pt_idx >= road_points.size():
				castle_hp = max(0, castle_hp - 1)
				enemies.remove_at(i)
				if castle_hp <= 0:
					_end_game(false)
				i -= 1
				continue
		else:
			e.pos += (target_pt - e.pos).normalized() * step
		
		if e.hp <= 0:
			fragments += e.frags
			gold += 12 + upgrade_levels["gold"] * 2
			_add_spark(e.pos, e.color, 15)
			enemies.remove_at(i)
		i -= 1
	
	# Torres Atacando
	for t in towers:
		t.cooldown = max(0.0, t.cooldown - delta)
		if t.cooldown <= 0.0:
			var target: Dictionary = {}
			var max_progress: float = -1.0
			var trange: float = t.range + upgrade_levels["range"] * 12
			
			for e in enemies:
				var dist_e: float = t.pos.distance_to(e.pos)
				if dist_e <= trange and e.pt_idx > max_progress:
					max_progress = e.pt_idx
					target = e
			
			if target.size() > 0:
				var base_dmg: int = t.dmg + upgrade_levels["atk"] * 3
				target.hp -= base_dmg
				t.cooldown = t.max_cooldown * (1.0 - upgrade_levels["spd"] * 0.05)
				
				if t.type == "mystic":
					_add_projectile(t.pos, target.pos, Color(0.7, 0.3, 1.0), 3.0)
					_add_spark(target.pos, Color(0.8, 0.4, 1.0), 8)
				elif t.type == "archer":
					_add_projectile(t.pos, target.pos, Color(0.3, 0.9, 0.4), 2.2)
				else:
					_add_spark(target.pos, Color(0.2, 0.6, 1.0), 14)
	
	# Atualizar Projéteis e Partículas
	var p_idx: int = projectiles.size() - 1
	while p_idx >= 0:
		var p: Dictionary = projectiles[p_idx]
		p.t += delta * 4.5
		if p.t >= 1.0:
			projectiles.remove_at(p_idx)
		p_idx -= 1
		
	var pt_idx: int = particles.size() - 1
	while pt_idx >= 0:
		var pt: Dictionary = particles[pt_idx]
		pt.life -= delta
		pt.pos += pt.vel * delta
		if pt.life <= 0.0:
			particles.remove_at(pt_idx)
		pt_idx -= 1
		
	if enemies.size() == 0 and wave_spawn_queue.size() == 0:
		if wave_current < wave_max:
			wave_current += 1
			_start_wave()
		else:
			_end_game(true)
			
	queue_redraw()

func _start_wave() -> void:
	wave_spawn_queue.clear()
	
	# Ondas progressivas com Monstros da Floresta + Orcs
	if wave_current == 1:
		wave_spawn_queue = ["wolf", "wolf", "wolf", "orc_scout"]
	elif wave_current == 2:
		wave_spawn_queue = ["wolf", "spider", "wolf", "spider", "orc_scout"]
	elif wave_current == 3:
		wave_spawn_queue = ["spider", "orc_scout", "orc_scout", "orc_shaman"]
	elif wave_current == 4:
		wave_spawn_queue = ["wolf", "wolf", "ent", "orc_scout"] # Mini-Chefe da Floresta
	elif wave_current == 5:
		wave_spawn_queue = ["spider", "spider", "orc_shaman", "orc_scout", "orc_shaman"]
	elif wave_current == 6:
		wave_spawn_queue = ["ent", "wolf", "wolf", "orc_shaman", "ent"]
	elif wave_current == 7:
		wave_spawn_queue = ["wolf", "spider", "orc_scout", "orc_shaman", "orc_warlord"]
	else:
		wave_spawn_queue = ["ent", "orc_shaman", "ent", "orc_warlord", "orc_warlord"]
		
	spawn_timer = 0.5

func _spawn_enemy(etype: String) -> void:
	var def: Dictionary = enemy_defs[etype]
	var e: Dictionary = {
		"type": etype,
		"name": def["name"],
		"hp": def["hp"] + wave_current * 10,
		"max_hp": def["hp"] + wave_current * 10,
		"speed": def["speed"],
		"frags": def["fragments"],
		"color": def["color"],
		"size": def["size"],
		"pos": road_points[0],
		"pt_idx": 1
	}
	enemies.append(e)

func _add_spark(pos: Vector2, col: Color, count: int) -> void:
	for i in range(count):
		var ang: float = randf_range(0, TAU)
		var spd: float = randf_range(40, 140)
		particles.append({
			"pos": pos,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"col": col,
			"size": randf_range(3, 6),
			"life": randf_range(0.3, 0.7)
		})

func _add_projectile(start: Vector2, end: Vector2, col: Color, rad: float) -> void:
	projectiles.append({"start": start, "end": end, "col": col, "rad": rad, "t": 0.0})

func _end_game(victory: bool) -> void:
	game_running = false
	if victory:
		fragments += 30 + wave_current * 5
	if save_manager:
		save_manager.save_game({"fragments": fragments, "upgrades": upgrade_levels})

func _draw() -> void:
	# Fundo do Mapa
	draw_rect(Rect2(0, 0, MAP_W, MAP_H), Color(0.08, 0.12, 0.10))
	
	# Estrada
	for i in range(road_points.size() - 1):
		draw_line(road_points[i], road_points[i+1], Color(0.24, 0.26, 0.32), 48.0)
		draw_line(road_points[i], road_points[i+1], Color(0.35, 0.38, 0.44), 38.0)
	
	# Portal e Fortaleza
	if tex.has("portal"):
		draw_texture(tex["portal"], road_points[0] - Vector2(48, 48))
	if tex.has("fortress"):
		draw_texture(tex["fortress"], road_points[road_points.size()-1] - Vector2(48, 48))
	
	# Slots de Construção
	for slot in tower_slots:
		var has_tower: bool = false
		for t in towers:
			if t.pos == slot:
				has_tower = true
				break
		if not has_tower:
			draw_circle(slot, 24, Color(0.35, 0.45, 0.35, 0.55))
			draw_circle(slot, 20, Color(0.18, 0.26, 0.18, 0.80))
	
	# Torres
	for t in towers:
		var key: String = "tower_%s_%d" % [t.type, t.level]
		if tex.has(key):
			draw_texture(tex[key], t.pos - Vector2(32, 32))
			draw_circle(t.pos + Vector2(0, -28), 7, Color(0.1, 0.9, 1.0))
			draw_string(ThemeDB.fallback_font, t.pos + Vector2(-4, -25), str(t.level), HORIZONTAL_ALIGNMENT_CENTER, -1, 10, Color.BLACK)
	
	# Herói
	if tex.has("hero"):
		draw_texture(tex["hero"], hero_pos - Vector2(32, 32))
		draw_rect(Rect2(hero_pos.x - 20, hero_pos.y - 42, 40, 4), Color(0.2, 0.2, 0.2))
		var hp_w: float = float(hero_hp) / hero_max_hp * 40.0
		draw_rect(Rect2(hero_pos.x - 20, hero_pos.y - 42, hp_w, 4), Color(0.2, 0.85, 0.3))
	
	# Inimigos
	for e in enemies:
		var key: String = "enemy_%s" % e.type
		if tex.has(key):
			draw_texture(tex[key], e.pos - Vector2(32, 32))
		else:
			draw_circle(e.pos, e.size, e.color)
		
		# Barra de Vida
		draw_rect(Rect2(e.pos.x - 16, e.pos.y - 32, 32, 3), Color(0.15, 0.15, 0.15))
		var ehp_w: float = float(e.hp) / e.max_hp * 32.0
		draw_rect(Rect2(e.pos.x - 16, e.pos.y - 32, ehp_w, 3), Color(0.85, 0.15, 0.15))
	
	# Projéteis e Partículas
	for p in projectiles:
		var cur: Vector2 = p.start.lerp(p.end, p.t)
		draw_circle(cur, p.rad, p.col)
	for pt in particles:
		draw_circle(pt.pos, pt.size, pt.col)
	
	# Menu Inicial / Interface HUD
	_draw_hud()

func _draw_hud() -> void:
	# Caixa Superior de Status
	draw_rect(Rect2(20, 20, 320, 50), Color(0.12, 0.15, 0.18, 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(35, 42), "✦ Fragmentos: %d" % fragments, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.85, 0.2))
	draw_string(ThemeDB.fallback_font, Vector2(35, 62), "Onda: %d/%d  |  Ouro: %d  |  Castelo: %d/%d" % [wave_current, wave_max, gold, castle_hp, castle_max], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.85, 0.90, 0.95))

	if not game_running:
		# Menu de Melhorias e Forja
		draw_rect(Rect2(360, 160, 560, 420), Color(0.10, 0.12, 0.16, 0.95))
		draw_string(ThemeDB.fallback_font, Vector2(640, 205), "GUARDIAN RIFT TD — V5.0", HORIZONTAL_ALIGNMENT_CENTER, -1, 22, Color(1.0, 0.82, 0.25))
		draw_string(ThemeDB.fallback_font, Vector2(640, 230), "Floresta Sombria & Horda Orc", HORIZONTAL_ALIGNMENT_CENTER, -1, 12, Color(0.55, 0.82, 0.92))
		
		# Botão Iniciar Batalha
		draw_rect(Rect2(520, 260, 240, 48), Color(0.18, 0.48, 0.26))
		draw_string(ThemeDB.fallback_font, Vector2(640, 290), "INICIAR BATALHA", HORIZONTAL_ALIGNMENT_CENTER, -1, 14, Color.WHITE)
		
		# Upgrade Atk
		draw_rect(Rect2(390, 340, 230, 42), Color(0.16, 0.20, 0.25))
		draw_string(ThemeDB.fallback_font, Vector2(405, 365), "Dano das Torres (Lvl %d): %d Fr." % [upgrade_levels["atk"], upgrade_costs["atk"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)
		
		# Upgrade Spd
		draw_rect(Rect2(660, 340, 230, 42), Color(0.16, 0.20, 0.25))
		draw_string(ThemeDB.fallback_font, Vector2(675, 365), "Velocidade (Lvl %d): %d Fr." % [upgrade_levels["spd"], upgrade_costs["spd"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mpos: Vector2 = event.position
		
		if not game_running:
			# Clique no botão Iniciar Batalha
			if Rect2(520, 260, 240, 48).has_point(mpos):
				game_running = true
				wave_current = 1
				gold = 350
				castle_hp = castle_max
				enemies.clear()
				towers.clear()
				_start_wave()
				queue_redraw()
				return
				
			# Upgrade Atk
			if Rect2(390, 340, 230, 42).has_point(mpos) and fragments >= upgrade_costs["atk"]:
				fragments -= upgrade_costs["atk"]
				upgrade_levels["atk"] += 1
				upgrade_costs["atk"] = int(upgrade_costs["atk"] * 1.4)
				_save_state()
				
			# Upgrade Spd
			if Rect2(660, 340, 230, 42).has_point(mpos) and fragments >= upgrade_costs["spd"]:
				fragments -= upgrade_costs["spd"]
				upgrade_levels["spd"] += 1
				upgrade_costs["spd"] = int(upgrade_costs["spd"] * 1.4)
				_save_state()
				
			queue_redraw()
			return
			
		# Durante a Batalha: Construção de Torres
		for slot in tower_slots:
			if mpos.distance_to(slot) < 26.0:
				var found: bool = false
				for t in towers:
					if t.pos == slot:
						found = true
						if t.level < 3 and gold >= 150:
							t.level += 1
							gold -= 150
							_add_spark(slot, Color(1.0, 0.85, 0.2), 16)
						break
				if not found and gold >= 100:
					towers.append({
						"pos": slot,
						"type": ["guardian", "archer", "mystic"][randi() % 3],
						"level": 1,
						"range": 160.0,
						"dmg": 15,
						"cooldown": 0.0,
						"max_cooldown": 1.2
					})
					gold -= 100
					_add_spark(slot, Color(0.2, 0.8, 1.0), 12)
				queue_redraw()
				break

func _save_state() -> void:
	if save_manager:
		save_manager.save_game({"fragments": fragments, "upgrades": upgrade_levels})
