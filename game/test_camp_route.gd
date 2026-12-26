extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
const Forecast=preload("res://forecast.gd")

func check(medic:bool,action:String):
	var life=Life.new()
	life.begin(0)
	for i in range(3): life.choose(0)
	life.choose_mentor(6)
	life.choose_friend(2 if medic else 1)
	life.promise(false)
	life.gift=""
	life.talent=0
	var t=Voyage.new(life)
	t.page="growth"
	t.advance(false)
	t.road[t.step]=["정비"]
	t.health=t.maximum.duplicate()
	t.health[0]-=2
	t.health[1]-=5
	assert(t.page=="map")
	var store=Save.new()
	var before=var_to_bytes([store.fields(t.life),store.fields(t)])
	var hint=Forecast.node_hint(t,t.step,"정비")
	assert(hint==Forecast.node_hint(t,t.step,"정비"))
	assert(before==var_to_bytes([store.fields(t.life),store.fields(t)]))
	assert("휴식 합계 +7" in hint,hint)
	if medic: assert("의무실 합계 +7" in hint,hint)
	else: assert("의무실" not in hint,hint)
	life.talent=54
	t.relics=["교대 종","훈련용 모래시계"]
	t.boons.repair=1
	var bonus=Forecast.node_hint(t,t.step,"정비")
	for text in ["휴식 합계 +9","선장 최대 체력 +2","공동 방어 +1","재굴림 +1","서로 다른 행동 2회"]:
		assert(text in bonus,bonus)
	assert(Forecast.node_hint(t,t.step+1,"정비")=="정비")
	life.talent=0
	t.relics=[]
	t.boons.erase("repair")
	var total=t.health[0]+t.health[1]
	t.enter("정비")
	t.service(action)
	assert(t.health==t.maximum and t.health[0]+t.health[1]-total==7)

func _initialize():
	seed(620)
	check(false,"휴식")
	check(true,"휴식")
	check(true,"의무실")
	print("PASS camp map hints, capped recovery, medic eligibility and immutable previews")
	quit()
