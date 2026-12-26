extends SceneTree

const Save=preload("res://checkpoint.gd")
var ui

func click(prefix):
	for b in ui.content.find_children("*","Button",true,false):
		if not b.disabled and b.text.begins_with(prefix):
			b.pressed.emit()
			return
	assert(false,prefix)

func _initialize():
	seed(813)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	for id in [2,3,0]:
		t.road[t.step]=["선술집"]
		t.enter("선술집")
		t.candidates=[id]
		if id==0:
			t.reserve[1]=["강타"]
			t.boons.fruits={1:"ember"}
			t.boons.haki={1:["견문색"]}
			t.boons.discipline=[1]
		ui.render()
		var role=ui.life.FRIENDS[id][0]
		click(role)
		if id!=0: click(role+" 영입 확정")
	assert(t.crew().size()==t.capacity()+1 and t.recruit_id==0 and t.farewell==-1)
	var store=Save.new()
	var before=var_to_bytes(store.fields(t))
	click("검사")
	assert(t.farewell==1)
	var labels=ui.content.find_children("*","Label",true,false)
	assert(labels.any(func(label): return "보관 1장" in label.text))
	assert(labels.any(func(label): return "불씨 열매" in label.text))
	click("작별 대상 변경")
	assert(t.farewell==-1 and t.recruit_id==0)
	assert(before==var_to_bytes(store.fields(t)))
	click("선의")
	assert(t.farewell==3 and t.reserve[1]==["강타"] and t.boons.fruits[1]=="ember")
	click("작별 대상 변경")
	click("검사")
	for text in ["무명 검","견문색","기초 단련"]:
		assert(text in ui.farewell_summary(1))
	click("항해사 영입 확정")
	assert(t.page=="map" and "무명 검" in t.items.bag and t.reserve[1].is_empty())
	assert(1 not in t.boons.fruits and "ember" in t.boons.consumed)
	assert(1 not in t.boons.haki and 1 not in t.boons.discipline)
	ui.queue_free()
	print("PASS farewell preview, stored card, fruit and lossless reselection")
	quit()
