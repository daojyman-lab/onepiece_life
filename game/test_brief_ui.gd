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
	t.advance(false)
	t.step=11
	t.items.bag=["가죽 장갑"]
	t.reserve[0]=["속공"]
	var boss=t.boss.duplicate()
	var store=Save.new()
	ui.arrive("보스")
	ui.render()
	assert(t.page=="briefing")
	press("유물 확인")
	press("결전 준비로")
	press("무기 교체")
	press("가죽 장갑")
	press("결전 준비로")
	press("덱 관리")
	press("속공")
	press("베기")
	var data={"version":1,"origin":store.fields(ui.life),"trip":store.fields(t)}
	var loaded=store.decode(bytes_to_var(var_to_bytes(data)))
	ui.life=loaded[0]
	ui.trip=loaded[1]
	ui.render()
	press("결전 준비로")
	press("항로로")
	t=ui.trip
	assert(t.page=="map" and t.step==11 and t.boss==boss)
	ui.arrive("보스")
	ui.render()
	press("결전 시작")
	assert(t.page=="fight" and not t.boons.has("preparing"))
	assert(ui.state.enemy==boss[1] and ui.state.weapon_bonus[0]==1)
	assert("속공" in ui.state.piles[0]+ui.state.hands[0])
	print("PASS briefing, loadout, reload, cancel and encounter")
	ui.queue_free()
	quit()
