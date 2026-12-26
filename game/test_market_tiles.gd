extends SceneTree
const Badge=preload("res://gift_badge.gd")
const Relics=preload("res://relics.gd")
func _initialize():
	call_deferred("verify")

func verify():
	assert(Badge.EXTRA.size()==33)
	for key in Relics.CATALOG: assert(Badge.EXTRA.count(key)+Badge.KEYS.count(key)==1)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.road[0]=["상점"]
	t.enter("상점")
	t.gold=50
	t.stock=["교대 종","단단한 조개","승선 명부"]
	ui.render()
	await process_frame
	await process_frame
	var header=ui.content.get_node("VoyageHeader")
	assert(header.get_child(1).get_child_count()==t.crew().size())
	assert(header.get_child(2).text=="50만 베리")
	var merchant=ui.content.get_child(-1)
	var shelf=ui.content.get_child(-2)
	assert(shelf.get_child_count()==3)
	var poor=shelf.get_child(0)
	assert(poor.disabled and poor.badge.key=="교대 종")
	poor.mouse_entered.emit()
	assert("25만" in merchant.message)
	poor.mouse_exited.emit()
	var buy=shelf.get_child(2)
	buy.grab_focus()
	assert("잔액 10만" in merchant.message and t.gold==50)
	assert(not buy.disabled and t.relics.is_empty())
	buy.pressed.emit()
	assert(t.gold==10 and t.page=="map" and t.relics==["승선 명부"])
	assert(ui.content.get_node("VoyageHeader").get_child(2).text=="10만 베리")
	t.page="relics"
	ui.render()
	assert(ui.content.find_children("*","Control",true,false).any(func(node):return node.get_script()==Badge and node.key=="승선 명부"))
	ui.queue_free()
	print("PASS 37 relic icons, shop affordability, focus, purchase and collection")
	quit()
