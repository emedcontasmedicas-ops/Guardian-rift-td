extends RefCounted

# ==============================================================================
# GUARDIAN RIFT TD - V4.0 PROCEDURAL HD SPRITE & TERRAIN BAKER (Godot 4.3 Native)
# Usa Image RGBA8 por referencia com contorno escuro, luz direcional e relevo.
# ==============================================================================

var textures: Dictionary = {}


func build_all() -> Dictionary:
	textures.clear()
	# Terrenos sem emenda (128x128) para os 4 biomas
	textures["ground_0"] = _bake_ground(0)
	textures["ground_1"] = _bake_ground(1)
	textures["ground_2"] = _bake_ground(2)
	textures["ground_3"] = _bake_ground(3)

	# Elementos de cenario
	textures["tree_0"] = _bake_tree(Color(0.14, 0.36, 0.22), Color(0.24, 0.56, 0.32))
	textures["tree_1"] = _bake_tree(Color(0.24, 0.44, 0.56), Color(0.62, 0.86, 0.96))
	textures["tree_2"] = _bake_rock_spire(Color(0.22, 0.14, 0.14), Color(0.95, 0.42, 0.15))
	textures["tree_3"] = _bake_tree(Color(0.12, 0.26, 0.34), Color(0.22, 0.46, 0.56))
	textures["portal"] = _bake_portal()
	textures["fortress"] = _bake_fortress()

	# Torres (3 tipos x 3 niveis)
	for lvl in [1, 2, 3]:
		textures["tower_guardian_%d" % lvl] = _bake_tower_guardian(lvl)
		textures["tower_archer_%d" % lvl] = _bake_tower_archer(lvl)
		textures["tower_mystic_%d" % lvl] = _bake_tower_mystic(lvl)
	textures["turret_crossbow"] = _bake_crossbow()

	# Heroi & Inimigos (incluindo Orcs e Mini-Chefe)
	textures["hero"] = _bake_hero()
	textures["enemy_wraith"] = _bake_wraith()
	textures["enemy_golem"] = _bake_golem()
	textures["enemy_orc_scout"] = _bake_orc_scout()
	textures["enemy_orc_shaman"] = _bake_orc_shaman()
	textures["enemy_orc_warlord"] = _bake_orc_warlord()

	return textures


# --- Helpers de Image RGBA8 (Passado por Referencia) --------------------------

func _new_img(w: int, h: int) -> Image:
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	return img


func _set_px(img: Image, w: int, h: int, x: int, y: int, col: Color) -> void:
	if x < 0 or x >= w or y < 0 or y >= h:
		return
	var a: float = col.a
	if a >= 0.99:
		img.set_pixel(x, y, Color(col.r, col.g, col.b, 1.0))
	elif a > 0.01:
		var dst: Color = img.get_pixel(x, y)
		var out_a: float = a + dst.a * (1.0 - a)
		if out_a > 0.001:
			var r: float = (col.r * a + dst.r * dst.a * (1.0 - a)) / out_a
			var g: float = (col.g * a + dst.g * dst.a * (1.0 - a)) / out_a
			var b: float = (col.b * a + dst.b * dst.a * (1.0 - a)) / out_a
			img.set_pixel(x, y, Color(r, g, b, out_a))


func _fill_circle(img: Image, w: int, h: int, cx: float, cy: float, r: float, col: Color, shaded: bool = true) -> void:
	var min_x: int = max(0, int(floor(cx - r - 1.0)))
	var max_x: int = min(w - 1, int(ceil(cx + r + 1.0)))
	var min_y: int = max(0, int(floor(cy - r - 1.0)))
	var max_y: int = min(h - 1, int(ceil(cy + r + 1.0)))
	var r2: float = r * r
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx: float = float(x) - cx
			var dy: float = float(y) - cy
			if dx * dx + dy * dy <= r2:
				var c: Color = col
				if shaded and r > 2.0:
					var light: float = clampf((-dx - dy) / (r * 2.2), -0.25, 0.25)
					c = col.lightened(light) if light > 0.0 else col.darkened(-light)
				_set_px(img, w, h, x, y, c)


func _fill_ellipse(img: Image, w: int, h: int, cx: float, cy: float, rx: float, ry: float, col: Color, shaded: bool = true) -> void:
	var min_x: int = max(0, int(floor(cx - rx - 1.0)))
	var max_x: int = min(w - 1, int(ceil(cx + rx + 1.0)))
	var min_y: int = max(0, int(floor(cy - ry - 1.0)))
	var max_y: int = min(h - 1, int(ceil(cy + ry + 1.0)))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var nx: float = (float(x) - cx) / max(0.1, rx)
			var ny: float = (float(y) - cy) / max(0.1, ry)
			if nx * nx + ny * ny <= 1.0:
				var c: Color = col
				if shaded:
					var light: float = clampf((-nx - ny) * 0.16, -0.24, 0.24)
					c = col.lightened(light) if light > 0.0 else col.darkened(-light)
				_set_px(img, w, h, x, y, c)


func _fill_rect(img: Image, w: int, h: int, rx: int, ry: int, rw: int, rh: int, col: Color, bevel: bool = true) -> void:
	for y in range(max(0, ry), min(h, ry + rh)):
		for x in range(max(0, rx), min(w, rx + rw)):
			var c: Color = col
			if bevel:
				if y == ry or x == rx:
					c = col.lightened(0.22)
				elif y == ry + rh - 1 or x == rx + rw - 1:
					c = col.darkened(0.25)
			_set_px(img, w, h, x, y, c)


func _fill_line(img: Image, w: int, h: int, x0: float, y0: float, x1: float, y1: float, radius: float, col: Color) -> void:
	var steps: int = max(1, int(ceil(Vector2(x0, y0).distance_to(Vector2(x1, y1)) * 1.5)))
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		_fill_circle(img, w, h, lerpf(x0, x1, t), lerpf(y0, y1, t), radius, col, false)


func _apply_ink_outline(img: Image, w: int, h: int, outline_col: Color) -> void:
	var copy: Image = img.duplicate()
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			if copy.get_pixel(x, y).a < 0.05:
				var has_neighbor: bool = (
					copy.get_pixel(x, y - 1).a > 0.7 or
					copy.get_pixel(x, y + 1).a > 0.7 or
					copy.get_pixel(x - 1, y).a > 0.7 or
					copy.get_pixel(x + 1, y).a > 0.7
				)
				if has_neighbor:
					img.set_pixel(x, y, outline_col)


func _finish_tex(img: Image, w: int, h: int, add_outline: bool = true) -> ImageTexture:
	if add_outline:
		_apply_ink_outline(img, w, h, Color(0.05, 0.06, 0.09, 0.96))
	return ImageTexture.create_from_image(img)


# --- Geradores de Textura de Terreno ------------------------------------------

func _bake_ground(world_idx: int) -> ImageTexture:
	var w: int = 128
	var h: int = 128
	var img: Image = _new_img(w, h)
	var base_colors: Array = [
		Color(0.11, 0.17, 0.14),
		Color(0.12, 0.20, 0.28),
		Color(0.15, 0.09, 0.08),
		Color(0.09, 0.14, 0.20)
	]
	var detail_colors: Array = [
		Color(0.17, 0.27, 0.20),
		Color(0.22, 0.35, 0.46),
		Color(0.25, 0.13, 0.10),
		Color(0.14, 0.22, 0.30)
	]
	var c0: Color = base_colors[world_idx]
	var c1: Color = detail_colors[world_idx]

	for y in range(h):
		for x in range(w):
			var n: float = sin(float(x) * 0.147) * cos(float(y) * 0.147) + 0.5 * sin(float(x + y) * 0.294)
			var mix_v: float = clampf(0.5 + n * 0.35, 0.0, 1.0)
			img.set_pixel(x, y, c0.lerp(c1, mix_v))

	var local_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	local_rng.seed = 4000 + world_idx * 77
	for i in range(95):
		var px: int = local_rng.randi_range(2, w - 3)
		var py: int = local_rng.randi_range(2, h - 3)
		if world_idx == 0 or world_idx == 3:
			img.set_pixel(px, py, c1.lightened(0.22))
			img.set_pixel(px, py - 1, c1.lightened(0.32))
		elif world_idx == 1:
			_fill_circle(img, w, h, float(px), float(py), 1.6, Color(0.75, 0.92, 1.0, 0.35), false)
		elif world_idx == 2:
			_set_px(img, w, h, px, py, Color(1.0, 0.42, 0.12, 0.55))

	return _finish_tex(img, w, h, false)


# --- Elementos de Cenario -----------------------------------------------------

func _bake_tree(dark_c: Color, light_c: Color) -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 54, 18, 6, Color(0.02, 0.03, 0.04, 0.5), false)
	_fill_rect(img, s, s, 28, 36, 8, 18, Color(0.34, 0.22, 0.14), true)
	_fill_circle(img, s, s, 24, 30, 13, dark_c, true)
	_fill_circle(img, s, s, 40, 30, 13, dark_c, true)
	_fill_circle(img, s, s, 32, 22, 15, light_c, true)
	_fill_circle(img, s, s, 28, 18, 7, light_c.lightened(0.22), false)
	return _finish_tex(img, s, s, true)


func _bake_rock_spire(rock_c: Color, glow_c: Color) -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 54, 20, 6, Color(0.02, 0.03, 0.04, 0.55), false)
	_fill_ellipse(img, s, s, 32, 40, 18, 14, rock_c, true)
	_fill_ellipse(img, s, s, 28, 28, 11, 16, rock_c.lightened(0.12), true)
	_fill_line(img, s, s, 24, 42, 34, 24, 1.5, glow_c)
	_fill_line(img, s, s, 36, 44, 28, 32, 1.2, glow_c.lightened(0.25))
	return _finish_tex(img, s, s, true)


func _bake_portal() -> ImageTexture:
	var s: int = 96
	var img: Image = _new_img(s, s)
	_fill_circle(img, s, s, 48, 48, 38, Color(0.22, 0.20, 0.28), true)
	_fill_circle(img, s, s, 48, 48, 28, Color(0.10, 0.05, 0.18), false)
	_fill_circle(img, s, s, 48, 48, 21, Color(0.55, 0.22, 0.95), true)
	_fill_circle(img, s, s, 48, 48, 12, Color(0.82, 0.55, 1.0), false)
	_fill_rect(img, s, s, 10, 22, 12, 56, Color(0.32, 0.30, 0.38), true)
	_fill_rect(img, s, s, 74, 22, 12, 56, Color(0.32, 0.30, 0.38), true)
	_fill_circle(img, s, s, 16, 36, 3, Color(0.45, 0.92, 1.0), false)
	_fill_circle(img, s, s, 80, 36, 3, Color(0.45, 0.92, 1.0), false)
	return _finish_tex(img, s, s, true)


func _bake_fortress() -> ImageTexture:
	var s: int = 96
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 48, 84, 34, 8, Color(0.02, 0.03, 0.04, 0.55), false)
	_fill_rect(img, s, s, 18, 24, 60, 58, Color(0.38, 0.36, 0.34), true)
	_fill_rect(img, s, s, 12, 14, 18, 68, Color(0.44, 0.42, 0.40), true)
	_fill_rect(img, s, s, 66, 14, 18, 68, Color(0.44, 0.42, 0.40), true)
	for bx in [14, 24, 36, 48, 60, 70]:
		_fill_rect(img, s, s, bx, 10, 7, 7, Color(0.88, 0.72, 0.28), true)
	_fill_rect(img, s, s, 35, 44, 26, 38, Color(0.28, 0.17, 0.10), true)
	_fill_line(img, s, s, 48, 44, 48, 81, 1.2, Color(0.15, 0.09, 0.05))
	_fill_rect(img, s, s, 17, 30, 8, 18, Color(0.22, 0.58, 0.96), true)
	_fill_rect(img, s, s, 71, 30, 8, 18, Color(0.22, 0.58, 0.96), true)
	return _finish_tex(img, s, s, true)


# --- Torres Tematicas Evolutivas (64x64) ---------------------------------------

func _bake_tower_guardian(lvl: int) -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 54, 21, 7, Color(0.02, 0.03, 0.05, 0.55), false)
	var stone: Color = Color(0.32, 0.36, 0.42) if lvl < 3 else Color(0.46, 0.42, 0.34)
	var trim: Color = Color(0.26, 0.68, 0.98) if lvl < 3 else Color(1.0, 0.82, 0.26)
	_fill_rect(img, s, s, 14, 24, 36, 28, stone, true)
	_fill_rect(img, s, s, 12, 16, 40, 10, stone.lightened(0.12), true)
	for ax in [13, 24, 35, 45]:
		_fill_rect(img, s, s, ax, 11, 6, 6, trim, true)
	_fill_ellipse(img, s, s, 32, 38, 10 + lvl, 11 + lvl, trim, true)
	_fill_circle(img, s, s, 32, 38, 4 + lvl, Color(0.95, 0.97, 1.0), false)
	return _finish_tex(img, s, s, true)


func _bake_tower_archer(lvl: int) -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 54, 20, 7, Color(0.02, 0.03, 0.05, 0.55), false)
	var wood: Color = Color(0.45, 0.30, 0.18)
	var leaf: Color = Color(0.24, 0.78, 0.42) if lvl < 3 else Color(0.35, 0.96, 0.58)
	_fill_rect(img, s, s, 18, 24, 28, 28, wood, true)
	_fill_line(img, s, s, 18, 26, 46, 50, 1.5, wood.darkened(0.25))
	_fill_line(img, s, s, 46, 26, 18, 50, 1.5, wood.darkened(0.25))
	_fill_rect(img, s, s, 14, 18, 36, 8, leaf, true)
	if lvl >= 2:
		_fill_rect(img, s, s, 12, 26, 6, 14, Color(0.95, 0.82, 0.25), true)
	return _finish_tex(img, s, s, true)


func _bake_crossbow() -> ImageTexture:
	var s: int = 48
	var img: Image = _new_img(s, s)
	_fill_rect(img, s, s, 12, 21, 24, 6, Color(0.55, 0.38, 0.22), true)
	_fill_line(img, s, s, 28, 10, 32, 24, 2.2, Color(0.35, 0.95, 0.55))
	_fill_line(img, s, s, 28, 38, 32, 24, 2.2, Color(0.35, 0.95, 0.55))
	_fill_line(img, s, s, 28, 10, 18, 24, 1.0, Color(0.9, 0.92, 0.96))
	_fill_line(img, s, s, 28, 38, 18, 24, 1.0, Color(0.9, 0.92, 0.96))
	return _finish_tex(img, s, s, true)


func _bake_tower_mystic(lvl: int) -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 54, 20, 7, Color(0.02, 0.03, 0.05, 0.55), false)
	var obelisk: Color = Color(0.20, 0.18, 0.28)
	var gem: Color = Color(0.78, 0.42, 1.0) if lvl < 3 else Color(0.42, 0.92, 1.0)
	_fill_rect(img, s, s, 20, 26, 24, 26, obelisk, true)
	_fill_rect(img, s, s, 16, 46, 32, 7, obelisk.lightened(0.15), true)
	_fill_ellipse(img, s, s, 32, 16, 8 + lvl, 11 + lvl, gem, true)
	_fill_circle(img, s, s, 30, 13, 3, Color(1.0, 1.0, 1.0, 0.85), false)
	if lvl >= 2:
		_fill_circle(img, s, s, 14, 24, 3.5, gem, false)
		_fill_circle(img, s, s, 50, 24, 3.5, gem, false)
	return _finish_tex(img, s, s, true)


# --- Heroi & Inimigos Ilustrados (64x64 / 80x80) ------------------------------

func _bake_hero() -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 54, 16, 5, Color(0.02, 0.03, 0.05, 0.55), false)
	_fill_ellipse(img, s, s, 26, 38, 12, 14, Color(0.16, 0.46, 0.88), true)
	_fill_ellipse(img, s, s, 32, 36, 11, 13, Color(0.82, 0.86, 0.92), true)
	_fill_circle(img, s, s, 21, 30, 5.5, Color(1.0, 0.82, 0.25), true)
	_fill_circle(img, s, s, 43, 30, 5.5, Color(1.0, 0.82, 0.25), true)
	_fill_circle(img, s, s, 32, 20, 9.5, Color(0.88, 0.90, 0.96), true)
	_fill_rect(img, s, s, 27, 19, 11, 3, Color(0.12, 0.16, 0.24), false)
	_fill_ellipse(img, s, s, 30, 9, 6, 4, Color(1.0, 0.82, 0.22), true)
	_fill_line(img, s, s, 44, 38, 56, 14, 2.2, Color(0.45, 0.95, 1.0))
	_fill_line(img, s, s, 41, 35, 48, 41, 2.0, Color(1.0, 0.82, 0.25))
	return _finish_tex(img, s, s, true)


func _bake_wraith() -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 54, 14, 5, Color(0.02, 0.03, 0.05, 0.45), false)
	_fill_ellipse(img, s, s, 32, 34, 14, 18, Color(0.44, 0.18, 0.68), true)
	_fill_circle(img, s, s, 32, 22, 11, Color(0.28, 0.12, 0.46), true)
	_fill_circle(img, s, s, 28, 22, 2.4, Color(0.95, 0.35, 1.0), false)
	_fill_circle(img, s, s, 36, 22, 2.4, Color(0.95, 0.35, 1.0), false)
	return _finish_tex(img, s, s, true)


func _bake_golem() -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 55, 19, 6, Color(0.02, 0.03, 0.05, 0.55), false)
	_fill_ellipse(img, s, s, 32, 34, 18, 17, Color(0.48, 0.52, 0.58), true)
	_fill_circle(img, s, s, 16, 30, 8, Color(0.42, 0.46, 0.52), true)
	_fill_circle(img, s, s, 48, 30, 8, Color(0.42, 0.46, 0.52), true)
	_fill_circle(img, s, s, 32, 34, 5, Color(1.0, 0.68, 0.18), false)
	return _finish_tex(img, s, s, true)


func _bake_orc_scout() -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 54, 16, 5, Color(0.02, 0.03, 0.05, 0.55), false)
	var skin: Color = Color(0.28, 0.72, 0.32)
	_fill_ellipse(img, s, s, 32, 36, 13, 14, skin, true)
	_fill_line(img, s, s, 22, 26, 42, 46, 2.2, Color(0.36, 0.22, 0.12))
	_fill_circle(img, s, s, 20, 28, 6, Color(0.42, 0.45, 0.50), true)
	_fill_circle(img, s, s, 32, 20, 10, skin.lightened(0.08), true)
	_fill_circle(img, s, s, 28, 19, 2.2, Color(1.0, 0.25, 0.2), false)
	_fill_circle(img, s, s, 36, 19, 2.2, Color(1.0, 0.25, 0.2), false)
	_fill_line(img, s, s, 26, 25, 24, 21, 1.4, Color(0.96, 0.94, 0.85))
	_fill_line(img, s, s, 38, 25, 40, 21, 1.4, Color(0.96, 0.94, 0.85))
	_fill_line(img, s, s, 44, 38, 55, 22, 2.0, Color(0.82, 0.86, 0.92))
	_fill_line(img, s, s, 20, 40, 10, 26, 2.0, Color(0.82, 0.86, 0.92))
	return _finish_tex(img, s, s, true)


func _bake_orc_shaman() -> ImageTexture:
	var s: int = 64
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 32, 54, 16, 5, Color(0.02, 0.03, 0.05, 0.55), false)
	_fill_ellipse(img, s, s, 32, 37, 14, 16, Color(0.46, 0.18, 0.68), true)
	_fill_circle(img, s, s, 32, 21, 10, Color(0.28, 0.64, 0.44), true)
	_fill_ellipse(img, s, s, 32, 15, 10, 6, Color(0.90, 0.86, 0.76), true)
	_fill_circle(img, s, s, 28, 21, 2.2, Color(0.35, 1.0, 0.65), false)
	_fill_circle(img, s, s, 36, 21, 2.2, Color(0.35, 1.0, 0.65), false)
	_fill_line(img, s, s, 48, 52, 48, 16, 2.0, Color(0.45, 0.28, 0.15))
	_fill_circle(img, s, s, 48, 14, 5.5, Color(0.32, 1.0, 0.62), false)
	return _finish_tex(img, s, s, true)


func _bake_orc_warlord() -> ImageTexture:
	var s: int = 80
	var img: Image = _new_img(s, s)
	_fill_ellipse(img, s, s, 40, 68, 24, 7, Color(0.02, 0.03, 0.05, 0.6), false)
	_fill_ellipse(img, s, s, 40, 44, 20, 20, Color(0.68, 0.24, 0.18), true)
	_fill_rect(img, s, s, 26, 32, 28, 22, Color(0.30, 0.33, 0.38), true)
	_fill_circle(img, s, s, 20, 34, 9, Color(0.38, 0.41, 0.48), true)
	_fill_circle(img, s, s, 60, 34, 9, Color(0.38, 0.41, 0.48), true)
	_fill_circle(img, s, s, 40, 23, 12, Color(0.34, 0.36, 0.42), true)
	_fill_line(img, s, s, 29, 18, 18, 6, 3.0, Color(0.95, 0.92, 0.82))
	_fill_line(img, s, s, 51, 18, 62, 6, 3.0, Color(0.95, 0.92, 0.82))
	_fill_circle(img, s, s, 35, 23, 2.8, Color(1.0, 0.88, 0.2), false)
	_fill_circle(img, s, s, 45, 23, 2.8, Color(1.0, 0.88, 0.2), false)
	_fill_line(img, s, s, 62, 56, 68, 16, 2.6, Color(0.45, 0.28, 0.16))
	_fill_rect(img, s, s, 58, 10, 18, 12, Color(0.72, 0.76, 0.84), true)
	return _finish_tex(img, s, s, true)
