extends SceneTree
const Save=preload("res://checkpoint.gd")
var ui

func click(label):
	for b in ui.find_children("*","Button",true,false):
		if label in b.text and not b.disabled:
			b.pressed.emit()
			return
	assert(false,label)

func _initialize():
	ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(2)
	ui.life.promise(false)
	ui.depart()
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	t.advance(true)
	t.road[0]=["상점"]
	t.enter("상점")
	assert(t.stock.size()==3)
	t.stock=["교대 종","물결 동전","두꺼운 붕대"]
	t.gold=74
	t.acquire("교대 종")
	t.acquire("경비대 배지")
	assert(t.gold==74 and t.relics.is_empty())
	t.gold+=1
	ui.render()
	click("교대 종")
	assert(t.page=="map" and t.gold==0)
	click("유물    ·")
	assert(t.page=="relics")
	var original=t.relics
	t.relics=preload("res://relics.gd").CATALOG.keys()
	ui.render()
	click("다음 유물")
	assert(ui.relic_page==1)
	click("승리")
	assert(ui.relic_group=="승리" and ui.relic_page==0)
	click("전투 시작")
	click("다음 유물")
	assert(ui.relic_page==1)
	t.relics=original
	click("항로로")
	assert(ui.relic_group=="전체" and ui.relic_page==0)
	for item in ["두꺼운 붕대","물결 동전"]:
		t.road[t.step]=["보물"]
		t.enter("보물")
		assert("교대 종" not in t.stock)
		t.stock=[item]
		t.acquire(item)
		assert(item in t.relics and t.gold==0)
	t.road[t.step]=["정비"]
	t.enter("정비")
	t.health=[1,1]
	t.resolve(true)
	t.resolve(true)
	assert(t.health==[28,28] and t.serviced==["휴식"])
	var store=Save.new()
	var snapshot={"origin":store.fields(ui.life),"trip":store.fields(t),"version":1}
	t=store.decode(bytes_to_var(var_to_bytes(snapshot)))[1]
	t.clinic()
	assert(t.step==4 and t.health==t.maximum and t.serviced.is_empty())
	t.road[t.step]=["전투"]
	t.enter("전투")
	var c=t.fight()
	c.enemy=0
	t.victory(c)
	assert(t.gold==22)
	print("PASS relic shop, treasure, camp action limits, reload and battle income")
	ui.queue_free()
	quit()
