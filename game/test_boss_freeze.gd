extends SceneTree
const Combat=preload("res://combat.gd")

func battle(name,resist=true):
	var c=Combat.new()
	c.actor=0
	c.boss=0
	c.hands=[ [name], [], [] ]
	c.echoes={"boss_resist":resist,"gift":"서리 핀"}
	c.armor=7
	c.wet=2
	return c

func _initialize():
	for row in [["얼음 송곳",3],["냉각탄",2],["우박",4]]:
		var b=battle(row[0])
		assert("빙결 저항" in b.intent_detail())
		assert(b.preview_damage(0,row[0])==row[1])
		assert(b.wet==2 and b.armor==7 and b.weak==0 and b.plan()==[0,1,4])
		b.play(0,0)
		assert(b.enemy==45-row[1] and b.armor==0 and b.weak==1 and b.wet==0)
		assert(not b.echoes.has("frozen") and not b.echoes.has("gift_frost"))
		assert(b.plan()==[0,1,3])
		b.end_turn()
		assert(b.hp[0]==39 and b.weak==0)
	var c=battle("얼음 송곳")
	c.weak=2
	c.talent=7
	c.armor=15
	c.play(0,0)
	assert(c.armor==5 and c.weak==2)
	c=battle("냉각탄")
	c.wet=0
	c.play(0,0)
	assert(c.armor==3 and c.weak==0)
	c=battle("우박",false)
	c.play(0,0)
	assert(c.armor==1 and c.plan()[1]==0 and c.block[0]==6)
	c=battle("우박")
	c.kind="흡수"
	c.chapter=2
	c.enemy_max=45
	c.play(0,0)
	var previous=c.enemy
	c.end_turn()
	assert(c.enemy==previous+5 and c.hp[0]==38)
	print("PASS boss ice conversion, previews, weak duration, actions and ordinary freeze")
	quit()
