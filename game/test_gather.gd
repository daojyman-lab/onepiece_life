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
	ui.render()
	for p in [2,3,4,1,2]:
		press("스승 %d–"%[5*p-4])
		assert(ui.find_children("*","Button",true,false).size()==9)
	press("돌아오는 별")
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.depart()
	var c=ui.state
	c.actor=0
	c.hands=[["베기"],[],["작전 지시"]]
	c.piles[1]=["찌르기","연격"]
	c.discard[1]=[]
	ui.render()
	press("집결")
	press("취소")
	assert(c.can_activate() and not c.active_used)
	press("집결")
	press("연격")
	assert(c.hands[0]==["베기","연격"] and c.piles[1]==["찌르기"])
	assert(not c.can_activate() and c.energy==3)
	var save=Save.new()
	var snapshot={"version":1,"origin":save.fields(ui.life),"trip":save.fields(ui.trip),"combat":save.fields(c)}
	for action in ["play","discard","end","roll"]:
		var copy=save.decode(snapshot.duplicate(true))[2]
		match action:
			"play":
				copy.play(0,0)
				copy.play(0,0)
				assert(copy.energy==1)
			"discard": copy.play(2,0,1)
			"end": copy.end_turn()
			"roll": copy.roll()
		assert("연격" not in copy.discard[0] and "연격" not in copy.piles[0])
		assert("연격" in copy.discard[1]+copy.piles[1]+copy.hands[1])
	print("PASS four lesson pages, gather cancellation, reload and card ownership")
	ui.queue_free()
	quit()
