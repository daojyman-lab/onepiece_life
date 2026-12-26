extends SceneTree

const Combat=preload("res://combat.gd")
const Damage=preload("res://turn_damage.gd")

func _initialize():
	var c=Combat.new()
	c.actor=0
	c.hands[0]=["베기","베기"]
	c.enemy=45
	c.hp[0]=1
	c.play(0,0)
	c.play(0,0)
	c.hp[0]=0
	assert(c.finished())
	var first=Damage.recap(c)
	assert(first=={"high":0,"turns":1,"remaining":33,"total":12,"peak":12,"peak_turn":1,"cards":["베기","베기"]})
	first.cards.clear()
	assert(c.echoes.turn_cards[1]==["베기","베기"])
	c.turn=5
	c.enemy=15
	c.echoes.turn_damage={4:12,5:0,2:12,3:6}
	c.echoes.turn_cards={4:["강타"],5:["버티기"],2:["베기","베기"],3:["베기"]}
	var tied=Damage.recap(c)
	assert(tied=={"high":0,"turns":5,"remaining":15,"total":30,"peak":12,"peak_turn":2,"cards":["베기","베기"]})
	c.echoes.turn_cards[2].clear()
	assert(tied.cards==["베기","베기"])
	c.echoes.turn_damage={}
	c.echoes.turn_cards={}
	var zero=Damage.recap(c)
	assert(zero.turns==5 and zero.remaining==15 and zero.total==0 and zero.peak==0 and zero.cards.is_empty())
	c.echoes.turn_damage={1:30,2:29,3:31}
	assert(Damage.recap(c).high==2)
	c.echoes.partial_damage=true
	assert(Damage.recap(c)=={})
	print("PASS defeat recap, first tied peak, deep copy, zero damage and partial records")
	quit()
