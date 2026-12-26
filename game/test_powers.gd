extends SceneTree
const Combat=preload("res://combat.gd")

func battle():
	var c=Combat.new()
	c.actor=0
	c.energy=20
	c.hands=[[],[],[]]
	c.piles=Combat.START.duplicate(true)
	return c

func use_card(c,name,owner=-1):
	if owner==-1: owner=c.actor
	var slot=c.hands[owner].size()
	c.hands[owner].append(name)
	assert(c.can_play_at(owner,slot))
	var flags=c.echoes.duplicate(true)
	var before=c.enemy
	var predicted=c.preview_damage(owner,name)
	assert(c.echoes==flags)
	c.play(owner,slot)
	assert(before-c.enemy==predicted)
	return predicted

func _initialize():
	for card in Combat.POWERS:
		var b=battle()
		use_card(b,card)
		assert(Combat.category_of(card)=="지속")
		assert(b.echoes.powers[card]==(0 if Combat.POWERS[card] else -1))
		assert(b.discard[0].is_empty() and b.ashes.is_empty())
		b.actor=1
		b.hands[1]=[card]
		assert(not b.can_play(card) and not b.can_play_at(1,0))
		b.play(1,0)
		assert(b.hands[1]==[card] and b.used==1)
		assert(b.has_power(card)!=Combat.POWERS[card])
	var c=battle()
	use_card(c,"집중 포화")
	use_card(c,"칼날 춤")
	assert(use_card(c,"난무")==11 and c.hands[0].size()==1)
	assert(use_card(c,"난무")==6 and c.hands[0].size()==1)
	c=battle()
	use_card(c,"검은 계약")
	assert(use_card(c,"연막",2)==3)
	assert(use_card(c,"투척",2)==6)
	assert(use_card(c,"각오")==3)
	assert(use_card(c,"투척",2)==3)
	c.end_turn()
	assert(use_card(c,"연막",2)==3)
	c=battle()
	use_card(c,"뒤늦은 지원")
	use_card(c,"긴 호흡")
	c.end_turn()
	var old=c.actor
	c.roll()
	assert(c.block[old]>=3)
	assert(c.hands[c.actor].size()==(5 if c.actor==0 else 4))
	c=battle()
	use_card(c,"격리")
	use_card(c,"독병",2)
	assert(c.weak==1)
	c.end_turn()
	use_card(c,"독침")
	assert(c.weak==0)
	c=battle()
	use_card(c,"화덕")
	c.hp=[20,10]
	for i in range(3): use_card(c,"볶아치기")
	assert(c.hp==[20,14])
	c=battle()
	use_card(c,"예비 동력")
	c.hands[0]=["베기"]
	use_card(c,"작전 지시",2)
	use_card(c,"작전 지시",2)
	assert(c.energy==20)
	c=battle()
	use_card(c,"조준경")
	use_card(c,"표식탄")
	use_card(c,"베기")
	use_card(c,"베기")
	assert(c.energy==18)
	print("PASS %d powers, limits, ownership and damage previews"%Combat.POWERS.size())
	quit()
