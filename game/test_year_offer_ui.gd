extends SceneTree

const Years=preload("res://year_flow.gd")
var ui

func button(label):
	for b in ui.content.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and label in b.text: return b
	return null

func visible_text():
	var lines=[]
	for item in ui.content.find_children("*","Control",true,false):
		if item.is_visible_in_tree() and (item is Label or item is Button):
			lines.append(item.text)
			lines.append(item.tooltip_text)
	return "\n".join(lines)

func _initialize():
	call_deferred("verify")

func verify():
	seed(392)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	ui.options.tips=true
	for i in range(3): ui.life.choose(0)
	ui.life.talent=92
	ui.depart()
	ui.state=null
	var t=ui.trip
	t.chapter=3
	t.page="growth"
	Years.begin(t,true)
	t.boons.fruits={0:"ember"}
	t.gold=30
	Years.select_site(t,1)
	ui.render()
	await process_frame
	var offer=button("추가 후보 공개")
	assert(offer!=null and not offer.disabled)
	assert("열매 강화" in offer.text and "잔액 15만" in offer.text,offer.text)
	var hidden=visible_text()
	assert("잠재력" not in hidden and "열매의 힘 집중" not in hidden,hidden)
	assert(not t.boons.year.paid and t.gold==30)
	offer.pressed.emit()
	await process_frame
	assert(t.gold==15 and t.boons.year.paid and button("추가 후보 공개")==null)
	assert("잠재력" in visible_text() and button("열매의 힘 집중")!=null)
	button("다른 장소 보기").pressed.emit()
	await process_frame
	assert(t.boons.year.site==2 and t.boons.year.paid and t.gold==15)
	assert(button("추가 후보 공개")==null and button("열매의 힘 두르기")!=null)
	assert(not t.boons.has("awakening_used"))
	ui.queue_free()
	await process_frame
	print("PASS year offer category, projected balance, hidden awakening and paid site change")
	quit()
