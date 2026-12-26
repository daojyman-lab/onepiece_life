extends SceneTree

const ComboPanel=preload("res://pair_panel.gd")

func check(names:Array,owners:Array,played:int,damage:int,energy:int,triggers:Array):
	var panel=ComboPanel.new()
	var before=var_to_bytes([names,owners])
	seed(814)
	var next_random=randi()
	seed(814)
	var result=panel.sample(names,owners)
	assert(randi()==next_random)
	assert(before==var_to_bytes([names,owners]))
	assert(result.played==played and result.damage==damage,str(result))
	assert(result.energy==energy and result.triggers==triggers,str(result))

func _initialize():
	check(["연막","회전 뒤꿈치차기"],[2,1],2,14,1,[2])
	check(["회전 뒤꿈치차기","연막"],[1,2],2,14,0,[])
	check(["베기","베기","베기"],[0,0,0],3,18,0,[])
	check(["강타","강타"],[0,0],1,12,1,[])
	check(["연막","회전 뒤꿈치차기","회전 뒤꿈치차기"],[2,1,1],2,14,1,[2])
	var panel=ComboPanel.new()
	for card in preload("res://combat.gd").CARDS:
		var sample=panel.sample([card,"베기"],[1,1])
		assert(sample.energy>=0 and sample.damage>=0,card)
		var shared=panel.sample(["베기",card],[0,2])
		assert(shared.energy>=0 and shared.damage>=0,card)
	print("PASS combo order, trigger positions, repeated copies, energy, inputs and RNG")
	quit()
