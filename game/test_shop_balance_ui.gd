extends SceneTree

func offer(ui,text):
	for b in ui.content.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and text in b.text:
			assert(not b.disabled)
			return b
	assert(false,text)
	return null

func _initialize():
	call_deferred("verify")

func verify():
	seed(307)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.gift=""
	ui.life.background=0
	ui.life.talent=73
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	ui.state=null
	t.advance(true)
	t.road[t.step]=["상점"]
	t.enter("상점")
	t.boons.wares=["연막"]
	t.gold=19
	ui.render()
	await process_frame
	for b in ui.content.find_children("*","Button",true,false):
		if "연막 보관" in b.text:
			assert(b.disabled)
			b.mouse_entered.emit()
			assert("1만 베리가 더 필요" in ui.content.get_node("ShopMerchant").message)
	t.life.gift="도금 단추"
	ui.render()
	await process_frame
	offer(ui,"연막 보관").focus_entered.emit()
	assert("잔액 19만" in ui.content.get_node("ShopMerchant").message)
	t.life.gift=""
	t.gold=100
	ui.options.tips=true
	ui.render()
	await process_frame
	var merchant=ui.content.get_node("ShopMerchant")
	var card=offer(ui,"연막 보관")
	var training=offer(ui,"공격 +1")
	var strength=t.strength
	training.focus_entered.emit()
	assert("잔액 72만" in merchant.message,str(merchant.message))
	card.focus_entered.emit()
	var preview=merchant.message
	assert("잔액 82만" in preview,str(preview))
	assert(t.gold==100 and t.strength==strength and t.page=="visit")
	card.pressed.emit()
	assert(t.gold==82 and "잔액 %d만"%t.gold in preview)
	assert("연막" in t.reserve[2] and t.page=="map")
	ui.queue_free()
	await process_frame
	print("PASS merchant card and training balances with talent refund and actual purchase")
	quit()
