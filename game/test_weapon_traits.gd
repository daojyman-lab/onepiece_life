extends SceneTree
const Traits=preload("res://weapon_traits.gd")
const Combat=preload("res://combat.gd")

func _initialize():
	var c=Combat.new()
	c.actor=1
	assert(Traits.DATA.size()==8 and Traits.bonus(c,"무명 검","베기")==0)
	for key in Traits.DATA:
		assert(not Traits.DATA[key][0].is_empty())
		assert(Traits.bonus(c,key,"베기")==0)
	assert(Traits.bonus(c,"해무 작살","물대포")==3)
	assert(Traits.bonus(c,"해무 작살","밀물 강타")==3)
	c.wet=2
	c.mark=1
	c.oil=3
	c.armor=3
	c.hp[1]=16
	c.echoes.poison=2
	assert(Traits.bonus(c,"파수꾼의 대검","베기")==0)
	c.hp[1]=15
	var before=var_to_bytes([c.wet,c.mark,c.oil,c.armor,c.hp,c.echoes])
	assert(Traits.bonus(c,"해무 작살","냉각탄")==3)
	assert(Traits.bonus(c,"사냥꾼의 장총","조준 사격")==3)
	for name in Combat.FIRE_ATTACKS: assert(Traits.bonus(c,"잔불 곡도",name)==3)
	assert(Traits.bonus(c,"흑산호 철퇴","강타")==3)
	assert(Traits.bonus(c,"파수꾼의 대검","베기")==4)
	assert(Traits.bonus(c,"해독사의 단검","독침")==4)
	assert(Traits.bonus(c,"새벽 쌍검","살쾡이 연타")==2)
	assert(Traits.bonus(c,"결전의 전투도끼","강타")==3)
	assert(before==var_to_bytes([c.wet,c.mark,c.oil,c.armor,c.hp,c.echoes]))
	for key in Traits.DATA:
		for card in Combat.CARDS:
			if Combat.CARDS[card][1]<=0: continue
			var battle=Combat.new()
			battle.actor=0
			battle.weapon_bonus[0]=1
			battle.echoes.conditional_weapons={0:key}
			battle.hands[0]=[card]
			var expected=battle.preview_damage(0,card)
			battle.play(0,0)
			assert(45-battle.enemy==expected,key+" "+card)
	c=Combat.new()
	c.actor=0
	c.weapon_bonus[0]=1
	c.echoes.conditional_weapons={0:"새벽 쌍검"}
	c.hands[0]=["연격","연격"]
	c.play(0,0)
	assert(c.enemy==36 and c.preview_damage(0,"연격")==6)
	print("PASS 8 conditional weapon bonuses, thresholds and state preservation")
	quit()
