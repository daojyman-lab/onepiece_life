extends SceneTree
const Combat=preload("res://combat.gd")
const S=Combat.Signatures
func _initialize():
	var c=Combat.new()
	c.actor=1
	c.energy=3
	c.hands=[[],["재빠른 칼질","기름에 볶은 쌀밥","다섯 번째 접시"],["양현 협공"]]
	var save=preload("res://checkpoint.gd").new()
	var before=var_to_bytes(save.fields(c))
	assert("재빠른 칼질" in S.hand_hint(c,1,1))
	assert("다음 1번째" in S.hand_hint(c,1,2))
	assert("재빠른 칼질" not in S.hand_hint(c,2,0))
	assert(before==var_to_bytes(save.fields(c)))
	c.energy=0
	assert("재빠른 칼질" not in S.hand_hint(c,1,1))
	c.energy=3
	c.play(1,0)
	assert("연계 충족" in S.hand_hint(c,1,0))
	assert("다음 2번째" in S.hand_hint(c,1,1))
	c.hands[1]=["밑간","기름에 볶은 쌀밥"]
	c.oil=0
	assert("밑간" in S.hand_hint(c,1,1))
	for card in S.specs:
		c.hands[1]=[card]
		assert(S.hand_hint(c,1,0).is_empty()==(S.specs[card][5]=="always"),card)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	ui.state.actor=0
	ui.state.hands[0]=["돛대 위의 수신호","집중 사격 명령"]
	ui.state.hands[2]=["엄호","공동 방어"]
	ui.state.energy=3
	for flag in [true,false]:
		ui.options.tips=flag
		ui.render()
		var found=false
		for b in ui.content.find_children("*","Button",true,false):
			if "집중 사격 명령" in b.text:
				found=true
				assert(("돛대 위의 수신호" in b.tooltip_text)==flag)
		assert(found)
	ui.queue_free()
	print("PASS chain hints, readiness, cost and preview purity")
	quit()
