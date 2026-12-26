extends SceneTree

func _initialize():
	seed(302)
	for pick in ["30만 베리","전원 체력 12 회복","단단한 조개"]:
		var ui=load("res://battle.tscn").instantiate()
		ui.checkpoint=null
		root.add_child(ui)
		for i in range(3): ui.life.choose(i)
		ui.life.choose_mentor(6)
		ui.life.choose_friend(1)
		ui.life.promise(false)
		ui.depart()
		var t=ui.trip
		ui.state.enemy=0
		t.victory(ui.state)
		t.advance(true)
		t.road[0]=["보물"]
		t.cache_step=0
		t.relics=["보물지기 약통"]
		t.health[0]=int(t.maximum[0]/2.0)
		t.enter("보물")
		t.stock=["단단한 조개"]
		var original=t.items.bag.duplicate()
		var before=t.health[0]
		var gold=t.gold
		ui.render()
		ui.render()
		assert(t.found in original and t.items.bag==original)
		assert(ui.content.find_children("*","Label",true,false).any(func(n):return t.found in n.text and "자동 추가" in n.text))
		var buttons=ui.content.find_children("*","Button",true,false)
		assert(buttons.any(func(b):return b.text.begins_with("30만 베리") and "약통 포함" in b.text))
		assert(buttons.any(func(b):return b.text.begins_with("전원 체력") and "약통 포함" not in b.text))
		buttons.filter(func(b):return b.text.begins_with(pick)).front().pressed.emit()
		assert(t.page=="map" and t.step==1 and t.items.bag==original)
		assert(t.gold==gold+(30 if pick=="30만 베리" else 0))
		assert(t.health[0]==before+{"30만 베리":10,"전원 체력 12 회복":12,"단단한 조개":6}[pick])
		assert(("단단한 조개" in t.relics)==(pick=="단단한 조개"))
		ui.queue_free()
	print("PASS treasure UI weapon retained, exclusive rewards, medicine threshold")
	quit()
