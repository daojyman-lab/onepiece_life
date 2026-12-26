extends SceneTree

func find_button(ui,label):
	var buttons=ui.content.find_children("*","Button",true,false).filter(func(b): return label in b.text and not b.disabled)
	assert(buttons.size()==1,label)
	return buttons.front()

func _initialize():
	seed(829)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var c=preload("res://combat.gd").new()
	ui.state=c
	c.actor=0
	c.energy=3
	c.enemy=90
	c.hands=[["철벽 돌파"],[],["기억의 파도","재점화"]]
	c.play(0,0)
	c.energy=2
	ui.render()
	var free=find_button(ui,"기억의 파도")
	assert("철벽 돌파" in free.text and "방어 +9" in free.text and "무료" in free.tooltip_text)
	free.pressed.emit()
	assert("피해 6" in find_button(ui,"에너지 0 지불").text)
	find_button(ui,"취소").pressed.emit()
	assert(c.energy==2 and c.block[0]==9 and c.enemy==84)
	var paid=find_button(ui,"재점화")
	assert("방어 +6" in paid.text and "X = 2" in paid.text)
	paid.pressed.emit()
	find_button(ui,"에너지 2 지불").pressed.emit()
	assert(c.energy==0 and c.block[0]==15 and c.enemy==80 and c.hands[2]==["기억의 파도"])
	assert(not c.can_play_at(2,0))
	print("PASS replay UI, free preview, cancel, paid guard and payment")
	quit()
