extends SceneTree
const Voyage=preload('res://voyage.gd')
const Save=preload("res://checkpoint.gd")
var ui
func click(label):
	for b in ui.find_children("*","Button",true,false):
		if not b.disabled and b.text.begins_with(label):
			b.pressed.emit()
			return
	assert(false,label)
func reload_trip():
	var store=Save.new()
	var snap={"version":1,"origin":store.fields(ui.life),"trip":store.fields(ui.trip)}
	if ui.trip.page=="fight": snap.combat=store.fields(ui.state)
	var restored=store.decode(bytes_to_var(var_to_bytes(snap)))
	assert(restored.size()==3)
	ui.life=restored[0]
	ui.trip=restored[1]
	ui.state=restored[2]
	ui.render()
func _initialize():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.depart()
	ui.state.enemy=0
	ui.trip.victory(ui.state)
	ui.trip.advance(true)
	assert("선술집" in ui.trip.road[0])
	for id in [2,3,0]:
		var t=ui.trip
		t.road[t.step]=["선술집"]
		t.enter("선술집")
		t.candidates=[id]
		ui.render()
		click(ui.life.FRIENDS[id][0])
		if id==0:
			click("검사")
			click("후보 다시 보기")
			assert(t.roles[1]==1)
			click("항해사")
			click("검사")
		reload_trip()
		click(ui.life.FRIENDS[id][0]+" 영입 확정")
		assert(ui.trip.page=="map")
	assert(ui.trip.roles==[-1,0,-1,2,3])
	assert("무명 검" in ui.trip.items.bag)
	ui.trip.road[ui.trip.step]=["전투"]
	ui.arrive("전투")
	reload_trip()
	assert(ui.state.living()==[0,1,3,4])
	assert(ui.state.hands[ui.state.actor].size()==4)
	ui.state.enemy=0
	ui.trip.victory(ui.state)
	assert(ui.trip.offers.size()==5)
	ui.trip.resolve(false)
	for id in [4,5,6]:
		var t=ui.trip
		assert(t.capacity()==id-1)
		t.road[t.step]=["보물"]
		t.enter("보물")
		var relic=Voyage.Relics.CREW_RELICS[id-4]
		t.stock=[relic]
		t.acquire(relic)
		assert(t.capacity()==id)
		t.road[t.step]=["선술집"]
		t.enter("선술집")
		t.candidates=[id]
		ui.render()
		click(Voyage.JOBS[id])
		click(Voyage.JOBS[id]+" 영입 확정")
		assert(t.crew().size()==id+1)
		reload_trip()
	ui.trip.road[ui.trip.step]=["전투"]
	ui.arrive("전투")
	reload_trip()
	assert(ui.state.living()==[0,1,3,4,5,6,7])
	ui.state.enemy=0
	ui.trip.victory(ui.state)
	assert(ui.trip.offers.size()==8)
	ui.render()
	click("건너뛰기")
	ui.trip.step=6
	ui.trip.road[ui.trip.step]=["선술집"]
	ui.arrive("선술집")
	ui.render()
	click("검사")
	click("격투가")
	click("검사 영입 확정")
	assert(ui.trip.roles[7]==1 and ui.trip.crew().size()==7)
	reload_trip()
	print("PASS three capacity relics, seven fighters, eight decks, full inn replacement")
	ui.queue_free()
	print("PASS inn UI, full crew, farewell cancellation, stored weapons, team reload and loot")
	quit()


