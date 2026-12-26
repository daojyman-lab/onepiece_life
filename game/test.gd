extends SceneTree
const Combat = preload("res://combat.gd")
func _initialize():
	seed(53)
	for run in range(100):
		var s = Combat.new()
		var initial = s.actor
		var held = s.hands[2].duplicate()
		s.roll()
		assert(s.actor != initial and s.hands[2] == held)
		s.roll()
		assert(s.actor != initial)
		s.end_turn()
		assert(s.hands[2] == held and s.hands[s.actor].size() == 4)
		while not s.finished():
			for k in [s.actor,2]:
				for i in range(s.hands[k].size()-1,-1,-1):
					s.play(k,i)
			assert(s.energy >= 0 and s.turn < 40)
			s.end_turn()
			for k in range(3):
				assert(s.piles[k].size()+s.hands[k].size()+s.discard[k].size()==[10,8,6][k])
	print("PASS 100 combat runs")
	quit()
