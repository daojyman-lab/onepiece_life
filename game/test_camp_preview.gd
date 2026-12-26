extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
var store=Save.new()

func trip(talent:int,medic:bool):
	var life=Life.new()
	life.begin(0)
	for i in range(3): life.choose(0)
	life.choose_mentor(6)
	life.choose_friend(2 if medic else 1)
	life.promise(false)
	life.gift=""
	life.background=6
	life.talent=talent
	var t=Voyage.new(life)
	t.page="growth"
	t.advance(false)
	t.health=[5,6]
	return t

func snapshot(t):
	return var_to_bytes([store.fields(t.life),store.fields(t)])

func preview(t,action:String):
	var before=snapshot(t)
	var result=t.service_preview(action)
	assert(result==t.service_preview(action))
	assert(before==snapshot(t),action)
	return result

func check_action(t,action:String,hp:Array,cap:Array):
	var result=preview(t,action)
	assert(result.health==hp and result.maximum==cap,action)
	var predicted=result.duplicate(true)
	t.service(action)
	assert(t.health==predicted.health and t.maximum==predicted.maximum,action)

func visit(t,node="정비"):
	t.road[t.step]=[node]
	t.enter(node)

func _initialize():
	seed(620)
	var t=trip(54,false)
	assert(preview(t,"휴식")=={})
	visit(t,"수련")
	assert(preview(t,"수련")=={})
	t.resolve(false)
	visit(t)
	assert(preview(t,"의무실")=={} and preview(t,"항해")=={})
	var cap=t.maximum.duplicate()
	cap[0]+=2
	check_action(t,"휴식",[33,34],cap)
	assert(t.page=="map" and t.boons.rested==1 and preview(t,"휴식")=={})
	t.health=[1,1]
	visit(t)
	check_action(t,"휴식",[25,25],cap)
	assert(t.page=="map")

	t=trip(54,true)
	t.relics.append("교대 종")
	visit(t)
	cap=t.maximum.duplicate()
	check_action(t,"의무실",cap,cap)
	assert(t.page=="visit" and t.serviced==["의무실"])
	assert(preview(t,"의무실")=={})
	cap[0]+=2
	check_action(t,"휴식",cap,cap)
	assert(t.page=="map" and t.serviced.is_empty())

	t=trip(58,true)
	t.relics.append("교대 종")
	t.boons.repair=1
	visit(t)
	cap=t.maximum.duplicate()
	t.health=[cap[0]-1,0]
	var defense=t.defense
	check_action(t,"수련",[cap[0],3],cap)
	assert(t.page=="visit" and t.defense==defense and t.boons.team==1)
	assert(preview(t,"수련")=={} and not t.boons.has("repair"))
	check_action(t,"의무실",cap,cap)
	assert(t.page=="map" and preview(t,"의무실")=={})

	t=trip(58,false)
	visit(t)
	defense=t.defense
	check_action(t,"수련",[8,9],t.maximum.duplicate())
	assert(t.page=="map" and t.defense==defense+1)
	print("PASS camp preview purity, action gates, medic, bell, first rest and meditation")
	quit()
