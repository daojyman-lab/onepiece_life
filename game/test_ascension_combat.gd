extends SceneTree
const Combat=preload("res://combat.gd")

func fight(chapter,kind,tier,turn):
	var c=Combat.new()
	c.chapter=chapter
	c.kind=kind
	c.turn=turn
	c.echoes.ascension=tier
	c.echoes.boss_resist=kind not in ["전투","강적"]
	c.hp=[100,100]
	return c

func verify(c,expected):
	var before=c.hp.duplicate()
	var flags=c.echoes.duplicate(true)
	assert(c.plan()==expected,"%s %s vs %s" % [c.kind,c.plan(),expected])
	c.intent_detail()
	assert(c.plan()==expected and c.echoes==flags)
	for k in [0,1]:
		if expected[0] in [2,k]: before[k]-=expected[1]*expected[2]
	c.end_turn()
	assert(c.hp==before)

func _initialize():
	verify(fight(2,"전투",1,1),[0,1,4])
	verify(fight(2,"전투",2,1),[0,1,5])
	verify(fight(3,"연격",2,2),[1,3,5])
	verify(fight(3,"연격",3,2),[1,3,6])
	verify(fight(3,"연격",5,3),[0,1,15])
	verify(fight(3,"연격",6,3),[0,1,17])
	var c=fight(1,"출항",9,4)
	c.boss=0
	verify(c,[0,1,5])
	c=fight(1,"출항",6,3)
	c.boss=2
	verify(c,[0,0,0])
	c=fight(2,"강적",7,1)
	c.end_turn()
	assert(c.armor==0)
	c=fight(2,"강적",8,1)
	assert("적 방어 4" in c.intent_detail())
	verify(c,[0,1,5])
	assert(c.armor==4)
	c.echoes.haki={0:["패왕색"]}
	verify(c,[1,1,3])
	assert(c.armor==2)
	c.echoes.frozen=1
	verify(c,[0,0,0])
	assert(c.armor==0)
	verify(fight(2,"강공",8,4),[0,1,7])
	c=fight(2,"강공",9,3)
	assert("1턴 뒤 전원 공격" in c.intent_detail())
	verify(c,[0,1,21])
	assert("이번 턴 전원 공격" in c.intent_detail())
	c.echoes.lesson_redirect=true
	verify(c,[2,1,7])
	c=fight(3,"연격",9,8)
	c.echoes.phase=2
	c.weak=1
	c.reduction=1
	verify(c,[2,3,4])
	c=fight(2,"포격",9,12)
	c.disable_cannon()
	verify(c,[2,1,9])
	c=fight(5,"폭풍핵",9,12)
	verify(c,[2,2,12])
	print("PASS cumulative ascension damage, armor, sweeps, mitigation and previews")
	quit()
