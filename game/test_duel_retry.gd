extends SceneTree

const Years=preload("res://year_flow.gd")
var ui

func resources(t):
	return var_to_bytes([t.health,t.maximum,t.gold,t.items,t.relics,t.decks,t.reserve,t.victories])

func press(label):
	for b in ui.content.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func fresh(t,foe,before):
	assert(t.page=="fight" and t.port=="재회전" and t.foe==foe)
	assert(ui.state.turn==1 and not ui.state.finished() and ui.state.enemy==foe[1])
	assert(ui.state.used==0 and resources(t)==before)

func _initialize():
	call_deferred("verify")

func verify():
	seed(124)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.depart()
	var t=ui.trip
	for chapter in [2,3]:
		t.page="growth"
		t.advance(true)
	t.page="growth"
	t.gold=47
	Years.begin(t,true)
	for k in t.crew():
		Years.select_site(t,1 if k==0 else 2)
		Years.choose(t,0)
	Years.reunite(t)
	for k in t.crew(): Years.welcome(t)
	var before=resources(t)
	ui.state=t.fight()
	fresh(t,Years.DUEL,before)
	ui.state.turn=3
	ui.state.hp[0]-=4
	ui.state.echoes.turn_damage={1:12,2:23}
	ui.state.echoes.turn_cards={2:["빈틈 만들기","강타"]}
	ui.state.enemy=0
	ui.render()
	press("심화 모의전 연습")
	fresh(t,Years.CHALLENGE,before)
	ui.state.turn=5
	ui.state.hp[0]=0
	ui.render()
	assert(not ui.content.find_children("*","Label",true,false).any(func(label): return "직전 등대" in label.text))
	press("등대 모의전 연습")
	fresh(t,Years.DUEL,before)
	ui.state.enemy=0
	ui.render()
	assert(ui.content.find_children("*","Label",true,false).any(func(label): return "직전 등대" in label.text and "23" in label.text))
	assert(ui.content.find_children("*","Label",true,false).any(func(label): return "빈틈 만들기 → 강타" in label.text))
	press("4장 항해 시작")
	await process_frame
	assert(t.chapter==4 and t.step==0 and t.page=="map")
	assert(resources(t)==before)
	ui.queue_free()
	await process_frame
	print("PASS normal duel, challenge retry, defeat, normal retry and preserved voyage")
	quit()
