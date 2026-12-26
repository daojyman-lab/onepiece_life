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
	ui.life.choose_mentor(6)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	for name in ["베기","강타","엄호","공동 방어","예비 탄환"]:
		t.road[t.step]=["수련"]
		t.enter("수련")
		ui.render()
		var before=t.decks.duplicate(true)
		press("카드 한 장 강화")
		press("수련 선택으로")
		assert(t.decks==before and t.page=="visit")
		press("카드 한 장 강화")
		press(name)
		assert(t.page=="map" and t.decks[0][0]=="난사")
		var k=0 if name in ["베기","강타"] else 2
		assert(t.decks[k].count(name+"+")==1)
	var save=Save.new()
	var restored=save.decode({"version":1,"origin":save.fields(ui.life),"trip":save.fields(t)})
	assert(restored[1].decks==t.decks)
	ui.life.card_level=5
	t.chapter=5
	var skills=preload("res://role_skills.gd")
	for owner in [0,1,2]:
		var cards=skills.eligible(owner,t.roles,5,5)
		t.decks[owner]=[t.decks[owner][0]]+cards
	t.road[t.step]=["수련"]
	t.enter("수련")
	ui.render()
	press("카드 한 장 강화")
	press("다음 카드")
	press("이전 카드")
	press("수련 선택으로")
	press("카드 한 장 강화")
	assert(ui.training_page==0)
	var name=skills.eligible(1,t.roles,5,5)[5]
	var pages=ceili(t.upgrade_options().size()/6.0)
	for page in range(pages):
		if ui.content.find_children("*","Button",true,false).any(func(b): return name in b.text):
			break
		press("다음 카드")
	assert(ui.training_page>0)
	press(name)
	assert(t.decks[1][6]==name+"+" and t.page=="map")
	ui.queue_free()
	print("PASS training UI, five upgrades, cancellation and reload")
	quit()
