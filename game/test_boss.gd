extends SceneTree

const Combat = preload("res://combat.gd")

func fight(chapter,kind,turn):
	var c=Combat.new()
	c.chapter=chapter
	c.kind=kind
	c.turn=turn
	c.enemy_max=100
	c.enemy=100
	return c

func _initialize():
	var routes = JSON.parse_string(FileAccess.get_file_as_string("res://routes.json"))
	for chapter in range(2,6):
		for row in routes.routesBoss[chapter-1]:
			for turn in range(1,7):
				var test=fight(chapter,row[2],turn)
				var action=test.plan()
				assert(test.intent_detail()!="")
				assert(action==test.plan() and action[0] in [0,1,2])
				var predicted=test.hp.duplicate()
				for who in range(2):
					if action[0] in [2,who]:
						predicted[who]-=action[1]*action[2]
				if row[2]=="독무" and turn%3==0: predicted[0]-=3
				test.end_turn()
				assert(test.hp==predicted)
	var c=fight(2,"포격",2)
	c.disable_cannon()
	assert(c.energy==3)
	c.end_turn()
	assert(c.plan()==[0,1,24] and c.can_disable_cannon())
	c.energy=1
	c.disable_cannon()
	assert(c.plan()==[0,1,24] and c.energy==1)
	c.energy=3
	c.disable_cannon()
	c.disable_cannon()
	assert(c.energy==1 and c.plan()==[0,1,6])
	c.end_turn()
	assert(not c.cannon_disabled and c.hp[0]==36)
	c.turn=6
	assert(c.plan()==[0,1,24])
	c=fight(3,"갈증",1)
	c.hands[c.actor]=["긴급 수술","각오"]
	c.target=0
	c.hp[0]=12
	c.play(c.actor,0)
	assert(c.hp[0]==18)
	c.hp[c.actor]=7
	c.play(c.actor,0)
	assert(c.hp[c.actor]==2 and c.energy==3)
	c=fight(3,"독무",3)
	c.hp[0]=2
	c.block[0]=14
	c.end_turn()
	assert(c.hp[0]==1)
	c=fight(3,"독무",3)
	c.hp[0]=2
	c.end_turn()
	assert(c.hp[0]==0)
	assert(fight(3,"낙뢰",3).plan()==[0,1,19])
	assert(fight(4,"한파",2).plan()==[2,1,12])
	assert(fight(2,"강공",3).plan()==[0,1,18])
	assert(fight(2,"분신 방어",3).plan()==[0,1,13])
	c=fight(5,"흡수",1)
	c.enemy=98
	c.end_turn()
	assert(c.enemy==100)
	c.enemy=1
	c.counter[1]=3
	c.end_turn()
	assert(c.enemy==0)
	print("PASS 16 boss previews across 96 turns, cannon, thirst, poison and absorption")
	quit()
