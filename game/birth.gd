extends RefCounted

static var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://birth.json"))
const BACKGROUNDS = [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29]
const COMMON = [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63]
const RARE = [64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89]
const SPECIAL = [90,91,92,93,94,95,96,97,98,99]

static func valid(bg:int, talent:int) -> bool:
	return bg in BACKGROUNDS and (talent in COMMON or talent in RARE or talent in SPECIAL)

static func rarity(id:int) -> String:
	if id < 0 or id >= data.talents.size(): return ""
	if id < 64: return "일반"
	if id < 90: return "희귀"
	return "특별"

static func roll(rng:RandomNumberGenerator) -> Array:
	# Choose rarity first so differing pool sizes do not affect the tier odds.
	var bg = BACKGROUNDS[rng.randi_range(0,BACKGROUNDS.size()-1)]
	var ticket = rng.randi_range(0,99)
	var pool = COMMON if ticket<70 else (RARE if ticket<95 else SPECIAL)
	return [bg,pool[rng.randi_range(0,pool.size()-1)]]
