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
	ui.depart()
	var original=ui.state
	ui.state=preload("res://combat.gd").new()
	ui.state.actor=0
	ui.state.hands=[["선두 정찰","교차 포격"],[],["소화조 출동","그물 투척"]]
	ui.render()
	assert(ui.find_children("*","Button",true,false).any(func(b): return "소화조 출동" in b.text and "연계 가능" in b.text))
	assert(not ui.find_children("*","Button",true,false).any(func(b): return "그물 투척" in b.text and "연계 가능" in b.text))
	press("소화조 출동")
	assert(ui.state.wet==3)
	assert(ui.find_children("*","Button",true,false).any(func(b): return "그물 투척" in b.text and "연계 가능" in b.text))
	press("그물 투척")
	assert(ui.state.weak==2)
	ui.state=original
	var boss=ui.state
	boss.actor=0
	boss.hands=[["얼음 송곳"],[],["물통"]]
	ui.render()
	assert(ui.find_children("*","Button",true,false).any(func(b): return "방어 −5" in b.text))
	press("물통")
	press("얼음 송곳")
	assert(boss.weak==1 and not boss.echoes.has("frozen"))
	boss.enemy=0
	ui.trip.victory(boss)
	ui.trip.advance(true)
	ui.arrive("전투")
	var c=ui.state
	c.actor=0
	c.hands=[["얼음 송곳"],[],["물통","쇠약 가루","독병"]]
	ui.render()
	press("물통")
	press("얼음 송곳")
	press("쇠약 가루")
	var enemy=c.enemy
	press("독병   → 3")
	assert(c.enemy==enemy-3 and c.echoes.has("frozen"))
	var store=Save.new()
	var data={"version":1,"origin":store.fields(ui.life),"trip":store.fields(ui.trip),"combat":store.fields(c)}
	var before=var_to_bytes(data.combat)
	press("상태 설명")
	var labels=ui.find_children("*","Label",true,false)
	assert("빙결" in labels[2].text and "중독" in labels[3].text)
	press("전투로 돌아가기")
	assert(before==var_to_bytes(store.fields(c)))
	var restored=store.decode(bytes_to_var(var_to_bytes(data)))[2]
	var hp=restored.hp.duplicate()
	restored.end_turn()
	assert(restored.hp==hp and restored.enemy==enemy-6 and not restored.echoes.has("frozen"))
	ui.queue_free()
	print("PASS elemental combos, status guide, saved freeze and poison")
	quit()
