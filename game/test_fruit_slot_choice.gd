extends SceneTree

const Save=preload("res://checkpoint.gd")
const Combat=preload("res://combat.gd")
var ui

func press(label):
	for b in ui.content.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func _initialize():
	call_deferred("verify")

func verify():
	seed(964)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.road[t.step]=["보물"]
	t.enter("보물")
	t.boons.fruit_offer="tide"
	t.boons.fruit_known.tide=false
	var store=Save.new()
	var before=var_to_bytes(store.fields(t))
	t.eat_fruit(0,-1,0)
	assert(before==var_to_bytes(store.fields(t)))
	var deck=t.decks[0].duplicate()
	var reserve=t.reserve[0].duplicate()
	reserve.append(deck[1])
	deck[1]=Combat.FRUIT_SKILLS["tide"]
	ui.render()
	await process_frame
	press("정체불명의 열매")
	press("보관 카드 변경")
	press("변경 취소")
	assert(ui.fruit_menu.chosen==-1)
	press("보관 카드 변경")
	press("2번 ·")
	press("검사")
	assert(ui.fruit_menu.chosen==-1)
	press("선장")
	press("보관 카드 변경")
	press("2번 ·")
	assert(before==var_to_bytes(store.fields(t)))
	press("선장에게 먹이기")
	assert(t.boons.fruits[0]=="tide")
	assert(t.decks[0]==deck and t.reserve[0]==reserve)
	var restored=store.decode(bytes_to_var(var_to_bytes({"version":1,"origin":store.fields(ui.life),"trip":store.fields(t)})))
	assert(restored.size()>=2 and restored[1].decks[0]==deck and restored[1].reserve[0]==reserve)
	ui.queue_free()
	await process_frame
	print("PASS hidden fruit slot choice, protected slot and selected card storage")
	quit()
