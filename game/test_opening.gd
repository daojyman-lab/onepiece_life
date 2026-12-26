extends SceneTree
const Opening=preload("res://opening_traits.gd")

func _initialize():
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.life.background=0
	ui.life.stats["집중"]=0 # Isolate rerolls supplied by the opening trait.
	for talent in [1,32,79,84,85,86,89,97,99]:
		ui.life.talent=talent
		ui.depart()
		var c=ui.state
		match talent:
			1,32:
				var pile=c.piles[c.actor]
				var hand=c.hands[c.actor]
				var top=pile[-1]
				var next=pile[-2] if talent==1 else hand[1]
				ui.render()
				var buttons=ui.find_children("*","Button",true,false).filter(func(b): return "다음 순서" in b.text or "↔" in b.text)
				assert(buttons.size()>=2)
				buttons[1].pressed.emit()
				assert(pile[-1]==next and (pile[-2] if talent==1 else hand[1])==top)
				assert(not Opening.available(c))
			79:
				c.roll()
				assert(c.reroll)
				c.roll()
				assert(not c.reroll)
			84: assert(c.power==ui.life.stats["힘"]+1)
			85: assert(c.guard==ui.life.stats["기량"]+1)
			86: assert(c.lead==ui.life.stats["통솔"]+1)
			89: assert(c.block[0]==6)
			97:
				assert(not c.reroll and c.energy==4)
				ui.life.gift="종이 갈매기"
				c=ui.trip.fight()
				assert(c.reroll and not c.bonus_roll)
				ui.life.gift=""
			99:
				c.hp[1]=0
				Opening.apply(ui.trip,c)
				assert(c.energy==4)
	ui.queue_free()
	print("PASS opening traits and hand UI")
	quit()
