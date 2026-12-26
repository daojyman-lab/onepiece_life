extends SceneTree

const OddsView=preload("res://odds_panel.gd")
const Turn=preload("res://turn_odds.gd")
const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func check(c,rolling,expected):
	var store=Save.new()
	var before=var_to_bytes(store.fields(c))
	seed(218)
	var next_random=randi()
	seed(218)
	var result=OddsView.mixed(c,rolling)
	assert(next_random==randi() and before==var_to_bytes(store.fields(c)))
	for card in expected:
		assert(is_equal_approx(result.get(card,-1.0),expected[card]),str(result))
	for card in result:
		assert(card in expected or result[card]==0.0,str(result))
	assert(not result.has("엄호"))

func _initialize():
	var c=Combat.new(null,[42,30,0,30],[[],[],[],[]])
	c.actor=0
	c.turn=5
	c.wait_turns={0:1,1:4,3:0}
	c.piles=[["베기","강타"],["베기","속공","속공","속공","속공"],["엄호"],["베기","잽"]]
	var next=Turn.odds(c,false)
	assert(next[1]>next[3] and next[3]>next[0])
	check(c,false,{"베기":next[0]+0.8*next[1]+next[3],"강타":next[0],"속공":next[1],"잽":next[3]})
	var reroll=Turn.odds(c,true)
	assert(reroll=={1:0.75,3:0.25})
	check(c,true,{"베기":0.85,"속공":0.75,"잽":0.25})
	c.echoes.powers={"잔향":-1}
	c.echoes.last_attack_loss=c.enemy*2
	check(c,true,{})
	check(c,false,{"베기":next[0],"강타":next[0]})
	assert(is_equal_approx(OddsView.mixed(c,false,true)["엄호"],next[0]))
	assert(OddsView.mixed(c,true,true).is_empty())
	c.echoes.echo_used=2
	c.talent=78
	assert(is_equal_approx(OddsView.mixed(c,true,true)["엄호"],1.0))
	assert(is_equal_approx(OddsView.mixed(c,false,true)["엄호"],1.0))
	check(c,true,{"베기":0.85,"속공":0.75,"잽":0.25})
	print("PASS weighted personal odds, duplicate names, reroll, lethal echo and immutable state")
	quit()
