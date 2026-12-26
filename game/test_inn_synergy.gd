extends SceneTree

const Save=preload("res://checkpoint.gd")
var ui

func button(prefix):
	for b in ui.content.find_children("*","Button",true,false):
		if not b.disabled and b.text.begins_with(prefix): return b
	assert(false,prefix)
	return null

func _initialize():
	seed(835)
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
	t.enter("선술집")
	t.candidates=[0]
	t.decks[2]=["물통"]
	ui.options.tips=true
	ui.render()
	button("항해사 ").pressed.emit()
	assert(t.recruit_id==0 and "돌풍" in t.candidate_deck(0))
	var store=Save.new()
	var before=var_to_bytes(store.fields(t))
	for tips in [true,false]:
		ui.options.tips=tips
		ui.render()
		button("돌풍").focus_entered.emit()
		var labels=ui.content.find_children("*","Label",true,false)
		assert(labels.any(func(n): return n.text.begins_with("돌풍    ·    비용")))
		assert(labels.any(func(n): return "공용 물통" in n.text)==tips)
		assert(before==var_to_bytes(store.fields(t)))
	var shots=["표식탄","조준 사격","돛줄 저격"]
	var targets=ui.Combat.recruit_links(shots,[],"표식탄")
	assert("조준 사격" in targets and "돛줄 저격" in targets)
	assert("개인 표식탄" in ui.Combat.recruit_links(shots,[],"돛줄 저격"))
	assert("공용 밑간" in ui.Combat.recruit_links(["볶아치기"],["밑간"],"볶아치기"))
	ui.queue_free()
	print("PASS inn candidate shared synergy, tips toggle and unchanged voyage")
	quit()
