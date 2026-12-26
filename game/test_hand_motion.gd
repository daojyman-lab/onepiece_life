extends SceneTree

const Motion=preload("res://hand_motion.gd")
const Combat=preload("res://combat.gd")

func encounter():
	var c=Combat.new()
	c.actor=0
	c.hands=[["베기","강타","베기","베기"],[],["엄호","엄호"]]
	return c

func check(motion,c,personal:Array,shared:Array):
	var before=var_to_bytes(c.hands)
	motion.begin(c)
	for i in range(c.hands[c.actor].size()):
		assert(motion.dealt(c.actor,i)==(i in personal))
	for i in range(c.hands[2].size()):
		assert(motion.dealt(2,i)==(i in shared))
	assert(before==var_to_bytes(c.hands))

func _initialize():
	var motion=Motion.new()
	var c=encounter()
	check(motion,c,[0,1,2,3],[0,1])
	check(motion,c,[],[])
	motion.spent(0,0)
	c.hands[0].remove_at(0)
	check(motion,c,[],[])
	c.hands[0].append("베기")
	check(motion,c,[3],[])
	motion.spent(0,2)
	c.hands[0].remove_at(2)
	c.hands[0].append("베기")
	check(motion,c,[3],[])
	motion.spent(2,0)
	c.hands[2].remove_at(0)
	c.hands[2].append("엄호")
	check(motion,c,[],[1])
	check(motion,c,[],[])
	c.actor=1
	c.hands[1]=c.hands[0].duplicate()
	c.hands[0].clear()
	check(motion,c,[0,1,2,3],[])
	check(motion,c,[],[])
	var fresh=encounter()
	fresh.actor=1
	fresh.hands=c.hands.duplicate(true)
	check(motion,fresh,[0,1,2,3],[0,1])
	check(motion,fresh,[],[])
	print("PASS hand motion, duplicate redraw, shared retention and encounter reset")
	quit()
