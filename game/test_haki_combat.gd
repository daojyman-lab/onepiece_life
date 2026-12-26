extends SceneTree
const Combat=preload("res://combat.gd")

func battle(haki):
	var c=Combat.new()
	c.echoes.haki=haki
	c.actor=0
	c.hands=[[],[],[]]
	c.energy=0
	return c

func _initialize():
	var c=battle({0:["무장색"]})
	c.hands[0]=["잽","잽"]
	c.armor=8
	assert(c.preview_damage(0,"잽")==2 and c.armor==8)
	c.play(0,0)
	assert(c.energy==0 and not c.active_used and c.enemy==43 and c.armor==8)
	assert(c.preview_damage(0,"잽")==0)
	c.play(0,0)
	assert(c.armor==6)
	c.hp[1]=0
	c.end_turn()
	c.armor=8
	c.hands[0]=["난무"]
	c.echoes.powers={"집중 포화":-1,"칼날 춤":0}
	assert(c.preview_damage(0,"난무")==7)
	c.play(0,0)
	assert(c.enemy==36 and c.armor==4 and c.hands[0].size()==1)
	c=battle({1:["무장색"]})
	c.armor=8
	c.energy=1
	assert(c.preview_damage(2,"예비 탄환")==0)
	c.actor=1
	c.hands[2]=["예비 탄환"]
	assert(c.preview_damage(2,"예비 탄환")==4)
	c.play(2,0)
	assert(c.armor==8 and c.enemy==41)
	c=battle({0:["패왕색"],1:["패왕색"]})
	c.boss=3
	assert(c.plan()==[0,0,0] and c.enemy_guard_gain()==3)
	c.end_turn()
	assert(c.armor==3 and c.plan()[2]==6)
	c.hp[0]=42
	c.echoes.haki.erase(0)
	c.hp[1]=0
	assert(c.plan()[2]==8)
	c=battle({0:["견문색"],1:["견문색"]})
	c.chapter=4
	c.echoes.first_guard=true
	c.talent=21
	var before=c.echoes.duplicate(true)
	assert(c.will_dodge(0) and c.plan()==[0,1,0] and "견문색" in c.intent_detail())
	assert(c.echoes==before and c.energy==0 and not c.active_used)
	c.end_turn()
	assert(c.hp==[42,30] and c.block==[4,0] and c.echoes.has("first_guard"))
	assert(c.will_dodge(1))
	c.end_turn()
	assert(c.block==[0,4] and c.plan()==[2,1,17])
	c.end_turn()
	assert(c.hp==[31,17])
	c=battle({1:["견문색"]})
	c.chapter=4
	c.turn=3
	assert(c.plan()==[2,1,17] and c.will_dodge(1) and not c.will_dodge(0))
	c.end_turn()
	assert(c.hp==[25,30])
	c=battle({0:["견문색","패왕색"]})
	c.chapter=4
	assert(c.plan()==[0,1,8] and not c.will_dodge(0))
	c.end_turn()
	assert(c.hp[0]==34 and not c.echoes.has("dodged"))
	c.kind="분신 방어"
	c.echoes.frozen=1
	assert(c.enemy_guard_gain()==0)
	print("PASS passive haki, per-recipient dodge, power combos, guard and intent")
	quit()
