extends SceneTree
const Combat=preload("res://combat.gd")

func battle():
	var c=Combat.new()
	c.actor=0
	c.hands=[[],[],[]]
	c.energy=12
	return c

func use_card(c,name):
	var before=c.enemy
	var flags=c.echoes.duplicate(true)
	var predicted=c.preview_damage(c.actor,name)
	assert(c.echoes==flags)
	c.hands[c.actor].append(name)
	c.play(c.actor,c.hands[c.actor].size()-1)
	assert(before-c.enemy==predicted)
	return predicted

func _initialize():
	for row in [["얼음 송곳",7],["냉각탄",6],["우박",8]]:
		var c=battle()
		c.talent=46
		c.echoes.gift="서리 핀"
		assert(use_card(c,row[0])==row[1] and not c.echoes.has("frozen"))
		c.boss=3
		for i in range(2):
			use_card(c,"물통")
			use_card(c,row[0])
			assert(c.wet==0 and c.block[0]==6 and c.plan()[1]==0)
		assert("빙결" in c.intent_detail())
		c.end_turn()
		assert(c.hp==[42,30] and c.armor==0 and c.plan()[1]==1)
	for kind in ["흡수","분신 방어","독무","포격"]:
		var c=battle()
		c.kind=kind
		c.chapter=3
		c.turn=3
		c.enemy_max=45
		c.wet=1
		use_card(c,"우박")
		assert(not c.can_disable_cannon())
		c.end_turn()
		assert(c.hp==[42,30] and c.armor==0 and c.enemy==37)
	var c=battle()
	c.talent=48
	c.echoes.gift="낚싯바늘"
	c.armor=10
	use_card(c,"쇠약 가루")
	assert(not c.vulnerable and c.echoes.sick==2)
	assert(use_card(c,"독침")==3 and c.armor==7)
	assert(not c.echoes.has("sick") and c.echoes.poison==3 and c.echoes.bleed==1)
	assert("중독" in c.intent_detail() and "출혈" in c.intent_detail())
	c.end_turn()
	assert(c.enemy==37 and c.echoes.poison==2 and not c.echoes.has("bleed"))
	use_card(c,"독침")
	assert(c.echoes.poison==2 and not c.echoes.has("bleed"))
	c.end_turn()
	c.end_turn()
	assert(c.enemy==28 and not c.echoes.has("poison"))
	c=battle()
	use_card(c,"메스")
	assert(use_card(c,"독병")==3 and c.echoes.poison==3)
	assert(use_card(c,"독병")==0 and c.echoes.poison==3)
	c.enemy=3
	c.hp[0]=1
	c.end_turn()
	assert(c.enemy==0 and c.hp[0]==1)
	print("PASS ice, freeze, poison, sickness, bleed and status previews")
	quit()
