extends SceneTree

func cover_button(ui):
	var buttons=ui.content.find_children("*","Button",true,false).filter(func(b):
		return "엄호" in b.text and "공용" in b.text and not b.disabled
	)
	assert(buttons.size()==1)
	return buttons.front()

func _initialize():
	seed(309)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var c=preload("res://combat.gd").new()
	ui.state=c
	c.actor=0
	c.cover_bonus=2
	c.hands=[[],[],["엄호"]]
	c.block=[3,1]
	var before=c.block.duplicate()
	var energy=c.energy
	for target in [0,1]:
		c.target=target
		assert(c.can_play_at(2,0))
		ui.render()
		var card=cover_button(ui)
		assert(ui.owner_name(target) in card.text and "방어 +9" in card.text,card.text)
		assert(ui.owner_name(1-target) not in card.text,card.text)
		assert(c.block==before and c.energy==energy and c.hands[2]==["엄호"])
		if target==1: card.pressed.emit()
	assert(c.block==[before[0],before[1]+9])
	assert(c.energy==energy-1 and "엄호" not in c.hands[2])
	print("PASS shared cover UI, target switch, +2 bonus and actual +9 companion defense")
	quit()
