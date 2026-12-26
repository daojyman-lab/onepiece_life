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
	ui.options.tips=true
	ui.state.echoes.turn_damage={1:30}
	ui.state.echoes.turn_cards={1:["빈틈 만들기","강타"]}
	ui.state.enemy=0
	t.victory(ui.state)
	t.offers=[[0,"속공"],[1,"받아넘기기"],[2,"물통"],[0,"각오"],[2,"빈틈 만들기"],[2,"비상식량"]]
	t.health=t.maximum.duplicate()
	t.health[0]-=2
	t.health[1]-=9
	ui.render()
	assert(ui.content.get_children().any(func(n): return n is Label and "카드 피해 평균 30.0" in n.text and "30 이상 100.0%" in n.text and "빈틈 만들기 → 강타" in n.tooltip_text))
	var tiles=ui.content.find_children("*","Button",true,false)
	assert(tiles.size()==7 and "합계 +7" in tiles.back().text)
	assert(tiles.back().icon!=null)
	for symbol in preload("res://reward_icon.gd").SYMBOLS.values():
		assert(preload("res://pixel_assets.gd").texture("icons/"+symbol)!=null)
	for i in range(6):
		assert(tiles[i].get_child(0).category==ui.Combat.category_of(t.offers[i][1]))
	var before=t.decks.duplicate(true)
	tiles[0].pressed.emit()
	var targets=ui.content.find_children("*","Button",true,false)
	for i in range(before[0].size()):
		if targets[i].disabled: continue
		targets[i].focus_entered.emit()
		var prefix=before[0][i]+" → 속공"
		assert(ui.content.get_children().any(func(n):return n is Label and n.text.begins_with(prefix)))
	press("취소")
	assert(t.selected==-1 and t.decks==before)
	ui.options.tips=true
	t.decks[1][1]="턱밑 두 번 치기"
	t.decks[2][0]="연막"
	t.offers[1]=[1,"회전 뒤꿈치차기"]
	ui.render()
	press("회전 뒤꿈치차기")
	targets=ui.content.find_children("*","Button",true,false)
	for i in [1,2]:
		assert(not targets[i].disabled)
		targets[i].focus_entered.emit()
		assert(ui.content.get_children().any(func(n):return n is Label and "공용 연막" in n.text and ("턱밑 두 번 치기 (조건부)" in n.text)==(i==2)))
	press("취소")
	press("건너뛰기")
	assert(t.health[0]==t.maximum[0] and t.health[1]==t.maximum[1]-4 and t.page=="map")
	print("PASS six reward tiles, focus comparison, cancel and capped skip")
	quit()
