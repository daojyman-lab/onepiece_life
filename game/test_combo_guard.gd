extends SceneTree

const GuardPanel=preload("res://pair_panel.gd")
const Combat=preload("res://combat.gd")

func _initialize():
	var panel=GuardPanel.new()
	assert(panel.enemy_armor==0 and not panel.defensive)
	var c=Combat.new()
	c.actor=0
	c.hands[0]=["버티기"]
	c.play(0,0)
	var defense=panel.sample(["버티기"],[0])
	assert(defense.guard==c.block[0] and defense.guard==6 and defense.armor==0)
	panel.enemy_armor=10
	var single=panel.sample(["베기"],[0])
	assert(single.damage==0 and single.armor==4)
	var double_hit=panel.sample(["베기","베기"],[0,0])
	assert(double_hit.damage==2 and double_hit.armor==0 and double_hit.guard==0)
	assert(panel.enemy_armor==10)
	panel.enemy_armor=0
	var attack=panel.sample(["빈틈 만들기","검집 밀치기"],[2,1])
	var guard=panel.sample(["검집 밀치기","빈틈 만들기"],[1,2])
	assert(attack.damage>guard.damage and guard.guard>attack.guard)
	assert(panel.best_order(["검집 밀치기","빈틈 만들기"],[1,2])==[1,0])
	panel.defensive=true
	assert(panel.best_order(["빈틈 만들기","검집 밀치기"],[2,1])==[1,0])
	assert(panel.best_order(["베기","빈틈 만들기"],[0,2])==[1,0])
	print("PASS actor guard, remaining enemy armor and defensive ordering with damage tie-break")
	quit()
