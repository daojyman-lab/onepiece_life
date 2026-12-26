extends SceneTree
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func visit(t,node):
	t.road[t.step]=[node]
	t.enter(node)

func next_chapter(t):
	if t.chapter>1:
		t.step=t.road.size()-1
		t.enter("보스")
	var c=t.fight()
	c.enemy=0
	t.victory(c)
	t.advance(true)

func _initialize():
	seed(871)
	var l=Life.new()
	l.begin(0)
	for i in range(3): l.choose(0)
	l.stats["통솔"]=1
	l.talent=58
	var t=Voyage.new(l)
	assert(not t.has_king_trait(0))
	l.stats["통솔"]=2
	assert(t.has_king_trait(0))
	next_chapter(t)
	visit(t,"수련")
	t.learn_haki(0,"무장색")
	assert(not t.boons.has("haki") and t.page=="visit")
	t.resolve(true)
	next_chapter(t)
	visit(t,"정비")
	assert(t.haki_options(0).is_empty())
	t.service("휴식")
	if t.page=="visit" and "교대 종" in t.relics: t.service("수련")
	visit(t,"수련")
	assert(t.haki_options(0)==["무장색","견문색"])
	for owner in [-1,2,10]:
		assert(not t.has_king_trait(owner) and t.haki_options(owner).is_empty())
	t.learn_haki(0,"패왕색")
	assert(t.page=="visit")
	t.health[0]=10
	var strength=t.strength
	t.learn_haki(0,"무장색")
	t.learn_haki(0,"견문색")
	assert(t.health[0]==13 and t.strength==strength and t.page=="map")
	assert(t.boons.haki[0]==["무장색"])
	visit(t,"수련")
	t.learn_haki(0,"무장색")
	assert(t.haki_options(0)==["견문색"])
	t.learn_haki(0,"견문색")
	next_chapter(t)
	for job in [6,2]:
		visit(t,"선술집")
		t.candidates=[job]
		t.choose_recruit(job)
		t.sign_on()
	visit(t,"수련")
	assert(t.haki_options(0)==["패왕색"])
	assert("패왕색" not in t.haki_options(1))
	assert("패왕색" in t.haki_options(3))
	t.learn_haki(3,"패왕색")
	assert(t.fight().echoes.haki[3]==["패왕색"])
	visit(t,"선술집")
	t.choose_recruit(t.candidates[0])
	t.replace_member(3)
	t.sign_on()
	assert(not t.boons.haki.has(3) and t.boons.haki[0]==["무장색","견문색"])
	visit(t,"수련")
	t.learn_haki(0,"패왕색")
	visit(t,"수련")
	assert(t.haki_options(0).is_empty())
	print("PASS haki gates, independent training, combat transfer and farewell")
	quit()
