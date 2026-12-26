extends SceneTree

const Odds=preload("res://turn_odds.gd")
const Combat=preload("res://combat.gd")

func _initialize():
	seed(7193)
	var c=Combat.new(null,[42,30,0,27,0],[[],[],[],[],[]])
	assert(c.turn==1 and c.wait_turns=={})
	c.actor=1
	c.hands[2]=["엄호","물통"]
	assert(Odds.odds(c,false)=={0:0.375,1:0.25,3:0.375})
	c.wait_turns={0:4,1:2,3:0}
	var waits=c.wait_turns.duplicate()
	var shared=c.hands[2].duplicate()
	seed(351)
	var next_random=randi()
	seed(351)
	for i in range(5):
		assert(Odds.odds(c,true)=={0:0.75,3:0.25})
		var forecast=Odds.odds(c,false)
		assert(forecast.size()==3 and is_equal_approx(forecast[0],7.0/12))
		assert(is_equal_approx(forecast[1],2.0/12) and is_equal_approx(forecast[3],3.0/12))
	assert(next_random==randi() and c.actor==1 and c.wait_turns==waits)
	c.roll()
	assert(c.actor in [0,3] and c.wait_turns==waits and c.hands[2]==shared)
	var last=c.actor
	var other=3-last
	c.start_turn()
	assert(c.wait_turns[last]==0 and c.wait_turns[1]==3)
	assert(c.wait_turns[other]==waits[other]+1 and c.wait_turns.size()==3)
	assert(c.actor in [0,1,3])
	var rerolls=0
	var turns=0
	for i in range(3000):
		c.actor=1
		c.reroll=true
		c.wait_turns=waits.duplicate()
		c.roll()
		if c.actor==0: rerolls+=1
		c.actor=1
		c.start_turn()
		if c.actor==0: turns+=1
	assert(absf(rerolls/3000.0-0.75)<0.05)
	assert(absf(turns/3000.0-7.0/12)<0.05)
	var life=preload("res://childhood.gd").new()
	for i in range(3): life.choose(i)
	var trip=preload("res://voyage.gd").new(life)
	c=trip.fight()
	c.end_turn()
	var save=preload("res://checkpoint.gd").new()
	var snap={"version":1,"origin":save.fields(life),"trip":save.fields(trip),"combat":save.fields(c)}
	var restored=save.decode(bytes_to_var(var_to_bytes(snap)))
	assert(restored.size()==3 and restored[2].wait_turns==c.wait_turns)
	for invalid in [{0:-1},{0:c.turn},{2:0},{1:"1"},[]]:
		snap.combat.wait_turns=invalid
		assert(save.decode(bytes_to_var(var_to_bytes(snap))).is_empty())
	print("PASS weighted turn and reroll distributions, final actor, shared hand and RNG")
	quit()
