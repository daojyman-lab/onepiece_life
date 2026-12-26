extends SceneTree
const Combat=preload("res://combat.gd")

func setup(birth,owner,card):
	var c=Combat.new()
	c.birth=birth
	c.actor=1 if owner==2 else owner
	c.hands=[[],[],[]]
	c.hands[owner]=[card]
	c.hp=[10,10]
	c.enemy=100
	c.energy=10
	c.boss=0
	return c

func hit(c,owner,expected):
	var before=c.enemy
	var card=c.hands[owner][0]
	var flags=c.echoes.duplicate()
	assert(c.preview_damage(owner,card)==expected)
	assert(c.echoes==flags)
	c.play(owner,0)
	assert(before-c.enemy==expected)

func _initialize():
	for pair in [[4,"붕대",2,6],[17,"응급처치",1,9],[17,"응급 봉합",1,5]]:
		var c=setup(pair[0],pair[2],pair[1])
		c.play(pair[2],0)
		assert(c.hp[0]==10+pair[3])
	for pair in [[8,"버티기",0,7],[24,"흘리기",1,5],[25,"공동 방어",2,6],[29,"호위",1,8]]:
		var c=setup(pair[0],pair[2],pair[1])
		c.target=1
		c.play(pair[2],0)
		assert(c.block[c.target if pair[1]=="호위" else c.actor]==pair[3])
		if pair[0]==25: assert(c.block==[6,6])
	var c=setup(10,1,"난무")
	c.hands[2]=["예비 탄환"]
	hit(c,2,4)
	hit(c,1,9)
	c.hands[1]=["난무"]
	hit(c,1,6)
	c=setup(10,1,"난무")
	c.chapter=2
	hit(c,1,8)
	c=setup(18,2,"예비 탄환")
	c.hands[2]=["예비 탄환","예비 탄환","예비 탄환"]
	hit(c,2,6)
	hit(c,2,6)
	c.chapter=2
	hit(c,2,6)
	c=setup(26,0,"속공")
	c.vulnerable=true
	c.armor=2
	hit(c,0,5)
	c=setup(27,1,"견제")
	hit(c,1,4)
	assert(c.block[1]==5)
	c=setup(27,1,"견제")
	c.boss=3
	c.play(1,0)
	assert(c.block[1]==0)
	c=setup(11,0,"베기")
	c.bonus_roll=true
	c.roll()
	assert(c.block==[0,3])
	c.roll()
	assert(c.block==[0,3])
	print("PASS 11 background combat effects, first hit, reroll and previews")
	quit()
