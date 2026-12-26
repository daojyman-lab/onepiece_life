extends SceneTree
const Combat=preload("res://combat.gd")

func battle(id):
	var c=Combat.new()
	c.actor=0
	c.hands=[[],[],[]]
	c.talent=id
	return c

func _init():
	var c=battle(3)
	c.echoes.opening_actor=0
	c.hands[2]=["물통","예비 탄환","예비 탄환"]
	assert(c.preview_damage(2,"예비 탄환")==4)
	c.roll()
	assert(not c.echoes.has("opening_actor"))
	c.play(2,0)
	assert(c.preview_damage(2,"예비 탄환")==6)
	c.play(2,0)
	assert(c.enemy==39 and c.preview_damage(2,"예비 탄환")==4)
	c=battle(16)
	c.block[0]=7
	c.end_turn()
	assert(c.enemy==43 and c.hp[0]==42)
	for row in [[22,30,23],[35,18,13],[57,20,14]]:
		c=battle(row[0])
		c.boss=1
		c.turn=2
		c.hp[1]=row[1]
		c.end_turn()
		assert(c.hp[1]==row[2])
	c=battle(36)
	c.roll()
	assert(c.block[1]==5)
	c.reroll=true
	c.roll()
	assert(c.block[1]==5)
	c=battle(43)
	c.hp[0]=15
	c.actor=1
	c.hands[1]=["응급 봉합","응급 봉합"]
	c.play(1,0)
	assert(c.hp[0]==24)
	c.play(1,0)
	assert(c.hp[0]==29)
	c=battle(81)
	c.roll()
	assert(c.block[1]==2)
	c.hp[1]=0
	c.end_turn()
	assert(c.block[0]==2)
	c=battle(83)
	c.hp[0]=20
	c.hands[0]=["베기","버티기","물통"]
	for i in range(3): c.play(0,0)
	c.end_turn()
	assert(c.hp[0]==21 and not c.echoes.has("talent_types"))
	c=battle(99)
	c.hp[1]=0
	c.end_turn()
	assert(c.energy==4)
	print("PASS 10 additional battle talents")
	quit()
