extends Node

const SAVE_PATH: String = "user://guardian_rift_v3_save.json"

var data: Dictionary = {
	"shards": 150,
	"muted": false,
	"best_waves": [0, 0, 0, 0],
	"forge": {
		"start_gold": 0,
		"tower_dmg": 0,
		"crit_chance": 0,
		"base_lives": 0,
		"spell_cd": 0,
		"tactical_eng": 0,
		"hero_vigor": 0,
		"elem_mastery": 0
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
	save_data()


func save_data() -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


func get_shards() -> int:
	return int(data["shards"])


func add_shards(amount: int) -> void:
	data["shards"] = max(0, int(data["shards"]) + amount)
	save_data()


func spend_shards(amount: int) -> bool:
	if get_shards() < amount:
		return false
	data["shards"] = int(data["shards"]) - amount
	save_data()
	return true


func get_forge_level(key: String) -> int:
	var f: Dictionary = data["forge"]
	return int(f.get(key, 0))


func upgrade_forge(key: String, cost: int, max_lvl: int = 5) -> bool:
	var cur: int = get_forge_level(key)
	if cur >= max_lvl:
		return false
	if not spend_shards(cost):
		return false
	data["forge"][key] = cur + 1
	save_data()
	return true


func get_best_wave(world_idx: int) -> int:
	var arr: Array = data["best_waves"]
	if world_idx >= 0 and world_idx < arr.size():
		return int(arr[world_idx])
	return 0


func set_best_wave(world_idx: int, wave_num: int) -> void:
	var arr: Array = data["best_waves"]
	if world_idx >= 0 and world_idx < arr.size():
		if wave_num > int(arr[world_idx]):
			arr[world_idx] = wave_num
			save_data()


func is_muted() -> bool:
	return bool(data.get("muted", false))


func set_muted(val: bool) -> void:
	data["muted"] = val
	save_data()
