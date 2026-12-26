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
	call_deferred("verify")

func verify():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for n in range(3): ui.life.choose(0)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.enter("전투")
	ui.state=t.fight()
	ui.state.enemy=0
	t.victory(ui.state)
	t.resolve(false)
	ui.inventory(2)
	t.reserve[2]=["물통","연막","붕대","작전 지시","쇠약 가루","독병","집중 포화"]
	ui.render()
	var snapshot=var_to_bytes(t.decks)
	press("조합 확률")
	assert(ui.pair_panel.actor==0)
	press(t.decks[0][0])
	press(t.decks[2][0])
	assert(ui.pair_panel.selected.size()==2)
	assert(ui.content.get_children().any(func(n):return n is Label and "동시에 뽑을 확률" in n.text))
	press(t.decks[2][1])
	assert(ui.pair_panel.selected.size()==3)
	var expected_chance=preload("res://draw_odds.gd").trio(t.decks[0],t.decks[2],ui.pair_panel.selected)
	assert(ui.content.get_children().any(func(n):return n is Label and ("동시에 뽑을 확률 %.2f%%"%(expected_chance*100)) in n.text))
	press("선택 초기화")
	assert(ui.pair_panel.selected.is_empty())
	press(ui.owner_name(1))
	assert(ui.pair_panel.actor==1 and ui.pair_panel.selected.is_empty())
	press("덱 관리로")
	assert(ui.pair_panel==null and t.inventory_owner==2 and snapshot==var_to_bytes(t.decks))
	press("다음 카드")
	press("집중 포화")
	assert(t.bag_slot==6)
	var before=t.decks[2].duplicate()
	var expected=t.exchange_preview(0)
	var chart=ui.content.find_children("*","Control",true,false).filter(func(n):return n.get_script()==preload("res://deck_curve.gd")).front()
	var tile=ui.content.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(before[0]+"    ·")).front()
	tile.focus_entered.emit()
	assert(chart.cards==expected and t.decks[2]==before and chart.cards!=before)
	assert(ui.content.get_children().any(func(n):return n is Label and "기본 2장 중 1장 이상" in n.text))
	tile.focus_exited.emit()
	assert(chart.cards==before)
	press("취소")
	assert(ui.reserve_page==1 and t.bag_slot==-1 and t.decks[2]==before)
	press("집중 포화")
	press(before[0]+"    ·")
	assert(t.decks[2]==expected and t.reserve[2][6]==before[0])
	ui.inventory(1)
	assert(ui.reserve_page==0)
	print("PASS deck management preview, focus reset, cancel, paging and actual swap")
	quit()
