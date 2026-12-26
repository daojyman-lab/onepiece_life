extends SceneTree
const Years=preload("res://year_flow.gd")
const Save=preload("res://checkpoint.gd")
var ui
func press(prefix):
	for b in ui.content.find_children("*","Button",true,false):
		if b.text.begins_with(prefix) and not b.disabled:
			b.pressed.emit()
			return
	assert(false,str(prefix))

func _initialize():
	seed(124)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.depart()
	var t=ui.trip
	for i in [2,3]:
		t.page="growth"
		t.advance(true)
	t.page="growth"
	t.gold=15
	var gear=t.items.duplicate(true)
	ui.render()
	press("공격 훈련")
	assert(t.chapter==4 and t.page=="growth" and t.boons.year.index==0)
	press("절벽 훈련장")
	press("추가 후보")
	Years.invest(t)
	assert(t.gold==0 and t.boons.year.paid)
	var store=Save.new()
	var snap={"version":1,"origin":store.fields(ui.life),"trip":store.fields(t)}
	var restored=store.decode(bytes_to_var(var_to_bytes(snap)))
	assert(restored.size()==3)
	snap.trip.boons.year.index=9
	assert(store.decode(snap).is_empty())
	ui.life=restored[0]
	t=restored[1]
	ui.trip=t
	ui.render()
	press("실전 연마")
	assert(t.decks[0].any(func(n):return n.ends_with("+")))
	press("해안 사원")
	Years.invest(t)
	assert(not t.boons.year.paid)
	press("파도 앞의 자세")
	press("17세")
	press("다음 동료")
	press("등대 모의전")
	assert(t.port=="재회전" and ui.state.kind=="재회전")
	ui.state.enemy=0
	ui.render()
	press("4장 항해")
	assert(t.page=="map" and t.items==gear and t.boons.year_log.size()==4)
	assert(t.boons.year_guard==[1] and t.gold==0)
	t.road[0]=["전투"]
	t.enter("전투")
	assert(t.fight().block[1]>=3)
	print("PASS two-year training, payment once, save, upgrade, guard and reunion")
	quit()
