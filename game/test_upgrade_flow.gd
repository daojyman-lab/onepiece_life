extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func _initialize():
	seed(720)
	var l=Life.new()
	l.begin(0)
	for i in range(3): l.choose(0)
	assert(l.choose_mentor(6))
	l.talent=58
	l.gift="훈련 목검"
	var t=Voyage.new(l)
	assert(t.decks[0][0]=="난사" and t.decks[0].count("베기+")==1)
	assert(t.decks[2].count("엄호+")==0)
	l.gift="수선 가위"
	t=Voyage.new(l)
	assert(t.decks[2].count("엄호+")==1 and t.decks[0].count("베기+")==0)
	t.train_card(0,1)
	assert(t.decks[0][1]=="베기")
	t.page="growth"
	t.advance(true)
	var strength=t.strength
	var defense=t.defense
	for card in ["베기","강타","엄호","공동 방어","예비 탄환"]:
		var owner=0 if card in ["베기","강타"] else 2
		var slot=t.decks[owner].find(card)
		t.road[t.step]=["수련"]
		t.enter("수련")
		t.health[0]=10
		var step=t.step
		var before=t.decks.duplicate(true)
		for invalid in [[-1,0],[3,0],[0,0],[0,-1],[0,100],[1,1],[2,0]]:
			t.train_card(invalid[0],invalid[1])
		assert(t.decks==before and t.health[0]==10 and t.page=="visit")
		assert([owner,slot] in t.upgrade_options())
		t.train_card(owner,slot)
		t.train_card(owner,slot)
		before[owner][slot]=card+"+"
		assert(t.decks==before and t.step==step+1 and t.page=="map")
		assert(t.health[0]==13 and t.strength==strength and t.defense==defense)
	print("PASS two upgrade gifts, five training cards, invalid slots and meditation")
	quit()
