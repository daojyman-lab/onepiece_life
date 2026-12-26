extends SceneTree

const Armory=preload("res://armory.gd")

func _initialize():
	seed(121)
	for role in range(-1,4):
		var items=Armory.initial(role)
		assert(Armory.valid(items))
		assert(items.gear[0]=="")
		assert(items.gear[1]==["","눈금 새긴 길잡이봉","무명 검","","낡은 권총"][role+1])
		assert(not Armory.equip(items,0,-1))
		var first=Armory.discover(items)
		assert(Armory.bonus(first)>0)
		assert(Armory.equip(items,0,0))
		assert(items.bag.is_empty() and items.gear[0]==first)
		var second=Armory.discover(items)
		assert(second!=first and Armory.equip(items,0,0))
		assert(items.bag==[first] and items.gear[0]==second)
		assert(Armory.swap(items) and items.gear[1]==second)
		assert(Armory.equip(items,1,-1) and items.gear[1]=="")
		assert(items.bag==[first,second])
		for i in range(Armory.WEAPONS.size()): Armory.discover(items)
		assert(Armory.valid(items) and Armory.discover(items)=="")
		assert(items.bag.size()+2-items.gear.count("")==Armory.WEAPONS.size())
		var prior=items.duplicate(true)
		for pair in [[0,-2],[0,items.bag.size()],[-1,0],[2,0]]:
			assert(not Armory.equip(items,pair[0],pair[1]))
		assert(prior==items)
	assert(Armory.bonus("")==0 and Armory.bonus("흑도")==5)
	for invalid in [{},{"gear":[],"bag":[]},{"gear":["",""],"bag":[""]},{"gear":["무명 검",""],"bag":["무명 검"]},{"gear":["","없는 무기"],"bag":[]},{"gear":[null,""],"bag":[]}]:
		assert(not Armory.valid(invalid))
		assert(not Armory.swap(invalid) and Armory.discover(invalid)=="")
	print("PASS armory starting gear, swaps, unique drops, exhaustion, invalid data")
	quit()
