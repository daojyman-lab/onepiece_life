extends SceneTree
const Combat=preload("res://combat.gd")

func battle(fruits,paths={}):
	var c=Combat.new()
	c.actor=0
	c.hands=[[],[],[]]
	c.echoes.fruits=fruits
	c.echoes.fruit_paths=paths
	c.apply_fruit_guard()
	return c

func use_card(c,name,owner=0):
	var before=c.enemy
	var flags=c.echoes.duplicate(true)
	c.hands[owner].append(name)
	assert(c.can_play_at(owner,0))
	var predicted=c.preview_damage(owner,name)
	assert(c.echoes==flags)
	c.play(owner,0)
	assert(before-c.enemy==predicted)
	return predicted

func _initialize():
	var c=battle({0:"ember"},{0:"power"})
	assert(use_card(c,"난무")==11 and use_card(c,"난무")==6)
	c.hp[1]=0
	c.end_turn()
	c.hands[2]=[]
	assert(use_card(c,"예비 탄환",2)==9)
	c=battle({0:"shell",1:"lynx"},{0:"guard",1:"guard"})
	assert(c.block==[6,2])
	c.end_turn()
	assert(c.hp[0]==41 and c.block==[6,2])
	c.actor=1
	c.hands=[[],[],[]]
	c.energy=1
	assert(use_card(c,"예비 탄환",2)==4 and c.energy==1)
	assert(use_card(c,"난무",1)==6 and c.energy==0)
	c=battle({0:"tide"})
	assert(use_card(c,"낙뢰")==11 and c.wet==2)
	assert(use_card(c,"냉각탄")==4 and c.wet==0 and c.echoes.has("frozen"))
	c=battle({0:"tide"})
	c.wet=1
	assert(use_card(c,"낙뢰")==17 and c.wet==2)
	c=battle({0:"mist",1:"mist"})
	c.chapter=4
	c.turn=3
	var flags=c.echoes.duplicate(true)
	assert("안개" in c.intent_detail() and c.echoes==flags)
	c.end_turn()
	assert(c.hp==[31,19] and not c.mist_ready(0) and not c.mist_ready(1))
	assert(c.plan()[2]==10)
	c=battle({0:"mist"})
	c.chapter=4
	c.echoes.haki={0:["견문색"]}
	assert(c.plan()[2]==0)
	c.end_turn()
	assert(c.hp[0]==42 and c.mist_ready(0))
	c.turn=4
	assert(c.plan()[2]==4)
	c.end_turn()
	assert(c.hp[0]==38 and not c.mist_ready(0))
	c=battle({1:"mist"})
	c.boss=1
	c.turn=2
	c.end_turn()
	assert(c.hp[1]==24)
	print("PASS five fruit passives, both paths, shared attacks, mist and observation")
	quit()
