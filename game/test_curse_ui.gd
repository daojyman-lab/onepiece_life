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
	ui.life.gift_options=["검은 깃펜","붉은 끈","종이 갈매기"]
	ui.life.choose_gift(0)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	assert(ui.state.energy==3)
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.road[0]=["보물"]
	t.road[1]=["전투"]
	t.road[2]=["상점"]
	t.enter("보물")
	ui.render()
	press("후유증 계약 검토")
	assert(ui.temporary_pact and ui.confirming_pact)
	press("다른 보물 보기")
	assert(not ui.temporary_pact and not t.boons.has("aftershock"))
	press("저주 계약 검토")
	press("다른 보물 보기")
	assert(t.page=="visit" and t.decks[0].size()==10)
	press("저주 계약 검토")
	press("계약 확정")
	assert(t.page=="map" and t.decks[0].size()==11)
	ui.arrive("전투")
	assert(ui.state.energy==5)
	var save=Save.new()
	var snap={"version":1,"origin":save.fields(ui.life),"trip":save.fields(t),"combat":save.fields(ui.state)}
	var restored=save.decode(bytes_to_var(var_to_bytes(snap)))
	assert(restored[2].energy==5 and "빚 독촉" in restored[1].decks[0])
	ui.state.end_turn()
	assert(ui.state.energy==3)
	ui.state.enemy=0
	t.victory(ui.state)
	t.resolve(false)
	t.enter("상점")
	var gold=t.gold
	ui.render()
	press("빚 독촉 제거")
	assert(t.gold==gold-30 and t.decks[0].size()==10 and t.fight().energy==3)
	ui.queue_free()
	print("PASS pact confirmation, cancellation, saved quill and shop removal")
	quit()
