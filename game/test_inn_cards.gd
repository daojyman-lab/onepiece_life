extends SceneTree

const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
const PORTRAIT="res://inn_portrait.gd"
var ui
var store=Save.new()

func portraits(parent):
	return parent.find_children("*","Control",true,false).filter(func(node):
		var script=node.get_script()
		return script!=null and script.resource_path==PORTRAIT
	)

func button(prefix:String):
	var matches=ui.find_children("*","Button",true,false).filter(func(b):
		return not b.disabled and b.text.begins_with(prefix)
	)
	assert(matches.size()==1,prefix)
	return matches.front()

func snapshot():
	return var_to_bytes([store.fields(ui.life),store.fields(ui.trip),Voyage.Profiles.DATA])

func _initialize():
	seed(835)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.life.background=16
	ui.life.talent=34
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.enter("선술집")
	assert(t.candidates.size()==4)
	var initial=snapshot()
	ui.render()
	assert(snapshot()==initial)
	for role in t.candidates.duplicate():
		assert(portraits(ui).size()==t.candidates.size())
		var id=t.candidate_profile(role)
		var prefix=Voyage.JOBS[role]+" "+Voyage.Profiles.DATA[id][0]
		var card=button(prefix)
		var icons=portraits(card)
		assert(icons.size()==1 and icons[0].profile==id)
		var weapon=Voyage.Profiles.DATA[id][2]
		var armed=weapon!="" and weapon not in t.items.gear and weapon not in t.items.bag
		assert(icons[0].weapon==(weapon if armed else ""))
		card.pressed.emit()
		assert(t.recruit_id==role)
		var detail=portraits(ui)
		assert(detail.size()==1 and detail[0].profile==id)
		assert(detail[0].weapon==icons[0].weapon)
		for name in t.candidate_deck(role):
			var tile=ui.content.find_children("*","Button",true,false).filter(func(b):return b.text.split(" ×")[0]==name)
			assert(tile.size()==1)
			tile[0].focus_entered.emit()
			assert(ui.content.get_children().any(func(n):return n is Label and n.text.begins_with(name+"    ·    비용")))
		button("후보 다시 보기").pressed.emit()
		assert(t.recruit_id==-1 and t.farewell==-1)
		assert(snapshot()==initial)
		var restored=portraits(button(prefix))
		assert(restored.size()==1 and restored[0].profile==id)
	assert(portraits(ui).size()==t.candidates.size())
	ui.queue_free()
	for i in range(100):
		var face=load(PORTRAIT).new()
		face.profile=i
		root.add_child(face)
	await process_frame
	await process_frame
	print("PASS inn candidate portraits, detail consistency, return and unchanged voyage data")
	quit()
