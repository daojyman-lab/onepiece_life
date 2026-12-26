extends SceneTree
const Save=preload("res://checkpoint.gd")
var ui

func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func labels():
	var lines=[]
	for l in ui.find_children("*","Label",true,false): lines.append(l.text)
	return " ".join(lines)

func _initialize():
	call_deferred("verify")

func verify():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.boons.fruit_known={"tide":false,"hawk":true}
	var saved=Save.new()
	var before=var_to_bytes(saved.fields(t))
	ui.render()
	press("열매 수첩")
	assert("급강하" in labels() and "서릿발" not in labels() and "미공개 열매 7종" in labels())
	press("항로로")
	assert(before==var_to_bytes(saved.fields(t)))
	t.road[0]=["보물"]
	t.enter("보물")
	assert(t.boons.fruit_known.size()==10 and not t.boons.fruit_known.tide and t.boons.fruit_known.hawk)
	t.boons.fruit_offer="frost"
	t.boons.fruit_known.frost=false
	t.eat_fruit(1)
	assert(t.boons.consumed==["frost"])
	for j in range(3):
		t.road[t.step]=["선술집"]
		t.enter("선술집")
		t.choose_recruit(t.candidates.front())
		if j==2: t.replace_member(1)
		t.sign_on()
	assert(not t.boons.fruits.has(1))
	ui.render()
	press("열매 수첩")
	assert("작별한 동료" in labels() and "서릿발" in labels())
	var snap={"version":1,"origin":saved.fields(ui.life),"trip":saved.fields(t)}
	assert(saved.decode(snap).size()==3)
	snap.trip.boons.consumed.append("frost")
	assert(saved.decode(snap).is_empty())
	ui.queue_free()
	print("PASS fruit journal masking, partial knowledge, farewell and save validation")
	quit()
