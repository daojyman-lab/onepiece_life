extends SceneTree
const Profiles=preload("res://crew_profiles.gd")
const Combat=preload("res://combat.gd")
const Armory=preload("res://armory.gd")

func _initialize():
	assert(Profiles.DATA.size()==100)
	var names=[]
	var motives=[]
	var weapons=[]
	for role in range(7):
		var choices=[]
		for variant in range(3):
			var row=Profiles.DATA[role*3+variant]
			assert(row.size()==4)
			for field in row: assert(field is String and field==field.strip_edges())
			assert(not row[0].is_empty() and row[0] not in names)
			assert(not row[1].is_empty() and row[1].length()<=36 and row[1] not in motives)
			names.append(row[0])
			motives.append(row[1])
			if variant==0: assert(row[2]==Armory.STARTING[role])
			if row[2]!="":
				assert(row[2] in Armory.WEAPONS and row[2] not in weapons)
				weapons.append(row[2])
			assert(row[3] in Combat.ROLE_POOL[role] and row[3] in Combat.CARDS)
			assert(row[3] not in choices and row[3] not in Combat.ROLE_DECK[role])
			choices.append(row[3])
	for role in range(7):
		for level in range(1,14):
			var ids=Profiles.pool(role,level)
			assert(ids.size()==level+2-int(level==13 and role>=2))
			for id in ids:
				assert(Profiles.role(id)==role and Profiles.level(id)<=level)
		var abilities=[]
		var batch=-1
		for id in Profiles.pool(role,13).slice(3):
			if id/21!=batch: abilities.clear()
			batch=id/21
			var row=Profiles.DATA[id]
			assert(row.size()==4 and row[0] not in names and row[1] not in motives)
			assert(row[3] in Combat.ROLE_POOL[role] and row[3] not in abilities)
			assert(row[2]=="" or row[2] in Armory.WEAPONS)
			names.append(row[0])
			motives.append(row[1])
			abilities.append(row[3])
	print("PASS 100 unique recruit profiles, unlocks, role cards and starting weapons")
	quit()
