extends SceneTree
const Combat=preload("res://combat.gd")
const Feedback=preload("res://combat_feedback.gd")

func _initialize():
	seed(5403)
	var c=Combat.new()
	c.actor=0
	c.energy=5
	c.hands=[["연속 베기","버티기"],[],["붕대"]]
	c.armor=4
	c.hp[0]-=3
	var before=Feedback.snapshot(c)
	assert(before.energy==5 and before.actor==0)
	assert(Feedback.changes(before,c).is_empty())
	c.play(0,0)
	assert(Feedback.changes(before,c)==[[-1,"hit",2],[-1,"break",4]])
	before=Feedback.snapshot(c)
	c.play(0,0)
	assert(before.block[0]==0 and Feedback.changes(before,c)==[[0,"block",6]])
	before=Feedback.snapshot(c)
	c.target=0
	c.play(2,0)
	assert(before.hp[0]==39 and Feedback.changes(before,c)==[[0,"heal",3]])

	c=Combat.new()
	c.chapter=3
	c.turn=1
	c.block[0]=3
	c.block[1]=9
	before=Feedback.snapshot(c)
	c.end_turn()
	assert(Feedback.changes(before,c)==[[0,"hit",5]])
	c.block[1]=100
	before=Feedback.snapshot(c)
	c.end_turn()
	assert(Feedback.changes(before,c).is_empty())

	c.hp=[42,30,0,20]
	c.block=[0,0,0,0]
	before=Feedback.snapshot(c)
	c.hp[2]=4
	c.block[2]=9
	c.hp[3]=0
	c.armor=5
	assert(Feedback.changes(before,c)==[[-1,"block",5],[3,"hit",20]])
	assert(Feedback.changes({},c).is_empty())
	print("PASS combat feedback, multi-hit, healing, guard, foe turn and zero deltas")
	quit()
