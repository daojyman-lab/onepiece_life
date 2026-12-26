extends SceneTree

const Armory = preload("res://armory.gd")
const Relics = preload("res://relics.gd")

func _initialize():
	var items=Armory.initial(1)
	for slot in [-1,0,2,4]:
		assert(not Armory.recruit(items,3,slot))
	assert(not Armory.recruit(items,7,3))
	assert(items==Armory.initial(1))
	assert(Armory.recruit(items,3,3))
	assert(Armory.recruit(items,2,4))
	assert(items.gear==["","무명 검","","낡은 권총",""])
	assert(Armory.swap(items,1,4))
	assert(Armory.recruit(items,0,3))
	assert(items.bag==["낡은 권총"])
	assert(Armory.recruit(items,3,1) and items.gear[1]=="")
	assert(Armory.equip(items,1,0))
	assert(Armory.recruit(items,3,4))
	assert(items.gear[4]=="" and items.bag==["무명 검"])
	assert(Armory.equip(items,4,0))
	assert(Armory.swap(items))
	assert(items.gear==["낡은 권총","","","눈금 새긴 길잡이봉","무명 검"])
	assert(Armory.valid(items))
	var prior=items.duplicate(true)
	for slot in [-1,2,5]:
		assert(not Armory.equip(items,slot,-1))
		assert(not Armory.swap(items,slot,4))
		assert(not Armory.swap(items,4,slot))
	assert(items==prior)
	assert(not Armory.valid({"gear":["","",""],"bag":[]}))
	prior.gear[2]="흑도"
	assert(not Armory.valid(prior))
	var t={"maximum":[40,30,0,32,35],"health":[15,20,0,30,22],"relics":[]}
	assert(Relics.grant(t,"꽃잎 주머니"))
	assert(t.maximum==[40,35,0,37,40] and t.health==[15,25,0,35,27])
	assert(Relics.grant(t,"경비대 배지"))
	var c={"block":[3,0,0,1,0],"hp":[15,25,0,35,0]}
	Relics.start(t,c)
	assert(c.block==[6,3,0,4,0])
	print("PASS multi-crew equipment, recruitment, stored weapons and relics")
	quit()
