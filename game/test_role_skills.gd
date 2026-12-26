extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")
const Skills=preload("res://role_skills.gd")
const Combat=preload("res://combat.gd")
func _initialize():
	seed(247)
	var save=Save.new()
	assert(Skills.ids.size()==217)
	for job in range(9):
		var owner=0 if job==7 else (2 if job==8 else 1)
		var roles=[-1,job]
		for chapter in range(1,6):
			var pool=Skills.eligible(owner,roles,chapter,chapter)
			assert(pool.size()==[0,2,10,17,24][chapter-1]+int(job==8 and chapter==5),str([job,chapter,pool]))
	for id in range(Skills.ROWS.size()):
		var job=Skills.job_of(id)
		var owner=0 if job==7 else (2 if job==8 else 1)
		var key:String=Skills.ROWS[id][0]
		var life=Life.new()
		for i in range(3): life.choose(i)
		life.card_level=Skills.level_of(id)
		var t=Voyage.new(life)
		t.chapter=Skills.chapter_of(id)-1
		t.page="growth"
		t.advance(true)
		if owner==1:
			t.roles[1]=job
			t.decks[1]=Combat.ROLE_DECK[job].duplicate()
		assert(Skills.NAMES[job] in Skills.clue(key))
		assert(key not in Skills.eligible(owner,t.roles,life.card_level-1,t.chapter))
		assert(key not in Skills.eligible(owner,t.roles,life.card_level,t.chapter-1))
		t.enter("전투")
		var c=t.fight()
		c.enemy=0
		t.reserve[owner]=Combat.CARDS.keys().filter(func(card): return card.trim_suffix("+")!=key)
		t.victory(c)
		t.reserve[owner]=[]
		t.selected=t.offers.find([owner,key])
		assert(t.selected>=0,key)
		var snap={"version":1,"origin":save.fields(life),"trip":save.fields(t)}
		assert(save.decode(snap).size()==3,key)
		var forged=bytes_to_var(var_to_bytes(snap))
		forged.trip.offers[t.selected][0]=2 if owner!=2 else 0
		assert(save.decode(forged).is_empty())
		t.equip(2)
		assert(t.decks[owner][2]==key and t.page=="map")
		snap.trip=save.fields(t)
		assert(save.decode(snap).size()==3,key)
		snap.origin.card_level-=1
		assert(save.decode(snap).is_empty())
	print("PASS 217 role rewards, chapter and level gates, owner validation, equip and restore")
	quit()
