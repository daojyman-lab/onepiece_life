extends SceneTree
const Life = preload("res://childhood.gd")
const Combat = preload("res://combat.gd")

func _initialize():
	seed(812)
	var life = Life.new()
	assert(life.data.stories.size()==100)
	for id in range(100):
		for branch in range(3):
			life.notes.clear()
			life.memories.clear()
			life.events = [id,(id+1)%100]
			life.choose(0)
			var prior = life.boss
			life.choose(branch)
			var choice = life.data.stories[id][2][branch]
			assert(life.boss==(int(choice[2]) if choice.size()>2 and choice[2]!=null else prior))
			assert(life.boss in range(4))
			assert(life.memories[0].branch==branch)
			life.choose(2)
			assert(life.memories.size()==2)
	for b in range(4):
		life.boss=b
		var c = Combat.new(life)
		var start = c.hp.duplicate()
		for t in range(3):
			c.end_turn()
			if b==3 and t==0:
				assert(c.armor==5)
		assert(start[0]-c.hp[0]==[7,7,5,8][b])
		assert(start[1]-c.hp[1]==[13,12,12,7][b])
	var ui = load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	ui.render()
	ui.life.gift_options=["봉인된 금고","붉은 끈","종이 갈매기"]
	ui.render()
	for step in range(8):
		var buttons = ui.find_children("*","Button",true,false)
		assert(buttons.size()>0)
		buttons[1 if step in [5,6] else 0].pressed.emit()
		if step==0:
			ui.life.background=7
			ui.life.talent=98
	assert(ui.state.turn==1)
	for step in range(900):
		var buttons = ui.find_children("*","Button",true,false)
		var chosen = null
		if ui.trip.page=="ending":
			break
		if ui.trip.page=="fight" and not ui.state.finished():
			for b in buttons:
				if b.disabled: continue
				if "피해" in b.text:
					chosen=b
					break
				if b.text=="턴 종료": chosen=b
		elif ui.trip.page=="fight" and ui.state.finished():
			for b in buttons:
				if not b.disabled and b.text in ["전리품 확인","다시 도전","4장 항해 시작"]:
					chosen=b
					break
		elif ui.trip.page=="map":
			for kind in ["인연","수련","상점","정비","보물","전투","사건","강적","보스"]:
				for b in buttons:
					if not b.disabled and b.get("kind")==kind:
						chosen=b
						break
				if chosen: break
		elif ui.trip.page=="visit" and ui.trip.port=="인연" and ui.replacement.is_empty():
			for side in [true,false]:
				var response=ui.trip.Reunions.option(ui.trip,side)
				for b in buttons:
					if not b.disabled and b.text==response:
						chosen=b
						break
				if chosen: break
		elif ui.trip.page=="reward":
			for b in buttons:
				if "건너뛰기" in b.text: chosen=b
		else:
			for b in buttons:
				if not b.disabled:
					chosen=b
					break
		assert(chosen!=null,str([ui.trip.page,ui.trip.port,buttons.map(func(b):return b.text)]))
		chosen.pressed.emit()
	assert(ui.trip.page=="ending")
	print("PASS UI ending")
	print("PASS 300 branches, four boss patterns, prologue buttons")
	ui.queue_free()
	quit()
