extends Node

const SAVE_PATH: String = "user://guardian_rift_v3_save.json"

var data: Dictionary = {
	"shards": 120,
	"muted": false,
	"best_waves": [0, 0, 0, 0],
	"forge": {
		"start_gold": 0,
		"tower_dmg": 0,
		"crit_chance": 0,
		"base_lives": 0,
		"spell_cd": 0
	}
}


func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		save_data()
		return
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var txt: String = file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) == TYPE_DICTIONARY:
		var d: Dictionary = parsed
		if d.has("shards"):
			data["shards"] = int(d["shards"])
		if d.has("muted"):
			data["muted"] = bool(d["muted"])
		if d.has("best_waves") and typeof(d["best_waves"]) == TYPE_ARRAY:
			var arr: Array = d["best_waves"]
			for i in range(min(4, arr.size())):
				data["best_waves"][i] = int(arr[i])
		if d.has("forge") and typeof(d["forge"]) == TYPE_DICTIONARY:
			var f: Dictionary = d["forge"]
			for k in data["forge"].keys():
				if f.has(k):
					data["forge"][k] = int(f[k])


func save_data() -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "	"))
	file.close()


func get_shards() -> int:
	return int(data["shards"])


func add_shards(amount: int) -> void:
	data["shards"] = max(0, int(data["shards"]) + amount)
	save_data()


func get_forge_level(key: String) -> int:
	var f: Dictionary = data["forge"]
	if f.has(key):
		return int(f[key])
	return 0


func get_forge_cost(key: String) -> int:
	var lvl: int = get_forge_level(key)
	return 45 + lvl * 45


func buy_forge(key: String) -> bool:
	var lvl: int = get_forge_level(key)
	if lvl >= 5:
		return false
	var cost: int = get_forge_cost(key)
	if get_shards() < cost:
		return false
	data["shards"] = get_shards() - cost
	data["forge"][key] = lvl + 1
	save_data()
	return true


func update_best_wave(biome_idx: int, wave_num: int) -> void:
	if biome_idx >= 0 and biome_idx < 4:
		var arr: Array = data["best_waves"]
		if wave_num > int(arr[biome_idx]):
			arr[biome_idx] = wave_num
			save_data()


func get_best_wave(biome_idx: int) -> int:
	if biome_idx >= 0 and biome_idx < 4:
		return int(data["best_waves"][biome_idx])
	return 0
