extends SceneTree
const Combat=preload("res://combat.gd")

func battle(id):
	var c=Combat.new()
	c.actor=0
	c.hands=[[Combat.FRUIT_SKILLS[id]],[],[]]
	c.echoes.fruits={0:id}
	return c

func cast(c,expected):
	var card=c.hands[c.actor][0]
	var flags=c.echoes.duplicate(true)
	assert(c.price(c.actor,0)==1 and c.can_play_at(c.actor,0))
	assert(c.preview_damage(c.actor,card)==expected and flags==c.echoes)
	var before=c.enemy
	c.play(c.actor,0)
	assert(c.enemy==before-expected and c.discard[c.actor].has(card))

func _initialize():
	var c=battle("ember")
	c.hp[1]=20
	c.talent=47
	c.echoes.gift="불씨 통"
	c.echoes.powers={"화덕":-1}
	c.oil=3
	cast(c,21)
	assert(c.oil==0 and c.hp[1]==22 and c.echoes.gift_fire)
	c.hands[0]=["볶아치기"]
	cast(c,8)
	assert(c.hp[1]==24)
	c=battle("shell")
	cast(c,0)
	assert(c.block[0]==8 and c.counter[0]==3)
	c.end_turn()
	assert(c.enemy==42 and c.hp[0]==42)
	c=battle("lynx")
	cast(c,6)
	assert(c.hits==2 and c.energy==3)
	c.hands[0]=["살쾡이 연타"]
	cast(c,9)
	assert(c.hits==5 and c.energy==2)
	c=battle("mist")
	cast(c,0)
	assert(c.block[0]==5 and c.weak==1)
	c=battle("tide")
	c.actor=1
	c.hands[1]=["밀물 강타","냉각탄"]
	cast(c,5)
	assert(c.wet==2)
	cast(c,4)
	assert(c.wet==0 and c.echoes.has("frozen"))
	print("PASS 5 signature fruit cards, previews and synergies")
	quit()
