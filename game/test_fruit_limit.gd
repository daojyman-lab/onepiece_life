extends SceneTree
var ui

func button(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text: return b
	return null

func press(label):
	var b=button(label)
	assert(b and not b.disabled,label)
	b.pressed.emit()

func shown(label):
	return ui.find_children("*","Label",true,false).any(func(b): return label in b.text)

func _initialize():
	seed(684)
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.road[t.step]=["상점"]
	t.enter("상점")
	t.boons.fruit_offer="tide"
	t.boons.fruit_known={"tide":false}
	t.reserve[0]=["심해의 낙인","밀물 강타","방패 돌진","각오","연격"]
	var old=t.reserve[0].duplicate()
	var moved=t.decks[0][t.fruit_slot(0)]
	var price=t.fruit_price()
	t.gold=price
	ui.render()
	press("먹을 사람 선택")
	assert(shown("정체불명") and not shown("밀물 열매"))
	assert(button("1. 심해의 낙인").disabled and button("2. 밀물 강타").disabled)
	assert(not button("선장에게 먹이기"))
	press("3. 방패 돌진")
	assert(shown("영구 삭제") and not shown("밀물 열매"))
	press("삭제 선택 취소")
	assert(t.gold==price and t.reserve[0]==old and not button("삭제 확정"))
	press("4. 각오")
	press("검사")
	assert(ui.fruit_menu.forget==-1 and t.reserve[0]==old)
	press("선장")
	press("3. 방패 돌진")
	press("다른 보상 보기")
	assert(t.page=="visit" and t.gold==price and t.reserve[0]==old)
	press("먹을 사람 선택")
	assert(not button("삭제 확정"))
	t.gold=price-1
	press("3. 방패 돌진")
	assert(button("삭제 확정").disabled)
	t.gold=price
	ui.render()
	press("삭제 확정")
	assert(t.page=="map" and t.gold==0 and t.boons.fruits[0]=="tide")
	assert(t.reserve[0].size()==5 and "방패 돌진" not in t.reserve[0] and t.reserve[0].back()==moved)
	assert(shown("보관함에서 삭제    방패 돌진") and shown("밀물 열매") and shown("보관함으로 이동    "+moved))
	press("항로로")
	ui.queue_free()
	print("PASS full fruit reserve, protected cards, cancel, recipient changes, price and reveal")
	quit()
