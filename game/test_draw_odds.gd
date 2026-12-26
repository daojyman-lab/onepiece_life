extends SceneTree
const Odds=preload("res://draw_odds.gd")

func _initialize():
	var pile=["칼","칼","활","창"]
	var discard=["활","총","총","검"]
	var original=var_to_bytes([pile,discard])
	seed(109)
	var before=randi()
	seed(109)
	assert(Odds.chances([],[],3).is_empty())
	for draws in [-1,0,1,2,3,4,5,6,7,8,99]:
		var odds=Odds.chances(pile,discard,draws)
		var reversed=pile.duplicate()
		reversed.reverse()
		var other=discard.duplicate()
		other.reverse()
		assert(var_to_bytes(odds)==var_to_bytes(Odds.chances(reversed,other,draws)))
		assert(odds.keys()==["검","창","총","칼","활"])
		for prob in odds.values(): assert(prob is float and prob>=0.0 and prob<=1.0)
		assert(is_equal_approx(odds["활"],clampi(draws,0,4)/4.0))
		assert(is_equal_approx(odds["검"],clampi(draws-4,0,4)/4.0))
		var twice=[0.0,0.5,5.0/6,1.0,1.0]
		assert(is_equal_approx(odds["칼"],twice[clampi(draws,0,4)]))
		assert(is_equal_approx(odds["총"],twice[clampi(draws-4,0,4)]))
	assert(Odds.chances([],discard,2)==Odds.chances(discard,[],2))
	assert(before==randi() and original==var_to_bytes([pile,discard]))
	print("PASS draw odds, duplicates, reshuffle boundary, canonical order and unchanged RNG")
	quit()
