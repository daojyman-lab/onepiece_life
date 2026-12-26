extends SceneTree

const Combat=preload("res://combat.gd")

func battle(role:int,personal:Array,shared:Array):
	var c=Combat.new(null,[20,30],Combat.START,[-1,role])
	c.actor=1
	c.hands=[[],personal,shared]
	c.piles=[[],Combat.ROLE_DECK[role].duplicate(),[]]
	return c

func use(c,k:int,card:String,trigger=false):
	var slot=c.hands[k].find(card)
	assert(c.can_play_at(k,slot),card)
	if trigger: assert(Combat.Signatures.active(c,card,c.price(k,slot)),card)
	var before=c.used
	c.play(k,slot)
	assert(c.used==before+1,card)

func _initialize():
	seed(331)
	var c=battle(4,["재빠른 칼질","기름에 볶은 쌀밥","다섯 번째 접시","밑간"],["조명탄","물통"])
	use(c,1,"재빠른 칼질")
	use(c,1,"기름에 볶은 쌀밥",true)
	assert(c.energy==2 and c.block[1]==6)
	use(c,2,"조명탄")
	use(c,2,"물통")
	use(c,1,"다섯 번째 접시",true)
	assert(c.hp[0]==29)
	c=battle(5,["방패판 못질","보강재 연속 타설"],["엄호","물통"])
	use(c,1,"방패판 못질")
	var prior=c.block.duplicate()
	use(c,1,"보강재 연속 타설",true)
	assert(c.block[0]==prior[0]+4 and c.block[1]==prior[1]+8)
	c=battle(6,["잽","턱밑 두 번 치기","회전 뒤꿈치차기"],["물통","엄호"])
	use(c,1,"잽")
	use(c,1,"턱밑 두 번 치기")
	use(c,1,"회전 뒤꿈치차기",true)
	assert(c.energy==1)
	c=battle(0,["소나기 항법"],["뒤늦은 지원","물통 릴레이"])
	use(c,2,"뒤늦은 지원")
	use(c,2,"물통 릴레이",true)
	assert(c.wet==2)
	c=battle(0,["소나기 항법"],["연막","양현 협공"])
	use(c,2,"연막")
	use(c,2,"양현 협공",true)
	assert(c.hands[1].size()==3)
	print("PASS six chain conditions via played cards")
	quit()
