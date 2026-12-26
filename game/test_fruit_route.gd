extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func visit(t,node):
	t.road[t.step]=[node]
	t.enter(node)

func _initialize():
	var ids=["ember","shell","lynx","mist","tide","frost","hawk","resin","eel","echo"]
	assert(Voyage.FRUIT_IDS.size()==ids.size())
	for id in ids: assert(id in Voyage.FRUIT_IDS)
	seed(151)
	var l=Life.new()
	l.begin(0)
	for i in range(3): l.choose(0)
	l.background=0
	l.gift_options=["붉은 끈","봉인된 금고","종이 갈매기"]
	l.gift="붉은 끈"
	l.talent=58
	var t=Voyage.new(l)
	t.page="growth"
	t.advance(true)
	seed(781)
	var next=randi()
	seed(781)
	var hits=0
	var seen={}
	for i in range(1024):
		t.step=i
		t.boons={}
		t.roll_fruit()
		if t.boons.has("fruit_offer"):
			hits+=1
			seen[t.boons.fruit_offer]=true
			var initial=t.boons.duplicate(true)
			t.boons={}
			t.roll_fruit()
			assert(initial==t.boons)
	assert(hits in range(180,340) and seen.size()==ids.size() and randi()==next)
	t.boons={}
	for i in range(128):
		t.step=i
		t.boons.erase("fruit_offer")
		t.roll_fruit()
	assert(t.boons.fruit_seen.size()==ids.size() and not t.boons.has("fruit_offer"))
	var known=t.boons.fruit_known.duplicate()
	assert(known.ember and known.shell)
	for id in ids:
		assert(t.boons.fruit_seen.count(id)==1 and id in seen and known[id] is bool)
	var legacy=Voyage.new(l)
	legacy.boons.fruit_known={"ember":true,"shell":true,"lynx":false,"mist":true,"tide":false}
	legacy.roll_fruit()
	assert(legacy.boons.fruit_known.size()==10)
	assert(legacy.boons.fruit_known.mist and not legacy.boons.fruit_known.lynx and not legacy.boons.fruit_known.tide)
	t.step=0
	visit(t,"수련")
	t.health[0]=10
	t.train_mundane(1)
	assert(t.health[0]==13 and t.boons.discipline==[1])
	visit(t,"수련")
	t.train_mundane(1)
	t.train_fruit(1,"power")
	assert(t.page=="visit")
	t.resolve(true)
	visit(t,"보물")
	for id in Voyage.FRUIT_IDS:
		t.boons.fruit_offer=id
		assert(t.fruit_visible()==known[id])
	t.boons.fruit_offer="ember"
	t.eat_fruit(2)
	assert(t.page=="visit" and t.fruit_visible())
	t.eat_fruit(1)
	assert(t.boons.fruits[1]=="ember" and not t.boons.has("fruit_offer"))
	visit(t,"보물")
	t.boons.fruit_offer="shell"
	t.eat_fruit(1)
	assert(t.page=="visit")
	t.resolve(false)
	assert(not t.boons.has("fruit_offer"))
	visit(t,"수련")
	t.train_fruit(1,"invalid")
	t.train_fruit(1,"guard")
	assert(t.boons.fruit_paths[1]=="guard" and t.boons.discipline==[1])
	visit(t,"수련")
	t.train_fruit(1,"power")
	assert(t.page=="visit" and t.boons.fruit_paths[1]=="guard")
	t.resolve(true)
	for i in range(3):
		visit(t,"선술집")
		t.choose_recruit(t.candidates[0])
		if i==2: t.replace_member(1)
		t.sign_on()
	assert(t.boons.fruits.is_empty() and t.boons.fruit_paths.is_empty())
	assert(t.boons.discipline.is_empty() and t.boons.fruit_known==known)
	print("PASS fruit offers ",hits,"/1024, visibility, training, farewell, independent RNG")
	quit()
