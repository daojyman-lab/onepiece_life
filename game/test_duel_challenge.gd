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

func challenge(last_turn:int,win:bool,grade:String):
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
	for i in range(t.crew().size()-1):
		Years.welcome(t)
	t=restore(t)[1]
	assert(t.boons.return_index==t.crew().size()-1)
	Years.welcome(t,true)
	assert(t.page=="fight" and t.port=="재회전" and t.foe[1]==180)
	var c=t.fight()
	assert(c.kind=="재회전" and c.enemy==180)
	c.turn=2
	c.enemy=119
	c.hp[0]-=3
	var hp=c.hp.duplicate()
	var saved=restore(t,c)
	t=saved[1]
	c=saved[2]
	assert(t.foe[1]==180 and c.kind=="재회전")
	assert(c.turn==2 and c.enemy==119 and c.hp==hp)
	Years.finish_duel(t,c)
	assert(t.page=="fight" and resources(t)==before)
	c.turn=last_turn
	if win: c.enemy=0
	else: c.hp[0]=0
	assert(c.finished() and Years.grade(c)==grade)
	Years.finish_duel(t,c)
	assert(t.page=="map" and t.chapter==4 and t.step==0 and resources(t)==before)
	t=restore(t)[1]
	assert(t.page=="map" and t.step==0 and resources(t)==before)

func _initialize():
	seed(124)
	challenge(3,true,"목표 달성")
	challenge(4,true,"목표 달성")
	challenge(5,true,"완주")
	challenge(4,false,"훈련 종료")
	print("PASS reunion challenge grades, checkpoint and resource preservation")
	quit()
