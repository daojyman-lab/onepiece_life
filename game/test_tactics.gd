extends SceneTree
const Combat = preload("res://combat.gd")

func battle(hand,deck):
	var c=Combat.new()
	c.actor=0
	c.hands=[hand,[],["엄호","엄호"]]
	c.piles=[deck,[],[]]
	c.enemy=200
	return c

func _initialize():
	var c=battle(["응급 봉합","진단","응급 봉합"],["응급 봉합"])
	c.energy=0
	c.hp[0]=10
	c.play(0,1)
	assert(c.hands[0].size()==3 and c.ashes==["진단"])
	assert(c.price(0,0)==1 and c.price(0,1)==1 and c.price(0,2)==0)
	assert(c.can_play_at(0,2) and not c.can_play_at(0,1))
	c.play(0,2)
	assert(c.energy==0 and c.hp[0]==15 and c.discounts.is_empty())
	c=battle(["기압 읽기"],["베기","강타","속공"])
	assert(c.choice_options(0,0).size()==2)
	c.play(0,0,4)
	assert(c.piles[0]==["베기","강타","속공"] and c.hands[0]==["기압 읽기"])
	c.play(0,0,1)
	assert(c.piles[0]==["베기","속공"] and c.hands[0]==["강타"])
	c=battle(["기압 읽기"],[])
	c.discard[0]=["연격"]
	assert(c.choice_options(0,0).is_empty())
	c.play(0,0)
	assert(c.hands[0]==["연격"])
	c=battle(["베기","납도","강타","흘리기"],["연격","버티기"])
	assert(c.choice_options(0,1).size()==2)
	c.play(0,1,3)
	assert(not c.played)
	c.play(0,1,2)
	assert(c.hands[0]==["베기","흘리기","버티기","연격"])
	assert(c.discard[0]==["강타"] and c.ashes==["납도"])
	c=battle(["납도","흘리기"],[])
	assert(not c.can_play_at(0,0))
	c=battle(["속공","장전"],["강타","베기","찌르기","버티기","강타","연격"])
	c.play(0,1)
	assert(c.retained==[1])
	c.play(0,0)
	assert(c.retained==[0])
	c.hp[1]=0
	c.end_turn()
	assert(c.hands[0].front()=="연격" and c.hands[0].size()==4)
	assert(c.retained.is_empty() and c.discounts.is_empty())
	c=battle(["장전","납도"],["속공","베기","찌르기"])
	c.play(0,0)
	c.play(0,0)
	assert(c.retained.is_empty() and c.discard[0]==["찌르기"])
	assert(c.ashes==["장전","납도"])
	print("PASS four tactics, choices, duplicate discounts, retention, exhaustion")
	quit()
