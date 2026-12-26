extends SceneTree

func forecast(ui):
	var labels=ui.content.find_children("*","Label",true,false).filter(func(label):
		return "턴 종료 시" in label.text
	)
	assert(labels.size()==1)
	return labels.front().text

func _initialize():
	seed(310)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var c=preload("res://combat.gd").new()
	ui.state=c
	c.actor=0
	c.turn=1
	c.chapter=2
	c.kind="전투"
	c.boss=-1
	c.hp[0]=c.max_hp[0]
	var attack=c.plan()
	assert(attack[0]==0 and attack[1]==1 and attack[2]>2)
	var hp=c.hp[0]
	var damage=attack[2]
	c.block[0]=2
	ui.render()
	var text=forecast(ui)
	assert("선장 %d → %d"%[hp,hp-damage+2] in text,str(text))
	assert(c.hp[0]==hp and c.block[0]==2 and c.turn==1)
	c.block[0]=damage
	ui.render()
	text=forecast(ui)
	assert("체력 유지" in text and "패배 예상" not in text,str(text))
	assert(c.hp[0]==hp and c.block[0]==damage and c.turn==1)
	c.block[0]=0
	c.hp[0]=damage
	c.hands[0]=["버티기","베기"]
	c.enemy=6
	ui.options.tips=true
	ui.render()
	var buttons=ui.content.find_children("*","Button",true,false)
	assert(buttons.any(func(b):return "버티기" in b.text and "아군 체력 유지" in b.tooltip_text))
	assert(buttons.any(func(b):return "베기" in b.text and "승리 예상" in b.tooltip_text))
	text=forecast(ui)
	assert("패배 예상" in text and "체력 유지" not in text,str(text))
	assert(c.hp[0]==damage and c.turn==1)
	c.end_turn()
	assert(c.hp[0]==0 and c.finished())
	print("PASS enemy forecast UI, partial guard, full guard and lethal damage")
	quit()
