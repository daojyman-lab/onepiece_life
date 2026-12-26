extends SceneTree

const Combat = preload("res://combat.gd")

func lesson(id:int):
	var c = Combat.new()
	c.mentor = id
	return c

func _initialize():
	seed(184)
	for id in [6,8,10,14,15]:
		var c = lesson(id)
		assert(c.can_activate() and c.activate())
		assert(c.active_used and not c.can_activate() and not c.activate())
		assert(not c.played and c.used==0 and c.can_play("발도"))
		match id:
			6: assert(c.energy==4)
			8: assert(c.energy==5 and c.hp==[39,30])
			10: assert(c.block==[5,5])
			14: assert(c.hands[2].size()==4)
			15: assert(c.vulnerable)
		c.end_turn()
		assert(not c.activate() and c.energy==3 and not c.vulnerable)
		if id==14: assert(c.hands[2].size()==4)
		var finished = lesson(id)
		finished.enemy = 0
		assert(not finished.activate())
	assert(not lesson(-1).activate())
	var duel = lesson(8)
	duel.actor = 1
	duel.hp[0] = 3
	assert(not duel.activate() and not duel.active_used)
	duel.hp[0] = 4
	assert(duel.activate() and duel.hp==[1,30])
	var guard = lesson(10)
	guard.hp[1] = 0
	guard.block[0] = 2
	assert(guard.activate() and guard.block==[7,0])
	var fetch = lesson(14)
	fetch.piles[2].clear()
	assert(not fetch.activate())
	fetch.discard[2] = ["엄호","예비 탄환"]
	fetch.hands[fetch.actor].resize(8)
	assert(not fetch.activate())
	fetch.hands[fetch.actor].resize(7)
	assert(fetch.activate() and fetch.hands[2].size()==3 and fetch.piles[2].size()==1)
	for name in ["난사","일점 돌파"]:
		var c = lesson(15)
		c.actor = 0
		c.hands[0] = [name]
		assert(c.preview_damage(0,name)==(12 if name=="난사" else 13))
		assert(c.activate())
		c.play(0,0)
		assert(c.hits==(4 if name=="난사" else 1))
		assert(c.enemy==(29 if name=="난사" else 26) and c.energy==1)
	print("PASS 5 mentor abilities, costs, draw limits, reuse, and attacks")
	quit()
