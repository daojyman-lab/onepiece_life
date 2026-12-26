extends SceneTree
const Save=preload("res://checkpoint.gd")
const Voyage=preload("res://voyage.gd")
var ui
func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func _initialize():
	call_deferred("verify")

func verify():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.enter("선술집")
	t.candidates=[3]
	var id=t.candidate_profile(3)
	var person=Voyage.Profiles.DATA[id]
	var deck=t.candidate_deck(3)
	ui.render()
	press(person[0])
	press("후보 다시 보기")
	assert(t.candidate_profile(3)==id)
	press(person[0])
	press("영입 확정")
	assert(t.decks[3]==deck and t.items.gear[3]==person[2] and person[0] in ui.owner_name(3))
	t.road[t.step]=["정비"]
	t.enter("정비")
	var funds=t.gold
	ui.render()
	assert(ui.content.find_children("*","Button",true,false).any(func(b): return "대화 후 %d만 베리"%(funds+30) in b.text))
	press(Voyage.Stories.personal(id)[2])
	assert(t.gold==funds+30 and t.serviced.is_empty() and t.story_owner()==-1)
	t.listen(3,true)
	assert(t.gold==funds+30)
	var save=Save.new()
	var snap={"version":1,"origin":save.fields(ui.life),"trip":save.fields(t)}
	var restored=save.decode(bytes_to_var(var_to_bytes(snap)))
	assert(restored.size()==3 and restored[1].crew_name(3)==t.crew_name(3) and restored[1].story_owner()==-1)
	snap.trip.boons.profiles[3]=0
	assert(save.decode(snap).is_empty())
	ui.queue_free()
	print("PASS stable recruit, personal deck and gear, camp choice, single reward and save")
	quit()
