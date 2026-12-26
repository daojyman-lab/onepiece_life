extends SceneTree
const Years=preload("res://year_flow.gd")
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")

func restore(t,c=null):
	var store=Save.new()
	var snap={"version":1,"origin":store.fields(t.life),"trip":store.fields(t)}
	if c!=null: snap.combat=store.fields(c)
	var loaded=store.decode(bytes_to_var(var_to_bytes(snap)))
	assert(loaded.size()==3)
	assert(loaded[1].page==t.page and loaded[1].step==t.step)
	return loaded

func resources(t):
	return var_to_bytes([t.health,t.maximum,t.gold,t.items,t.relics,t.decks,t.reserve])

func check_duel(win:bool):
	var life=Life.new()
	for i in range(3): life.choose(i)
	life.choose_mentor(6)
	life.choose_friend(1)
	life.promise(false)
	var t=Voyage.new(life)
	for chapter in [2,3]:
		t.page="growth"
		t.advance(true)
	t.page="growth"
	t.gold=47
	Years.begin(t,true)
	for k in t.crew():
		Years.select_site(t,1 if k==0 else 2)
		Years.choose(t,0)
	assert(t.boons.year.index==t.crew().size())
	Years.reunite(t)
	assert(t.boons.return_index==0)
	var before=resources(t)
	for i in range(t.crew().size()):
		t=restore(t)[1]
		assert(t.boons.return_index==i)
		Years.welcome(t)
	assert(t.page=="fight" and t.port=="재회전" and t.step==0)
	assert(resources(t)==before)
	t.boons.plays={"베기":2}
	var c=t.fight()
	assert(not c.finished())
	assert(c.base_plan()==[0,1,8])
	assert(not c.echoes.has("plays"))
	c.hands[2]=["엄호"]
	c.play(2,0)
	assert(c.echoes.plays=={"엄호":1} and t.boons.plays=={"베기":2})
	c.enemy-=1
	c.hp[0]-=2
	var saved=restore(t,c)
	var expected_hp=c.hp.duplicate()
	var expected_enemy=c.enemy
	t=saved[1]
	c=saved[2]
	assert(c.hp==expected_hp and c.enemy==expected_enemy and t.port=="재회전")
	var store=Save.new()
	var pending=var_to_bytes([store.fields(t),store.fields(c)])
	Years.finish_duel(t,c)
	assert(pending==var_to_bytes([store.fields(t),store.fields(c)]))
	if win: c.enemy=0
	else: c.hp[0]=0
	assert(c.finished())
	Years.finish_duel(t,c)
	assert(t.page=="map" and t.chapter==4 and t.step==0)
	assert(resources(t)==before)
	t=restore(t)[1]
	assert(t.page=="map" and t.step==0 and resources(t)==before)

func _initialize():
	seed(124)
	var lines=preload("res://reunion_line.gd")
	for id in range(100):
		var sample={"roles":[-1,Voyage.Profiles.role(id)],"boons":{"profiles":{1:id},"conversations":{id:true}}}
		var first=lines.dialogue(sample,1)
		sample.boons.conversations[id]=false
		assert(first!=lines.dialogue(sample,1))
	check_duel(true)
	check_duel(false)
	print("PASS reunion welcomes, mid-duel save, premature finish guard and both safe returns")
	quit()
