extends SceneTree

func _initialize():
	seed(308)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var c=preload("res://combat.gd").new()
	ui.state=c
	c.actor=0
	c.target=0
	c.crew_roles=[-1,2]
	c.hands=[[],[],["붕대"]]
	c.hp[0]=c.max_hp[0]-3
	var hp=c.hp.duplicate()
	var block=c.block.duplicate()
	assert(c.can_play_at(2,0))
	ui.render()
	var buttons=ui.content.find_children("*","Button",true,false).filter(func(b):
		return "붕대" in b.text and "공용" in b.text and not b.disabled
	)
	assert(buttons.size()==1)
	var card=buttons.front()
	assert("회복 +3" in card.text and "방어 +2" in card.text,card.text)
	assert(c.hp==hp and c.block==block and c.hands[2]==["붕대"])
	card.pressed.emit()
	assert(c.hp[0]==hp[0]+3 and c.block[0]==block[0]+2)
	assert(c.hp[1]==hp[1] and c.block[1]==block[1])
	assert("붕대" not in c.hands[2])
	c.hands[2]=["붕대"]
	c.energy=3
	c.hp=[40,20]
	c.echoes.powers={"곁들임 한 접시":0}
	ui.render()
	var combo=ui.content.find_children("*","Button",true,false).filter(func(b):return "붕대" in b.text and "공용" in b.text).front()
	assert("전원 합계 회복 +5" in combo.text and "방어 +3" in combo.text,combo.text)
	assert("체력 40 → 42" in combo.tooltip_text and "체력 20 → 23" in combo.tooltip_text)
	combo.pressed.emit()
	assert(c.hp==[42,23] and c.block[0]==block[0]+5)
	print("PASS shared bandage UI preview and click, captain +3 HP and +2 block with medic")
	quit()
