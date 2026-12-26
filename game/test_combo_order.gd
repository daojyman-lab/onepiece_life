extends SceneTree

const OrderPanel=preload("res://pair_panel.gd")

func order(names:Array,owners:Array):
	var panel=OrderPanel.new()
	var before=var_to_bytes([names,owners])
	seed(563)
	var expected=randi()
	seed(563)
	var result=panel.best_order(names,owners)
	assert(expected==randi())
	assert(before==var_to_bytes([names,owners]))
	return result

func _initialize():
	assert(order(["회전 뒤꿈치차기","연막"],[1,2])==[1,0])
	assert(order(["강타","강타"],[0,0])==[])
	var triple=order(["베기","베기","빈틈 만들기"],[0,0,2])
	assert(triple in [[2,0,1],[2,1,0]])
	assert(order(["베기","강타"],[0,0])==[0,1])
	assert(order(["베기","베기","베기"],[0,0,0])==[0,1,2])
	assert(order(["턱밑 두 번 치기","잽"],[1,1])==[1,0])
	print("PASS combo order by damage, energy, triggers, stable ties, inputs and RNG")
	quit()
