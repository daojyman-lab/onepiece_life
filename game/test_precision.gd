extends SceneTree
const Combat = preload("res://combat.gd")

func snapshot(c):
	var state = {}
	for p in c.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			state[p.name] = c.get(p.name)
	return var_to_bytes(state)

func _initialize():
	seed(31)
	var checked = 0
	for chapter in range(1,6):
		for owner in range(3):
			for card in Combat.CARDS:
				for mode in range(4):
					var c = Combat.new()
					c.chapter = chapter
					c.actor = owner%2
					c.hands = [[],[],[]]
					c.hands[owner].append(card)
					c.enemy = [200,200,1,200][mode]
					c.power = 3
					c.lead = 5
					c.block = [8,9]
					c.vulnerable = mode==1
					c.ashes.resize(9)
					c.armor = [0,6,0,25][mode]
					c.hits = [0,2,1,3][mode]
					c.previous_attack = mode==1
					c.used = 2
					var before = snapshot(c)
					var predicted = c.preview_damage(owner,card)
					assert(snapshot(c)==before)
					var hp = c.enemy
					c.play(owner,0)
					assert(predicted==hp-c.enemy,card)
					checked+=1
	var c=Combat.new()
	c.actor=0
	c.armor=5
	assert(c.preview_damage(0,"찌르기")==3)
	c.enemy=200
	c.hits=0
	c.chapter=5
	c.previous_attack=true
	c.vulnerable=true
	assert(c.preview_damage(0,"연속 베기")==38)
	c.played=true
	assert(c.preview_damage(0,"발도")==0)
	c.energy=0
	assert(c.preview_damage(0,"강타")==0)
	assert(c.preview_damage(1,"투척")==0)
	assert(c.preview_damage(2,"missing")==0)
	print("PASS damage previews and state preservation ",checked)
	quit()
