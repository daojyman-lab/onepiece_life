extends SceneTree

const Relics = preload("res://relics.gd")
const Combat = preload("res://combat.gd")

func _initialize():
	seed(818)
	assert(Relics.CATALOG.size()==37)
	for key in Relics.CATALOG:
		var entry = Relics.CATALOG[key]
		assert(not entry[0].is_empty() and entry[1]>0)
	var t={"gold":50,"port":"전투","chapter":2,"relics":[],"maximum":[42,30],"health":[35,18]}
	assert(not Relics.grant(t,"없는 유물"))
	assert(Relics.offer([],0).is_empty() and Relics.offer([],-1).is_empty())
	var plain=Combat.new()
	Relics.start(t,plain)
	assert(plain.energy==3 and plain.block==[0,0] and plain.hands[2].size()==2)
	while t.relics.size()<Relics.CATALOG.size():
		var batch=Relics.offer(t.relics,3)
		assert(batch.size()==mini(3,Relics.CATALOG.size()-t.relics.size()))
		for key in batch:
			assert(batch.count(key)==1 and key not in t.relics)
			assert(Relics.grant(t,key))
			assert(not Relics.grant(t,key))
	assert(t.maximum==[48,35] and t.health==[41,23])
	assert(Relics.offer(t.relics,9).is_empty())
	for i in range(2):
		var c=Combat.new()
		c.energy+=1
		c.block[0]+=3
		Relics.start(t,c)
		assert(c.energy==5 and c.block==[6,3])
		assert(c.hands[2].size()==3 and c.piles[2].size()==3)
		c.end_turn()
		assert(c.energy==3 and c.block==[0,0] and c.hands[2].size()==3)
	assert(t.maximum==[48,35] and t.health==[41,23])
	print("PASS 37 relics, unique offers, permanent health and stacked battle effects")
	quit()
