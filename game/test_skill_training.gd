extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")
const Skills=preload("res://role_skills.gd")

func snapshot(store,t):
	return {"version":Save.VERSION,"origin":store.fields(t.life),"trip":store.fields(t)}

func _initialize():
	seed(480)
	var store=Save.new()
	assert(Skills.ROWS.size()==217)
	for id in range(Skills.ROWS.size()):
		var role=Skills.job_of(id)
		var owner=0 if role==7 else (2 if role==8 else 1)
		var name:String=Skills.ROWS[id][0]
		var upgraded=name+"+"
		var level=Skills.level_of(id)
		var chapter=Skills.chapter_of(id)
		var life=Life.new()
		for i in range(3): life.choose(i)
		life.card_level=level
		var t=Voyage.new(life)
		t.chapter=chapter-1
		t.page="growth"
		t.advance(true)
		if owner==1:
			t.roles[1]=role
			t.decks[1]=Combat.ROLE_DECK[role].duplicate()
		assert(name in Skills.eligible(owner,t.roles,level,chapter),name)
		assert(upgraded not in Skills.eligible(owner,t.roles,5,5),name)
		t.enter("전투")
		var c=t.fight()
		c.enemy=0
		# Leave only the two versions available to the reward generator.
		t.reserve[owner]=Combat.CARDS.keys().filter(func(key): return key!=name and key!=upgraded)
		t.victory(c)
		t.reserve[owner]=[]
		t.selected=t.offers.find([owner,name])
		assert(t.selected>=0 and [owner,upgraded] not in t.offers,name)
		var forged=bytes_to_var(var_to_bytes(snapshot(store,t)))
		forged.trip.offers[t.selected][1]=upgraded
		assert(store.decode(forged).is_empty(),"Direct upgrade reward: "+name)
		t.equip(2)
		assert(t.page=="map" and t.decks[owner][2]==name,name)
		t.train_card(owner,2)
		assert(t.decks[owner][2]==name)
		t.road[t.step]=["수련"]
		t.enter("수련")
		assert([owner,2] in t.upgrade_options(),name)
		var reserve=t.reserve.duplicate(true)
		t.train_card(owner,2)
		assert(t.page=="map" and t.decks[owner][2]==upgraded and t.reserve==reserve,name)
		assert(upgraded in Combat.CARDS and Combat.category_of(name)==Combat.category_of(upgraded))
		var snap=snapshot(store,t)
		var restored=store.decode(bytes_to_var(var_to_bytes(snap)))
		assert(restored.size()==3 and restored[1].decks[owner][2]==upgraded,name)
		for field in ["owner","level","chapter"]:
			forged=bytes_to_var(var_to_bytes(snap))
			match field:
				"owner":
					var wrong=0 if owner!=0 else 2
					forged.trip.decks[wrong][2]=upgraded
					forged.trip.decks[owner][2]=name
				"level": forged.origin.card_level=level-1
				"chapter": forged.trip.chapter=chapter-1
			assert(store.decode(forged).is_empty(),field+" validation: "+name)
		t.road[t.step]=["수련"]
		t.enter("수련")
		assert([owner,2] not in t.upgrade_options(),name)
		t.train_card(owner,2)
		assert(t.page=="visit" and t.decks[owner][2]==upgraded)
		t.resolve(true)
		t.road[t.step]=["전투"]
		t.enter("전투")
		c=t.fight()
		c.enemy=0
		t.reserve[owner]=Combat.CARDS.keys().filter(func(key): return key!=name and key!=upgraded)
		t.victory(c)
		assert([owner,name] not in t.offers and [owner,upgraded] not in t.offers,name)
	print("PASS 217 trained role skills, owner and progression gates, single upgrade, restore and reward exclusions")
	quit()
