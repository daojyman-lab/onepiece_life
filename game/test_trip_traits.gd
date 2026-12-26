extends SceneTree
const Life = preload("res://childhood.gd")
const Voyage = preload("res://voyage.gd")

func trip(id):
	var l = Life.new()
	l.begin(0)
	for j in range(3): l.choose(0)
	l.gift = ""
	l.background = 0
	l.talent = id
	var t = Voyage.new(l)
	t.page = "growth"
	t.advance(true)
	t.health = [5,6]
	return t

func visit(t,node):
	t.road[t.step] = [node]
	t.enter(node)

func win(t,node):
	visit(t,node)
	var c = t.fight()
	c.enemy = 0
	t.victory(c)

func _initialize():
	seed(314)
	var t = trip(39)
	visit(t,"인연")
	t.enter("인연")
	assert(t.health == [10,11])
	t = trip(40)
	for i in range(3):
		visit(t,"선술집")
		t.choose_recruit(t.candidates[0])
		if i == 2:
			assert(t.health[1] == 6)
			t.replace_member(3)
		t.sign_on()
	assert(t.health[0] == 5 and t.health[1] == 10 and t.health[3] == t.maximum[3])
	t = trip(55)
	t.relics.append("두꺼운 붕대")
	assert(t.rest_amount() == 31)
	t = trip(58)
	visit(t,"정비")
	t.service("수련")
	assert(t.health == [8,9])
	visit(t,"수련")
	t.resolve(false)
	assert(t.health == [11,12])
	t = trip(60)
	win(t,"전투")
	assert(t.health == [7,8])
	t = trip(66)
	t.relics.append("물결 동전")
	win(t,"전투")
	assert(t.gold == 24)
	t.resolve(true)
	win(t,"강적")
	assert(t.gold == 59)
	t = trip(67)
	win(t,"강적")
	assert(t.relics.size() == 2)
	t.resolve(true)
	t.page = "growth"
	t.advance(false)
	win(t,"강적")
	assert(t.relics.size() == 3)
	print("PASS voyage talents 39 40 55 58 60 66 67")
	quit()
