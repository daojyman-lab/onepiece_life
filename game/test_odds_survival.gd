extends SceneTree

const Forecast=preload("res://odds_panel.gd")
const Turn=preload("res://turn_odds.gd")
const Combat=preload("res://combat.gd")
const Save=preload("res://checkpoint.gd")

func encounter():
	var c=Combat.new()
	c.actor=0
	c.chapter=5
	c.turn=3
	c.kind="폭풍핵"
	c.enemy=80
	c.enemy_max=100
	c.hp=[42,10]
	c.block=[0,0]
	c.hands=[[],[],[]]
	c.echoes={"boss_resist":true,"phase":1}
	return c

func check(c,expected):
	var store=Save.new()
	var before=var_to_bytes(store.fields(c))
	seed(391)
	var next_random=randi()
	seed(391)
	var now=Forecast.project(c,true)
	assert(now.hp==c.hp and now.enemy==c.enemy)
	assert(Turn.odds(now,true)=={1:1.0})
	var future=Forecast.project(c,false)
	assert(Turn.odds(future,false)==expected)
	assert(randi()==next_random and before==var_to_bytes(store.fields(c)))
	assert(now.hp==c.hp and now.enemy==c.enemy)
	var result=c.preview_enemy()
	assert(future.hp==result.health and future.enemy==result.enemy)

func _initialize():
	var c=encounter()
	assert(c.before_dodge()==[2,2,9])
	check(c,{0:1.0})
	c=encounter()
	c.hp=[10,30]
	check(c,{})
	c=encounter()
	c.enemy=3
	c.counter[0]=6
	assert(c.preview_enemy().enemy==0)
	check(c,{})
	c=encounter()
	c.echoes.frozen=1
	check(c,Turn.odds(c,false))
	var shared=encounter()
	shared.hands[2]=["엄호"]
	shared.piles[2]=["물통","연막"]
	shared.discard[2]=["투척"]
	assert(Forecast.refill(shared,1,false)=={"물통":0.5,"연막":0.5,"투척":0.0})
	assert(Forecast.refill(shared,1,true).is_empty())
	shared.talent=78
	assert(Forecast.refill(shared,1,true)["연막"]==0.5)
	shared.hands[2].clear()
	shared.piles[2].pop_back()
	assert(Forecast.refill(shared,1,false)=={"물통":1.0,"투척":1.0})
	shared.echoes={"powers":{"잔향":-1},"last_attack_loss":160}
	assert(Forecast.refill(shared,1,false).is_empty())
	print("PASS projected turn odds, ally loss, defeat, counterkill, freeze and unchanged RNG")
	quit()
