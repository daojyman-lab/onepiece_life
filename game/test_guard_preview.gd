extends SceneTree
const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")
var store=Save.new()

func encounter(actor:int,talent:int):
	var c=Combat.new()
	c.actor=actor
	c.target=1
	c.talent=talent
	c.block=[2,3]
	c.energy=5
	c.hands=[["호위","버티기","베기"],["풍벽","보호 붕대","응급 이송"],["엄호","공동 방어","나란히 막기"]]
	return c

func preview(c,owner:int,index:int):
	var before=var_to_bytes(store.fields(c))
	var result=c.preview_guard(owner,index)
	assert(result==c.preview_guard(owner,index))
	assert(before==var_to_bytes(store.fields(c)))
	return result

func check(c,owner:int,index:int,expected:Array):
	var predicted=preview(c,owner,index).duplicate()
	assert(predicted==expected,c.hands[owner][index])
	c.play(owner,index)
	assert(c.block==predicted)

func _initialize():
	seed(462)
	var c=encounter(0,2)
	assert(preview(c,0,2)==[] and preview(c,1,0)==[])
	assert(preview(c,0,-1)==[] and preview(c,2,3)==[])
	c.energy=1
	assert(preview(c,2,1)==[])
	c.energy=5
	c.guard=2
	c.birth=29
	c.echoes.escort=1
	check(c,0,0,[2,19])
	c.hands[0].append("호위")
	check(c,0,2,[2,32])

	c=encounter(0,14)
	c.birth=8
	c.guard=1
	check(c,0,1,[13,3])
	c.cover_bonus=2
	check(c,2,0,[13,12])

	c=encounter(1,17)
	c.hp[0]=21
	c.wet=2
	check(c,1,0,[2,12])
	c.hp[0]=22
	c.target=0
	check(c,1,0,[9,12])
	c.hp[1]=11
	check(c,1,0,[9,21])

	c=encounter(1,41)
	c.birth=25
	c.echoes.team=1
	check(c,2,1,[9,13])

	c=encounter(0,94)
	c.weak=1
	check(c,2,2,[7,8])
	check(c,2,1,[10,11])
	c.hp[1]=0
	assert(preview(c,2,0)==[])
	c.hands[2].append("공동 방어+")
	c.energy=2
	check(c,2,1,[15,11])
	print("PASS guard preview, five talents, targeting, team defense and unchanged combat state")
	quit()
