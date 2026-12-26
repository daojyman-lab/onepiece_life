extends SceneTree
const Save=preload("res://checkpoint.gd")
const Combat=preload("res://combat.gd")
const Menu=preload("res://fruit_menu.gd")
var ui

func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func reload_visit():
	var s=Save.new()
	var data={"version":1,"origin":s.fields(ui.life),"trip":s.fields(ui.trip)}
	var loaded=s.decode(bytes_to_var(var_to_bytes(data)))
	ui.life=loaded[0]
	ui.trip=loaded[1]
	ui.render()
	return ui.trip

func _initialize():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.road[0]=["상점"]
	t.enter("상점")
	t.boons.fruit_offer="ember"
	t.gold=89
	t=reload_visit()
	press("불씨 열매")
	assert(ui.find_children("*","Button",true,false).any(func(b): return "선장에게 먹이기" in b.text and b.disabled))
	assert(ui.find_children("*","Label",true,false).any(func(l): return "불꽃 주먹" in l.text))
	press("다른 보상 보기")
	assert(t.gold==89 and t.page=="visit")
	t.gold=90
	press("불씨 열매")
	press("선장에게 먹이기")
	assert(t.gold==0 and t.decks[0].size()==10 and "불꽃 주먹" in t.decks[0])
	press("항로로")
	t.road[1]=["강적"]
	ui.arrive("강적")
	ui.state.enemy=0
	t.victory(ui.state)
	var s=Save.new()
	var reward=var_to_bytes({"version":1,"origin":s.fields(ui.life),"trip":s.fields(t)})
	for id in ["shell","lynx","mist","tide","frost","hawk","resin","eel","echo"]:
		var data=bytes_to_var(reward)
		data.trip.boons.fruit_offer=id
		data.trip.boons.fruit_known[id]=false
		var loaded=s.decode(data)
		assert(loaded.size()==3,id)
		ui.life=loaded[0]
		ui.trip=loaded[1]
		t=ui.trip
		ui.render()
		var skill=Combat.FRUIT_SKILLS[id]
		var title=Menu.DATA[id][0]
		press(title if id=="shell" else "정체불명의 열매")
		var labels=ui.find_children("*","Label",true,false)
		assert(labels.any(func(l): return skill in l.text)==(id=="shell"))
		assert(labels.any(func(l): return title in l.text)==(id=="shell"))
		press("검사에게 먹이기")
		assert(t.gold==35 and skill in t.decks[1] and t.reserve[1].size()==1)
		assert(t.boons.fruits[1]==id)
		assert(ui.find_children("*","Label",true,false).any(func(l): return skill in l.text))
		assert(ui.find_children("*","Label",true,false).any(func(l): return title in l.text))
		press("항로로")
	ui.queue_free()
	print("PASS shop confirmation, two public fruits and eight concealed reveals, deck preservation and reload")
	quit()
