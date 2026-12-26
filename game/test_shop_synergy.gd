extends SceneTree

func shop_tip(ui):
	for b in ui.content.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and "연막 보관" in b.text:
			assert(not b.disabled)
			return b.tooltip_text
	assert(false,"연막 상품이 보이지 않습니다.")
	return ""

func _initialize():
	call_deferred("verify")

func verify():
	seed(307)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.gift=""
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	ui.state=null
	t.advance(true)
	t.roles[1]=6
	t.decks[1]=["연환권","회전 뒤꿈치차기","잽"]
	t.reserve[2]=["양현 협공"]
	t.road[t.step]=["상점"]
	t.enter("상점")
	t.gold=100
	t.boons.wares=["연막"]
	ui.options.tips=true
	ui.render()
	await process_frame
	var tip=shop_tip(ui)
	assert("연계" in tip and "회전 뒤꿈치차기" in tip and "양현 협공" not in tip,tip)
	assert("돌풍" in ui.Combat.shop_links([["돌풍"],[],[]],"물통"))
	assert("물길 잇기" in ui.Combat.shop_links([[],["물길 잇기"],[]],"물통"))
	ui.options.tips=false
	ui.render()
	await process_frame
	var hidden=shop_tip(ui)
	assert("연계" not in hidden and "회전 뒤꿈치차기" not in hidden and "양현 협공" not in hidden,hidden)
	assert(t.gold==100 and t.reserve[2]==["양현 협공"] and t.boons.wares==["연막"])
	ui.queue_free()
	await process_frame
	print("PASS shop synergy tooltip, equipped cards only and tips toggle")
	quit()
