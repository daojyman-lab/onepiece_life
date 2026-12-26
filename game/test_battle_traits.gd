extends SceneTree
const Combat=preload("res://combat.gd")

func battle(id):
	var c=Combat.new()
	c.actor=0
	c.talent=id
	c.hands=[[],[],[]]
	return c

func use_card(c,name,owner=0):
	c.hands[owner].append(name)
	var before=c.enemy
	var flags=c.echoes.duplicate(true)
	var predicted=c.preview_damage(owner,name)
	assert(flags==c.echoes)
	assert(c.can_play_at(owner,c.hands[owner].size()-1))
	c.play(owner,c.hands[owner].size()-1)
	assert(before-c.enemy==predicted)
	return predicted

func _init():
	for row in [[0,"연격",8],[5,"베기",8],[6,"베기",5],[7,"베기",6],[8,"강타",15],[10,"베기",7],[11,"베기",8],[12,"베기",9],[37,"베기",8],[42,"베기",9],[47,"볶아치기",8],[74,"난무",8],[80,"베기",9],[95,"베기",11]]:
		var b=battle(row[0])
		match b.talent:
			6: b.armor=5
			10: use_card(b,"베기")
			12: b.hp[0]=21
			42: b.actor=1
			80: b.mark=1
		assert(use_card(b,row[1],b.actor)==row[2])
		if b.talent==7: assert(b.weak==1)
		if b.talent in [0,11,42,95]: assert(use_card(b,"베기",b.actor)==6)
	for row in [[14,"버티기",9],[17,"버티기",8],[33,"투척",1],[41,"공동 방어",8],[45,"낙뢰",3],[75,"강타",3]]:
		var b=battle(row[0])
		b.hp[0]=21
		b.wet=2
		use_card(b,row[1],2 if b.talent==41 else 0)
		assert(b.block[0]==row[2])
	for row in [[15,42],[18,38],[19,36],[28,35],[63,1],[95,33]]:
		var b=battle(row[0])
		if b.talent==63: b.hp[0]=1
		b.end_turn()
		assert(b.hp[0]==row[1])
		assert(b.energy==(5 if b.talent==28 else 3))
		if b.talent==63:
			b.hp[1]=0
			b.end_turn()
			assert(b.finished())
	var c=battle(29)
	use_card(c,"물통",2)
	use_card(c,"물통",2)
	assert(c.hands[0].size()==1)
	c=battle(31)
	use_card(c,"투척")
	use_card(c,"투척")
	assert(c.hands[2].size()==1)
	c=battle(56)
	c.piles[1].append("긴급 수술")
	c.hp[0]=20
	use_card(c,"붕대",2)
	assert(c.hp[0]==27)
	c=battle(78)
	c.roll()
	assert(c.hands[2].size()==1)
	print("PASS 29 battle talents")
	quit()
