extends SceneTree
const Save=preload("res://checkpoint.gd")
var ui

func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func _initialize():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.life.stats["통솔"]=2
	ui.depart()
	var t=ui.trip
	t.chapter=3
	t.page="growth"
	t.advance(false)
	for kind in ["견문색","무장색","패왕색"]:
		t.road[t.step]=["수련"]
		t.enter("수련")
		ui.render()
		press("패기 수련")
		press("검사")
		assert(not ui.find_children("*","Button",true,false).any(func(b): return "패왕색" in b.text))
		press("수련 선택으로")
		press("패기 수련")
		press(kind)
		assert(t.page=="map" and kind in t.boons.haki[0])
	t.road[t.step]=["강적"]
	ui.arrive("강적")
	var c=ui.state
	c.turn=3
	c.energy=0
	ui.render()
	assert(c.will_dodge(0) and not c.active_used)
	var hp=c.hp[0]
	press("턴 종료")
	assert(c.hp[0]==hp and not c.active_used)
	var save=Save.new()
	var snapshot={"version":1,"origin":save.fields(ui.life),"trip":save.fields(t),"combat":save.fields(c)}
	var loaded=save.decode(bytes_to_var(var_to_bytes(snapshot)))
	assert(loaded[2].has_haki(0,"무장색") and loaded[2].has_conqueror())
	loaded[2].turn=6
	assert(not loaded[2].will_dodge(0))
	snapshot.trip.boons.haki[2]=["무장색"]
	assert(save.decode(snapshot).is_empty())
	ui.queue_free()
	print("PASS haki menus, automatic dodge at zero energy and saved cooldown")
	quit()
