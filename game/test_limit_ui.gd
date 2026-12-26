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
	call_deferred("verify")

func verify():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for n in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.enter("전투")
	ui.state=t.fight()
	ui.state.enemy=0
	t.victory(ui.state)
	t.offers=[[0,"속공"]]
	t.reserve[0]=["강타","버티기","베기","쌍격","연격"]
	t.selected=0
	var before=t.reserve[0].duplicate()
	ui.render()
	press("베기")
	press("쌍격")
	press("취소")
	assert(t.page=="reward" and t.reserve[0]==before)
	press("베기")
	press("쌍격")
	press("잊고 습득 확정")
	assert(t.page=="map" and "쌍격" not in t.reserve[0] and t.reserve[0].size()==5 and t.decks[0][0]=="속공")
	ui.inventory(0)
	ui.render()
	await process_frame
	await process_frame
	var shelf=ui.find_children("*","Button",true,false).filter(func(b): return "연격" in b.text)
	assert(shelf.size()==1 and shelf.front().size.y>0)
	var s=Save.new()
	var snapshot={"version":1,"origin":s.fields(ui.life),"trip":s.fields(t)}
	assert(s.decode(snapshot).size()==3)
	snapshot.trip.bag_slot=5
	assert(s.decode(snapshot).is_empty())
	t.page="visit"
	t.port="인연"
	var found=false
	for id in range(100):
		for branch in range(3):
			t.links[t.step]={"id":id,"branch":branch}
			for first in [true,false]:
				var key=t.Reunions.overflow_card(t,first)
				if key=="": continue
				ui.visit_choice(first)
				assert(not ui.replacement.is_empty())
				ui.mark_forgotten(0)
				ui.finish_replacement(true)
				assert(t.page=="map" and t.reserve[0][0]==key and t.reserve[0].size()==5)
				found=true
				break
			if found: break
		if found: break
	assert(found)
	ui.queue_free()
	print("PASS reserve replacement, cancel, confirmation, inventory visibility and reunion")
	quit()
