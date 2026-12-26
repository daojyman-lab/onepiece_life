extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func _initialize():
	for id in range(4):
		var life=Life.new()
		for i in range(3): life.choose(i)
		life.choose_mentor(6)
		life.choose_friend(id)
		life.promise(true)
		var t=Voyage.new(life)
		assert(t.decks[1]==Combat.ROLE_DECK[id])
		assert(t.decks[1].size()==8)
		var c=t.fight()
		assert(c.max_hp==t.maximum)
		assert(c.boss==id)
		c.enemy=0
		t.victory(c)
		t.advance(true)
		t.enter("전투")
		c=t.fight()
		assert(c.max_hp==t.maximum)
		var save=Save.new()
		var snapshot={"version":1,"origin":save.fields(life),"trip":save.fields(t),"combat":save.fields(c)}
		var loaded=save.decode(snapshot)
		assert(loaded[0].friend_id==id and loaded[1].decks[1]==t.decks[1])
		c.enemy=0
		t.victory(c)
		for offer in t.offers:
			if offer[0]==1: assert(offer[1] in Combat.ROLE_POOL[id] or offer[1] in Combat.Signatures.Skills.eligible(1,t.roles,life.card_level,t.chapter))
		t.resolve(false)
		t.road[t.step]=["정비"]
		t.enter("정비")
		t.health=[1,0]
		t.clinic()
		if id==2:
			assert(t.health==t.maximum and t.page=="map")
			t.clinic()
			assert(t.step==2)
		else:
			assert(t.health==[1,0] and t.page=="visit")
	print("PASS companion decks, chapter scaling, rewards, restore and clinic")
	quit()
