extends SceneTree
const Combat=preload("res://combat.gd")

func _initialize():
	for name in ["베기","강타","엄호","공동 방어","예비 탄환"]:
		var stats=Combat.CARDS[name].duplicate()
		var upgraded=name+"+"
		stats[1 if stats[1]>0 else 3]+=2
		assert(stats==Combat.CARDS[upgraded])
		assert(Combat.category_of(name)==Combat.category_of(upgraded))
		assert(Combat.describe(name)!=Combat.describe(upgraded))
	var c=Combat.new()
	c.actor=0
	c.hands=[["베기+","베기","강타+"],[],["예비 탄환+"]]
	c.talent=4
	c.slash_bonus=2
	c.echoes.homeblade=0
	c.mentor=0
	assert(c.activate())
	assert(c.price(0,0)==0 and c.preview_damage(0,"베기+")==17)
	c.play(0,0)
	assert(c.enemy==28 and c.price(0,0)==1 and c.preview_damage(0,"베기")==8)
	assert(c.preview_damage(0,"강타+")==14)
	c.play(0,1)
	assert(c.enemy==14 and c.preview_damage(2,"예비 탄환+")==6)
	c.play(2,0)
	assert(c.enemy==8 and c.energy==0)
	assert(c.discard[0]==["베기+","강타+"] and c.discard[2]==["예비 탄환+"])
	c=Combat.new()
	c.actor=0
	c.hands[2]=["엄호+","공동 방어+"]
	c.target=1
	c.hp[1]=0
	assert(not c.can_play_at(2,0))
	c.hp[1]=30
	c.cover_bonus=2
	c.play(2,0)
	assert(c.block==[0,11])
	c.echoes.team=true
	c.birth=25
	c.talent=41
	c.play(2,0)
	assert(c.block==[12,20] and c.energy==0)
	print("PASS 5 upgrades, targeting, sword, team bonuses and previews")
	quit()
