extends SceneTree

var ui

func labels():
	var lines=[]
	for label in ui.content.find_children("*","Label",true,false):
		if label.is_visible_in_tree(): lines.append(label.text)
	return "\n".join(lines)

func press(text):
	for b in ui.content.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and not b.disabled and text in b.text:
			b.pressed.emit()
			return
	assert(false,text)

func _initialize():
	call_deferred("verify")

func verify():
	seed(541)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	var c=ui.state
	c.turn=6
	c.echoes.turn_damage={}
	c.echoes.turn_cards={}
	for turn in range(1,7):
		c.echoes.turn_damage[turn]=20 if turn==6 else 6
		c.echoes.turn_cards[turn]=["베기","강타"] if turn==6 else ["베기"]
	ui.inspect_deck(-4)
	ui.render()
	await process_frame
	var recent=labels()
	assert("6턴 · 피해 20" in recent and "베기 → 강타" in recent,recent)
	var pos=recent.find("6턴 · 피해 20")
	for turn in [5,4,3,2]:
		var next_pos=recent.find("%d턴 · 피해 6"%turn)
		assert(next_pos>pos,recent)
		pos=next_pos
	assert("1턴 · 피해" not in recent)
	press("이전 5턴")
	await process_frame
	var older=labels()
	assert("1턴 · 피해 6" in older and "6턴 · 피해" not in older,older)
	press("최근 5턴")
	await process_frame
	assert(labels()==recent)
	press("전투로 돌아가기")
	await process_frame
	assert(ui.deck_tab==-1 and ui.state==c and c.turn==6)
	assert(ui.content.has_node("BattleStage"))
	ui.queue_free()
	await process_frame
	print("PASS battle turn log, newest first, older page and return to combat")
	quit()
