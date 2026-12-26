extends SceneTree

const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
var ui
func button(prefix:String):
	var matches=ui.find_children("*","Button",true,false).filter(func(b):
		return not b.disabled and b.text.begins_with(prefix)
	)
	assert(matches.size()==1,prefix)
	return matches.front()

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
	ui.life.talent=58
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.relics=["교대 종"]
	t.road[t.step]=["정비"]
	t.enter("정비")
	t.health[0]=t.maximum[0]-8
	t.health[1]=t.maximum[1]-2
	ui.render()
	assert(ui.content.find_children("*","Button",true,false).any(func(b):return b.text.begins_with("의무실") and b.disabled))
	button("수련").focus_entered.emit()
	assert(ui.content.get_children().any(func(n):return n is Label and "실제 회복 합계 5 " in n.text))
	button("수련").pressed.emit()
	assert(t.serviced==["수련"])
	assert(ui.content.get_children().any(func(n):return n is Label and "휴식" in n.text and "실제 회복 합계 5 " in n.text))
	button("휴식").pressed.emit()
	assert(t.page=="map" and t.health==t.maximum)
	print("PASS camp UI locked clinic, effective healing, second choice and exit")
	quit()
