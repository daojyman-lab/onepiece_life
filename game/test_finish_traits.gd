extends SceneTree
const Combat=preload("res://combat.gd")

func battle(id,energy):
	var c=Combat.new()
	c.actor=0
	c.hands=[[],[],[]]
	c.talent=id
	c.energy=energy
	return c

func play_card(c,name,k=0):
	var slot=c.hands[k].size()
	c.hands[k].append(name)
	assert(c.can_play_at(k,slot))
	var previous=c.enemy
	var flags=c.echoes.duplicate(true)
	var predicted=c.preview_damage(k,name)
	assert(flags==c.echoes)
	c.play(k,slot)
	assert(previous-c.enemy==predicted)
	return predicted

func _initialize():
	var c=battle(13,2)
	assert(play_card(c,"난무")==6)
	assert(play_card(c,"난무")==10)
	assert(play_card(c,"잽")==2)
	c=battle(13,1)
	c.wet=1
	c.energy=2
	assert(play_card(c,"폭풍의 눈")==10 and c.energy==1)
	c.armor=15
	assert(play_card(c,"권총 사격")==4 and c.armor==5)
	c=battle(13,0)
	c.echoes.gift="별빛 유리병"
	assert(play_card(c,"예비 탄환",2)==4)
	c=battle(77,0)
	c.hp[1]=0
	play_card(c,"물통",2)
	assert(not c.echoes.has("finisher_used"))
	c.energy=1
	play_card(c,"버티기")
	assert(c.energy==0 and c.echoes.finisher_energy)
	c.end_turn()
	assert(c.energy==4)
	c.energy=1
	play_card(c,"베기")
	c.end_turn()
	assert(c.energy==3)
	c=battle(77,1)
	play_card(c,"예비 탄환",2)
	c.end_turn()
	assert(c.energy==4)
	c=battle(9,3)
	assert(play_card(c,"베기")==6)
	c.echoes.chase=true
	play_card(c,"물통",2)
	assert(c.echoes.chase)
	assert(play_card(c,"연격")==10 and not c.echoes.has("chase"))
	assert(play_card(c,"베기")==6)
	print("PASS paid finishers, energy refund, attack preview, chase and next-turn energy")
	quit()
