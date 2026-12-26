extends SceneTree
const Combat=preload("res://combat.gd")

func lesson(id):
	var c=Combat.new()
	c.mentor=id
	c.actor=0
	c.enemy_max=c.enemy
	c.hands=[["연격","연격"],[],["예비 탄환"]]
	return c

func trigger(c):
	assert(c.activate() and not c.activate())
	assert(c.active_used and not c.played and c.energy==3)

func _initialize():
	var c=lesson(0)
	c.actor=1
	assert(not c.activate())
	c.actor=0
	trigger(c)
	c.play(2,0)
	assert(c.preview_damage(0,"연격")==10)
	c.play(0,0)
	assert(c.enemy==31 and c.preview_damage(0,"연격")==6)
	c=lesson(2)
	c.turn=2
	assert(c.plan()[0]==1)
	trigger(c)
	assert(c.plan()[0]==0)
	c.end_turn()
	assert(c.hp==[40,30] and not c.echoes.has("lesson_redirect"))
	c=lesson(2)
	c.chapter=4
	c.turn=3
	trigger(c)
	assert(c.plan()[0]==2)
	for id in [3,19]:
		c=lesson(id)
		trigger(c)
		var value=9 if id==3 else 12
		if id==3: assert(c.mark==2)
		assert(c.preview_damage(0,"연격")==value)
		c.play(0,0)
		assert(c.enemy==45-value and c.preview_damage(0,"연격")==6)
	c=lesson(4)
	assert(not c.activate())
	c.enemy=9
	trigger(c)
	assert(c.finished())
	c=lesson(5)
	trigger(c)
	assert(c.wet==2 and c.hands[0].size()==3)
	c=lesson(7)
	assert(not c.activate())
	c.armor=8
	trigger(c)
	assert(c.armor==0 and c.block[0]==8)
	for old in [true,false]:
		c=lesson(9)
		c.reroll=old
		trigger(c)
		c.roll()
		assert(c.actor==1 and c.reroll==old)
		c.roll()
		assert(not c.reroll)
	c=lesson(11)
	trigger(c)
	assert(c.weak==2 and c.plan()[2]==5)
	c=lesson(12)
	assert(not c.activate())
	c.target=1
	c.hp[1]=0
	assert(not c.activate())
	c.hp[1]=25
	trigger(c)
	assert(c.hp[1]==30)
	c=lesson(13)
	assert(not c.activate())
	c.wet=2
	c.armor=2
	trigger(c)
	assert(c.wet==0 and c.enemy==33 and c.armor==2)
	c=lesson(16)
	trigger(c)
	assert(c.block[0]==3)
	c.end_turn()
	assert(c.hp[0]==38 and c.enemy==39 and not c.echoes.has("lesson_counter"))
	c=lesson(17)
	c.piles[0].clear()
	assert(not c.activate())
	c.discard[0]=["베기","베기"]
	trigger(c)
	assert(c.hands[0].size()==4)
	c=lesson(18)
	assert(not c.activate())
	c.hp[0]=21
	trigger(c)
	assert(c.block[0]==14)
	print("PASS 14 mentor actives")
	quit()
