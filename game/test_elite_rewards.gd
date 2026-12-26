extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
const Relics=preload("res://relics.gd")

func trip(talent,bell):
	var l=Life.new()
	l.begin(0)
	for i in range(3): l.choose(0)
	l.background=1
	l.talent=talent
	l.gift_options=["길잡이 종","붉은 끈","수선 가위"]
	l.gift="길잡이 종" if bell else "붉은 끈"
	var t=Voyage.new(l)
	var c=t.fight()
	c.enemy=0
	t.victory(c)
	t.advance(true)
	assert(t.relics.is_empty())
	return t

func win(t,node,count):
	var old=t.relics.duplicate()
	t.road[t.step]=[node]
	t.enter(node)
	var c=t.fight()
	c.enemy=0
	t.victory(c)
	assert(t.page=="reward")
	assert(t.relics.size()==old.size()+count)
	assert(t.boons.get("loot",[])==t.relics.slice(old.size()))
	for name in t.relics:
		assert(name in Relics.CATALOG and t.relics.count(name)==1)
	var granted=t.relics.duplicate()
	t.victory(c)
	assert(t.relics==granted)

func reload_reward(t):
	var path="res://.test-elite-%s-%s-" % [OS.get_process_id(),Time.get_ticks_usec()]
	var store=Save.new(path)
	var ok=store.save(t.life,t,null)
	var restored=Save.new(path).resume()
	var result=DirAccess.remove_absolute(ProjectSettings.globalize_path(store.slot(1)))
	assert(ok and result==OK and restored.size()==3)
	assert(restored[1].page=="reward" and restored[1].relics==t.relics)
	assert(restored[1].boons.loot==t.boons.loot)
	return restored[1]

func skip(t):
	var owned=t.relics.duplicate()
	t.resolve(false)
	assert(t.page=="map" and t.relics==owned and not t.boons.has("loot"))

func _initialize():
	seed(8107)
	for talent in [0,67]:
		for bell in [false,true]:
			var t=trip(talent,bell)
			win(t,"전투",0)
			skip(t)
			win(t,"강적",1+int(talent==67)+int(bell))
			t=reload_reward(t)
			skip(t)
			win(t,"강적",1)
			skip(t)
			win(t,"전투",0)
			skip(t)
	var exhausted=trip(67,true)
	for name in Relics.CATALOG.keys().slice(1): Relics.grant(exhausted,name)
	win(exhausted,"강적",1)
	skip(exhausted)
	win(exhausted,"강적",0)
	skip(exhausted)
	assert(exhausted.relics.size()==Relics.CATALOG.size())
	print("PASS elite loot, talent and bell stacking, skip, reload, normal fights and exhaustion")
	quit()
