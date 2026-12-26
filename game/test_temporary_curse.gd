extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")

func visit(t,node):
	assert(t.page=="map")
	t.road[t.step]=[node]
	t.enter(node)
	assert(t.port==node)

func restore(t):
	var store=Save.new()
	var snap={"version":1,"origin":store.fields(t.life),"trip":store.fields(t)}
	if t.boons.has("aftershock"):
		for count in [0,4,"3"]:
			var broken=snap.duplicate(true)
			broken.trip.boons.aftershock=count
			assert(store.decode(broken).is_empty())
	var loaded=store.decode(bytes_to_var(var_to_bytes(snap)))
	assert(loaded.size()==3)
	return loaded[1]

func check(chapter:int):
	var life=Life.new()
	for i in range(3): life.choose(i)
	life.choose_mentor(6)
	life.choose_friend(1)
	life.promise(false)
	var t=Voyage.new(life)
	assert(not t.can_take_aftershock())
	for n in range(2,chapter+1):
		t.page="growth"
		t.advance(true)
	assert(t.chapter==chapter and not t.can_take_aftershock())
	visit(t,"보물")
	var gold=t.gold
	assert(t.can_take_aftershock())
	t.take_aftershock()
	t.take_aftershock()
	assert(t.page=="map" and t.gold==gold+40 and t.boons.aftershock==3)
	assert(t.decks[0].count("후유증")==1)
	t=restore(t)
	assert(t.boons.aftershock==3 and t.decks[0].count("후유증")==1 and t.gold==gold+40)
	visit(t,"상점")
	assert(not t.shop_locked() and not t.can_take_aftershock())
	t.remove_curse("후유증")
	assert(t.page=="visit" and t.gold==gold+40 and "후유증" in t.decks[0])
	t.resolve(false)
	visit(t,"보물")
	assert(not t.can_take_aftershock())
	t.finish_port()
	for left in [2,1,0]:
		visit(t,"전투")
		var c=t.fight()
		t.victory(c)
		assert(t.page=="fight" and t.boons.aftershock==left+1)
		c.enemy=0
		t.victory(c)
		t.victory(c)
		assert(t.page=="reward")
		if left>0:
			assert(t.boons.aftershock==left and t.decks[0].count("후유증")==1)
		else:
			assert(not t.boons.has("aftershock") and "후유증" not in t.decks[0])
		t.finish_port()
	t=restore(t)
	visit(t,"보물")
	gold=t.gold
	assert(not t.can_take_aftershock())
	t.take_aftershock()
	assert(t.page=="visit" and t.gold==gold and "후유증" not in t.decks[0])

func _initialize():
	seed(734)
	for chapter in range(2,6): check(chapter)
	print("PASS aftershock pact, save, shop protection, expiry and once per voyage")
	quit()
