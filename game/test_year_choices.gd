extends SceneTree

const Years=preload("res://year_flow.gd")
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func trip(gold:int):
	var life=Life.new()
	for i in range(3): life.choose(i)
	life.choose_mentor(6)
	life.choose_friend(1)
	life.promise(false)
	life.stats["통솔"]=0
	life.talent=0
	life.background=1
	life.gift=""
	var t=Voyage.new(life)
	for chapter in [2,3]:
		t.page="growth"
		t.advance(true)
	t.page="growth"
	t.gold=gold
	Years.begin(t,true)
	return t

func choose(t,site:int,key:String):
	var y=t.boons.year
	var index=y.index
	var owner=t.crew()[index]
	var gold=t.gold
	Years.select_site(t,site)
	var choices=Years.Training.options(t,owner,site)
	var slot=choices.find_custom(func(row): return row[0]==key)
	assert(slot>=0,key)
	if slot==2:
		Years.choose(t,slot)
		assert(y.index==index and not y.paid)
		Years.invest(t)
		assert(y.paid and t.gold==gold-Years.FEE)
		Years.invest(t)
		Years.select_site(t,3-site)
		Years.invest(t)
		Years.select_site(t,site)
		assert(t.gold==gold-Years.FEE and y.paid)
	Years.choose(t,slot)
	assert(y.index==index+1 and y.site==0 and not y.paid)
	assert(t.gold==gold-(Years.FEE if slot==2 else 0))
	assert(Years.valid(t))

func _initialize():
	seed(271)
	var t=trip(0)
	Years.select_site(t,1)
	Years.invest(t)
	assert(not t.boons.year.paid)
	var cap=t.maximum[0]
	choose(t,1,"hp")
	assert(t.maximum[0]==cap+3 and t.health[0]==cap+3)
	choose(t,2,"guard")
	assert(t.boons.year_guard==[1] and t.gold==0)
	Years.reunite(t)
	for k in t.crew(): Years.welcome(t)
	var c=t.fight()
	assert(c.block[1]>=3)
	c.enemy=0
	Years.finish_duel(t,c)
	for i in range(3):
		t.road[t.step]=["선술집"]
		t.enter("선술집")
		t.choose_recruit(t.candidates.front())
		if i==2:
			assert(t.crew().size()==t.capacity()+1 and t.boons.year_guard==[1])
			t.replace_member(1)
		t.sign_on()
	assert(t.roles[1]!=1 and t.boons.year_guard.is_empty() and Years.valid(t))

	t=trip(4*Years.FEE)
	t.boons.fruits={0:"ember",1:"shell"}
	choose(t,1,"fruit:power")
	choose(t,2,"fruit:guard")
	assert(t.boons.fruit_paths=={0:"power",1:"guard"} and t.gold==2*Years.FEE)
	Years.invest(t)
	assert(t.gold==2*Years.FEE)

	t=trip(Years.FEE)
	choose(t,1,"haki:무장색")
	choose(t,2,"haki:견문색")
	assert(t.boons.haki=={0:["무장색"],1:["견문색"]} and t.gold==0)

	t=trip(3)
	choose(t,2,"guard")
	cap=t.maximum[1]
	t.reserve[1]=["속공","베기","강타","버티기"]
	assert(t.full_deck(1))
	choose(t,1,"reserve")
	assert(t.maximum[1]==cap+2 and t.health[1]==cap+2)
	assert(t.boons.year.income==10 and t.gold==3)
	Years.reunite(t)
	Years.reunite(t)
	assert(t.gold==13 and t.boons.return_index==0)
	for role in range(7):
		t=trip(0)
		choose(t,1,"hp")
		t.roles[1]=role
		t.decks[1]=Voyage.Combat.ROLE_DECK[role].duplicate()
		var before=t.decks[1].duplicate()
		var key=Years.Training.options(t,1,1)[1][0]
		assert(key.begins_with("skill:"))
		choose(t,1,key)
		assert(t.decks[1].size()==8 and t.decks[1][0]==before[0] and t.reserve[1]==[before.back()])
		assert(t.decks[1].back()==key.get_slice(":",2))
	t=trip(0)
	Years.select_site(t,1)
	Years.choose(t,0,true)
	assert(t.boons.year.index==0)
	Years.choose(t,0)
	Years.select_site(t,1)
	var deck=t.decks[1].duplicate()
	var skill=Years.Training.options(t,1,1)[1][0].get_slice(":",2)
	Years.choose(t,1,true)
	assert(t.decks[1]==deck and t.reserve[1]==[skill])
	print("PASS free and paid training, fruit paths, haki, delayed income and farewell cleanup")
	quit()
