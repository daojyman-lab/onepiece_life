extends SceneTree
const Save=preload("res://checkpoint.gd")
var ui

func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,"missing "+label)

func _initialize():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	ui.options.tips=true
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.depart()
	var c=ui.state
	c.actor=1
	c.hands=[[],["납도","베기","강타"],["투척"]]
	c.piles[1]=["버티기","흘리기"]
	ui.render()
	var store=Save.new()
	var initial=var_to_bytes(store.fields(c))
	press("납도")
	press("취소")
	assert(initial==var_to_bytes(store.fields(c)))
	press("납도")
	press("강타")
	assert(c.discard[1].has("강타") and c.hands[1].has("베기"))
	assert(c.ashes.has("납도") and c.hands[1].size()==3)
	c.hands[1]=["기압 읽기"]
	c.piles[1]=["메스","지혈"]
	ui.render()
	press("기압 읽기")
	assert(ui.content.find_children("*","Button",true,false).any(func(b): return "메스" in b.text and "사용 후 턴 종료 시" in b.tooltip_text))
	press("메스")
	assert(c.hands[1]==["메스"] and c.piles[1]==["지혈"])
	c.hands[1]=["진단","장전"]
	c.piles[1]=["베기","긴급 수술"]
	ui.render()
	press("진단")
	press("장전")
	var saved={"version":1,"origin":store.fields(ui.life),"trip":store.fields(ui.trip),"combat":store.fields(c)}
	var restored=store.decode(bytes_to_var(var_to_bytes(saved)))
	assert(restored.size()==3)
	var resumed=restored[2]
	assert(resumed.price(1,0)==1 and resumed.retained.has(1))
	ui.queue_free()
	print("PASS tactics UI, cancellation and saved per-card effects")
	quit()
