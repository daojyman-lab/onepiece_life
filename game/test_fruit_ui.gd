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
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	for node in ["수련","보물","수련"]:
		t.road[t.step]=[node]
		t.enter(node)
		if node=="보물":
			t.boons.fruit_offer="tide"
			t.boons.fruit_known.tide=false
			var store=Save.new()
			var loaded=store.decode(bytes_to_var(var_to_bytes({"version":1,"origin":store.fields(ui.life),"trip":store.fields(t)})))
			ui.life=loaded[0]
			t=loaded[1]
			ui.trip=t
			ui.render()
			press("정체불명의 열매")
			for item in ui.find_children("*","Control",true,false):
				if item is Button or item is Label:
					assert("밀물" not in item.text and "젖음" not in item.text)
			press("검사")
			press("검사에게 먹이기")
			assert(ui.find_children("*","Label",true,false).any(func(b): return "밀물" in b.text))
			press("항로로")
		else:
			if t.step>0: t.life.talent=92
			ui.render()
			press("개인 특훈")
			press("검사")
			if t.step>0:
				var prediction=preload("res://awakening.gd").preview(t,1)
				assert(ui.content.get_children().any(func(b): return b is Label and "잠재력" in b.text and prediction.upgraded in b.text))
			press("기초 단련" if t.step==0 else "매 턴 시작 시 방어")
		assert(t.page=="map")
	t.road[t.step]=["전투"]
	ui.arrive("전투")
	assert(ui.state.block[1]==5+2*int(ui.state.actor==1) and ui.state.fruit_of(1)=="tide")
	ui.state.end_turn()
	assert(ui.state.block[1]==2+2*int(ui.state.actor==1))
	ui.queue_free()
	print("PASS hidden fruit, reload, reveal, training and combined defense")
	quit()
