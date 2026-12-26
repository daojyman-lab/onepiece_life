extends SceneTree

const Armory=preload("res://armory.gd")

func _initialize():
	var starters = ["요리사의 대형 포크","목수장의 낡은 망치","가죽 장갑"]
	for id in range(4,7):
		var weapon = starters[id-4]
		var newcomer = Armory.initial(id)
		assert(newcomer.gear[1]==weapon and Armory.bonus(weapon)==1)
		assert(Armory.swap(newcomer))
		assert(Armory.recruit(newcomer,id,3))
		assert(newcomer.gear[0]==weapon and newcomer.gear[3]=="")
		assert(Armory.equip(newcomer,0,-1))
		assert(Armory.recruit(newcomer,id,4))
		assert(newcomer.bag==[weapon] and newcomer.gear[4]=="")
	var items=Armory.initial(1)
	for k in range(3,8):
		assert(Armory.recruit(items,k-1,k))
	assert(items.gear==["","무명 검","","","낡은 권총"]+starters)
	assert(Armory.valid(items))
	var before=items.duplicate(true)
	assert(not Armory.recruit(items,0,8))
	assert(not Armory.recruit(items,7,7))
	assert(not Armory.swap(items,2,7))
	assert(before==items)
	assert(Armory.recruit(items,0,7))
	assert(items.gear[7]=="눈금 새긴 길잡이봉" and items.bag==["가죽 장갑"])
	assert(Armory.equip(items,7,0))
	assert(Armory.swap(items,7,5))
	assert(items.gear[7]==starters[0] and items.gear[5]==starters[2])
	for i in range(Armory.WEAPONS.size()): Armory.discover(items)
	assert(Armory.valid(items) and Armory.discover(items)=="")
	print("PASS seven crew gear slots, extra starters, replacement and unique inventory")
	quit()
