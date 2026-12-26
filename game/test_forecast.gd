extends SceneTree

const Forecast=preload("res://forecast.gd")
const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")

func _initialize():
	var cycle="젖음 → 빙결 → 화상 → 중독 → 출혈"
	assert(Forecast.node_hint(null,0,"강적")=="강적")
	assert(cycle in Forecast.node_hint({},0,"강적"))
	assert("적 방어 4" in Forecast.node_hint({"life":{"ascension":8}},0,"강적"))
	var mock={"life":{"ascension":8},"health":[10,20],"boons":{"haki":{1:["패왕색"]}}}
	for id in [49,50,51,52,61]:
		mock.life.talent=id
		var hint=Forecast.node_hint(mock,2,"강적")
		assert("적 방어 2" in hint and cycle in hint)
		assert({49:"첫 빙결 면역",50:"첫 젖음 면역",51:"첫 화상 면역",52:"첫 중독 제거",61:"붕대 사용 시 출혈 제거"}[id] in hint)
		assert(Forecast.node_hint(mock,2,"전투")=="전투")
	var life=Life.new()
	for i in range(3): life.choose(i)
	var t=Voyage.new(life)
	assert(Forecast.lines(t).is_empty())
	for chapter in range(2,6):
		t.chapter=chapter
		t.page="map"
		t.road=[["강적"],["사건","강적"],["사건"],["강적"],["보스"]]
		t.step=1
		t.events=[2,0,1]
		t.boons={}
		assert(Forecast.lines(t).is_empty())
		t.boons={"scout":2,"elite_map":1,"elite_plan":1}
		var before=var_to_bytes([t.boons,t.road,t.events,t.step])
		seed(403)
		var expected=randi()
		seed(403)
		var lines=Forecast.lines(t)
		assert(randi()==expected)
		assert(before==var_to_bytes([t.boons,t.road,t.events,t.step]))
		assert(lines.size()==3)
		assert("모래톱의 서신 → 바닥이 드러난 우물" in lines[0])
		assert("2·4번째" in lines[1])
		t.step=2
		assert(Forecast.lines(t)[0]=="다음 사건   모래톱의 서신")
		t.step=4
		assert(Forecast.lines(t).is_empty())
		t.step=1
		t.boons.scout=1
		t.events.pop_back()
		assert(Forecast.lines(t)[0]=="다음 사건   바닥이 드러난 우물")
		t.health[1]=0
		assert("동료" not in Forecast.lines(t)[2])
		t.health[1]=30
		t.enter("강적")
		assert(t.foe.slice(0,2)==Forecast.ELITES[chapter])
		var c=t.fight()
		for i in range(3):
			c.turn=i+1
			var intent=c.plan()
			assert(intent[1]==1 and intent[2]==Forecast.CYCLES[chapter][i])
			var action=["선장","동료","전원"][intent[0]]+" "+str(intent[2])
			assert(action in lines[2])
	life.talent=68
	t=Voyage.new(life)
	for chapter in [2,3]:
		t.page="growth"
		t.advance(true)
		if chapter==3: assert(1 not in t.events and 0 in t.events)
		t.road[0]=["사건","수련"]
		t.road[1]=["사건"]
		t.road[2]=["사건"]
		var next_id=1 if chapter==2 else 2
		t.events=[0,next_id]
		t.gold=0
		var preview=Voyage.Events.preview(t)
		assert(t.data.adventures[next_id][0] in preview)
		assert(Forecast.lines(t)==[preview])
		t.enter("수련")
		t.resolve(false)
		assert(Forecast.lines(t)==[preview])
		t.enter("사건")
		t.resolve(true)
		assert(t.page=="visit" and t.events==[0,next_id] and Forecast.lines(t)==[preview])
		t.resolve(false)
		assert(t.page=="map" and t.events==[0] and Forecast.lines(t).is_empty())
	print("PASS map forecasts, first event preview, skipped nodes, four elite cycles and preserved RNG")
	quit()
