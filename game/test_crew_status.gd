extends SceneTree
const Status=preload("res://crew_status.gd")
const Combat=preload("res://combat.gd")

func battle():
	var c=Combat.new()
	c.chapter=2
	c.kind="강적"
	c.hp=[42,0]
	c.actor=0
	return c

func _initialize():
	var c=battle()
	for chapter in [1,2,3,4,5]:
		c.chapter=chapter
		for kind in ["강적","전투","분신 방어"]:
			c.kind=kind
			c.echoes.clear()
			for i in range(10):
				c.turn=i+1
				var expected=Status.CYCLE[i%5] if chapter>1 and kind=="강적" else ""
				assert(Status.incoming(c)==expected)
				Status.apply_hit(c)
				assert(c.echoes.get("ailment_step",0)==((i+1)%5 if expected!="" else 0))
	c=battle()
	c.hp[1]=30
	assert("젖음" in Status.lines(c)[0])
	Status.apply_hit(c)
	assert(c.echoes.ailments["젖음"]==3)
	Status.tick(c)
	c.turn=2
	assert(Status.incoming(c)=="빙결")
	c.turn=3
	var before=c.echoes.duplicate(true)
	assert("빙결" in Status.lines(c).back() and before==c.echoes)
	Status.tick(c)
	Status.apply_hit(c)
	assert(Status.frozen(c) and not c.echoes.ailments.has("젖음"))
	Status.tick(c)
	assert(not Status.frozen(c))
	c.echoes.ailment_step=1
	Status.apply_hit(c)
	assert(not Status.frozen(c) and Status.incoming(c)=="화상")
	for id in [49,50,51,52]:
		c=battle()
		c.talent=id
		var key=Status.IMMUNITY[id]
		c.echoes.ailment_step=Status.CYCLE.find(key)
		if id==49: c.echoes.ailments={"젖음":2}
		assert("면역" in Status.lines(c).back())
		Status.apply_hit(c)
		assert(c.echoes.ailment_immune_used and c.echoes.get("ailments",{}).is_empty())
		assert(c.echoes.ailment_step==Status.CYCLE.find(key)+1)
		c.echoes.ailment_step=Status.CYCLE.find(key)
		if id==49: c.echoes.ailments={"젖음":1}
		Status.apply_hit(c)
		assert(c.echoes.ailments.has(key))
	c=battle()
	c.echoes.ailment_step=2
	Status.apply_hit(c)
	Status.tick(c)
	c.echoes.ailment_step=2
	Status.apply_hit(c)
	assert(c.hp[0]==40 and c.echoes.ailments["화상"]==2)
	c.turn=4
	Status.apply_hit(c)
	Status.tick(c)
	assert(c.hp[0]==36)
	c.turn=5
	Status.apply_hit(c)
	c.actor=1
	Status.on_play(c)
	assert(c.hp[0]==36)
	c.actor=0
	Status.on_play(c)
	assert(c.hp[0]==35)
	c.hp[0]=3
	Status.tick(c)
	Status.on_play(c)
	assert(c.hp[0]==1)
	Status.tick(c)
	assert(c.echoes.ailments.is_empty())
	c=battle()
	c.hp[1]=30
	c.end_turn()
	assert(c.echoes.ailment_step==1 and c.echoes.ailments["젖음"]==3)
	c.end_turn()
	assert(c.echoes.ailment_step==1 and c.echoes.ailments["젖음"]==2)
	c.end_turn()
	assert(c.echoes.ailment_step==2 and Status.frozen(c))
	var old=c.actor
	c.roll()
	assert(c.actor==old and c.reroll)
	c.block[0]=99
	c.end_turn()
	assert(c.echoes.ailment_step==2 and not Status.frozen(c))
	c.turn=3
	c.echoes.haki={0:["견문색"]}
	c.end_turn()
	assert(c.echoes.ailment_step==2)
	print("PASS elite ailments, captain damage cycle, immunities, freeze, refresh, bleed and nonlethal damage")
	quit()
