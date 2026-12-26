extends SceneTree
const Save=preload("res://checkpoint.gd")
var ui

func press(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func restore():
	var save=Save.new()
	var data={"version":1,"origin":save.fields(ui.life),"trip":save.fields(ui.trip)}
	if ui.state: data.combat=save.fields(ui.state)
	var loaded=save.decode(bytes_to_var(var_to_bytes(data)))
	assert(loaded.size()==3)
	ui.life=loaded[0]
	ui.trip=loaded[1]
	ui.state=loaded[2]
	ui.render()

func _initialize():
	for outcome in ["win","loss","quit"]:
		ui=load("res://battle.tscn").instantiate()
		ui.checkpoint=null
		root.add_child(ui)
		for i in range(3): ui.life.choose(0)
		ui.depart()
		var t=ui.trip
		t.chapter=4
		t.page="growth"
		t.advance(true)
		t.step=11
		t.enter("보스")
		ui.state=t.fight()
		ui.state.hp[0]=9
		ui.state.enemy=0
		ui.render()
		press("전리품 확인")
		var story=t.boons.epilogue
		var original=t.health.duplicate()
		var history=t.history.duplicate()
		var gold=t.gold
		press("숨겨진 결전")
		press("도전하지 않고 돌아가기")
		assert(t.page=="ending" and not t.boons.has("trial_result"))
		press("숨겨진 결전")
		press(ui.Trials.BOSSES[0][0])
		press("도전 시작")
		restore()
		assert(ui.state.kind=="폭풍핵" and ui.state.hp==ui.trip.maximum)
		if outcome=="quit":
			press("물러나기")
			press("전투 계속")
			press("물러나기")
			press("물러나기 확정")
		else:
			if outcome=="win": ui.state.enemy=0
			else: ui.state.hp[0]=0
			ui.render()
			press("결말로 돌아가기")
		restore()
		t=ui.trip
		assert(t.health==original and t.history==history and t.gold==gold)
		assert(t.boons.epilogue==story and t.page=="ending")
		assert(t.boons.trial_result==[0,outcome=="win",1])
		assert(not ui.Trials.start(t,0))
		ui.queue_free()
	print("PASS optional trial UI, decline, reload, win, loss, abandon and ending retention")
	quit()
