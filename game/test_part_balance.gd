extends "res://test_balance.gd"

func duel(chapter,index,key,strike):
	seed(key)
	var life=Life.new()
	for i in range(3): life.choose(i)
	life.choose_mentor(6)
	life.choose_friend(1)
	life.promise(false)
	var t=Voyage.new(life)
	for stage in range(1,chapter):
		t.page="growth"
		t.advance(true)
	t.step=11
	t.boss=t.data.routesBoss[chapter-1][index].duplicate()
	t.boss[1]=roundi(t.boss[1]*[0,0,1.25,1.75,1.35,1.6][chapter])
	t.enter("보스")
	var c=t.fight()
	# Preserve the pre-reinforcement comparison for part targeting alone.
	c.echoes.erase("support_hp")
	while not c.finished() and c.turn<=100:
		if strike: Combat.Parts.strike(c)
		take_turn(c,true)
		c.end_turn()
	assert(failure=="" and c.finished())
	return [int(c.hp[0]>0),c.turn,int(c.echoes.part_hp==0)]

func _initialize():
	for chapter in range(2,6):
		var victories=[0,0]
		var turns=[0,0]
		var breaks=0
		for i in range(4):
			for key in range(110,130):
				for mode in range(2):
					var result=duel(chapter,i,key,mode==1)
					victories[mode]+=result[0]
					turns[mode]+=result[1]
					breaks+=result[2]
		assert(breaks>0 and breaks<=80)
		print("chapter ",chapter," /80 wins ",victories," turns ",turns," breaks ",breaks)
	print("PASS paired part targeting, 640 boss fights")
	quit()
