extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")

func reload_fight(t,c):
	var save=Save.new()
	var snapshot={"version":1,"origin":save.fields(t.life),"trip":save.fields(t),"combat":save.fields(c)}
	var restored=save.decode(bytes_to_var(var_to_bytes(snapshot)))
	assert(restored.size()==3 and restored[2]!=null)
	var loaded=restored[2]
	assert(loaded.enemy==c.enemy and loaded.enemy_max==c.enemy_max)
	assert(loaded.echoes.get("phase",1)==c.echoes.phase)
	assert(loaded.plan()==c.plan() and loaded.intent_detail()==c.intent_detail())
	return loaded

func check_boss(t):
	var c=t.fight()
	assert(c.enemy_max==t.foe[1] and c.echoes.phase==1)
	var base=[]
	for turn in range(1,5):
		c.turn=turn
		base.append(c.plan())
	c.turn=1
	var drain=5 if c.kind=="흡수" else 0
	var threshold=floori(c.enemy_max*(65 if t.chapter>=4 else 50)/100.0)
	c.enemy=threshold+1
	c.end_turn()
	assert(c.enemy==threshold+1+drain and c.echoes.phase==1)
	assert(c.plan()==base[1])
	c=t.fight()
	c.enemy=threshold
	assert(c.plan()==base[0])
	c=reload_fight(t,c)
	var hp=c.hp[0]
	c.end_turn()
	assert(hp-c.hp[0]==base[0][1]*base[0][2])
	assert(c.echoes.phase==2)
	assert(c.plan()==[base[1][0],base[1][1],base[1][2]+1])
	c=reload_fight(t,c)
	c.enemy=c.enemy_max
	c.end_turn()
	assert(c.echoes.phase==2)
	assert(c.plan()==[base[2][0],base[2][1],base[2][2]+1])
	c.enemy=floori(c.enemy_max*30/100.0)
	assert(c.plan()[2]==base[2][2]+1)
	c.end_turn()
	var final_phase=3 if t.chapter>=4 else 2
	assert(c.echoes.phase==final_phase)
	assert(c.plan()==[2 if final_phase==3 else 0,1,base[3][2]+final_phase-1])
	c=reload_fight(t,c)
	c.enemy=c.enemy_max
	c.end_turn()
	assert(c.echoes.phase==final_phase)
	c=t.fight()

	c.enemy=threshold+3
	c.echoes.poison=1
	c.end_turn()
	assert(c.echoes.phase==2)
	c=t.fight()
	c.enemy=threshold+3
	c.counter[0]=3
	c.end_turn()
	assert(c.echoes.phase==2)
	if final_phase==3:
		c=t.fight()
		c.enemy=floori(c.enemy_max*30/100.0)
		c.end_turn()
		assert(c.echoes.phase==3)
	c=t.fight()
	c.enemy=2
	c.hands[2]=["예비 탄환"]
	c.play(2,0)
	assert(c.enemy==0 and c.finished() and c.echoes.phase==1)

func _initialize():
	seed(305)
	var life=Life.new()
	life.begin(0)
	for i in range(3): life.choose(0)
	life.background=1
	life.talent=0
	life.gift=""
	var t=Voyage.new(life)
	var count=0
	for chapter in range(2,6):
		t.page="growth"
		t.advance(true)
		for boss in t.data.routesBoss[chapter-1]:
			t.page="map"
			t.step=11
			t.boss=boss.duplicate()
			t.boss[1]=roundi(t.boss[1]*[0,0,1.25,1.75,1.35,1.6][chapter])
			t.enter("보스")
			check_boss(t)
			count+=1
	assert(count==16)
	print("PASS 16 boss phase transitions, telegraphs, save reload and lethal bypass")
	quit()
