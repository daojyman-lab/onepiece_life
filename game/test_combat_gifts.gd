extends SceneTree
const Combat=preload("res://combat.gd")

func battle(gift):
	var c=Combat.new()
	c.actor=0
	c.hands=[[],[],[]]
	c.echoes.gift=gift
	return c

func _init():
	var c=battle("손때 묻은 주사위")
	c.reroll=false
	c.roll()
	assert(c.block==[0,0] and not c.echoes.has("gift_roll"))
	c.reroll=true
	c.bonus_roll=true
	c.roll()
	c.roll()
	assert(c.block==[0,5])
	c=battle("투명한 피리")
	c.hands[2]=["예비 탄환","물통","물통"]
	c.play(2,0)
	assert(c.hands[0].is_empty())
	c.play(2,0)
	c.play(2,0)
	assert(c.hands[0].size()==1)
	c=battle("별빛 유리병")
	c.energy=0
	c.hands[2]=["예비 탄환","예비 탄환"]
	assert(c.price(2,0)==0 and c.can_play_at(2,0))
	assert(c.preview_damage(2,"예비 탄환")==4 and c.price(2,0)==0)
	c.play(2,0)
	assert(c.enemy==41 and c.price(2,0)==1 and not c.can_play_at(2,0))
	c=battle("불씨 통")
	c.oil=1
	c.hands[0]=["볶아치기","볶아치기"]
	assert(c.preview_damage(0,"볶아치기")==16)
	c.play(0,0)
	assert(c.enemy==29 and c.preview_damage(0,"볶아치기")==6)
	c=battle("돌아오는 단추")
	c.hands[2]=["투척","투척"]
	c.play(2,0)
	c.play(2,0)
	assert(c.hands[0].size()==2)
	c=battle("깃털 부채")
	c.boss=1
	c.turn=2
	c.end_turn()
	assert(c.hp[1]==24)
	c=battle("돌고래 이빨")
	c.hp[0]=28
	c.end_turn()
	assert(c.hp[0]==21 and c.block[0]==3)
	c.hp[0]=22
	c.end_turn()
	assert(c.block[0]==0)
	print("PASS 7 combat gifts")
	quit()
