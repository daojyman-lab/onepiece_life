extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Victory=preload("res://relic_victory.gd")

func trip():
	var life=Life.new()
	life.begin(0)
	for i in range(3): life.choose(0)
	life.background=1
	life.gift=""
	life.talent=0
	var t=Voyage.new(life)
	for key in Victory.CATALOG: assert(Voyage.Relics.grant(t,key))
	return t

func win(t,node,turn,hp):
	t.road[t.step]=[node]
	t.enter(node)
	var c=t.fight()
	c.enemy=0
	c.turn=turn
	c.hp=hp.duplicate()
	t.victory(c)
	var state=var_to_bytes([t.health,t.maximum,t.boons])
	t.victory(c)
	assert(state==var_to_bytes([t.health,t.maximum,t.boons]))
	assert(c.hp==hp)

func _initialize():
	seed(730)
	Victory.apply({}, {})
	Victory.apply({"relics":["교대 종"]},{})
	var t=trip()
	var cap=t.maximum[0]
	var opening=t.fight()
	opening.enemy=0
	t.victory(opening)
	assert(t.maximum[0]==cap+2 and t.health[0]==cap+2)
	t.advance(true)
	win(t,"전투",3,[10,0])
	assert(t.health==[19,8])
	t.resolve(false)
	win(t,"전투",4,[11,0])
	assert(t.health==[11,5])
	t.resolve(false)
	win(t,"전투",2,[t.maximum[0]-1,t.maximum[1]-1])
	assert(t.health==t.maximum)
	t.resolve(false)
	win(t,"강적",2,[15,15])
	assert(t.boons.draw==1)
	assert("개인 +1장" in preload("res://forecast.gd").pending(t.boons))
	t.resolve(false)
	t.road[t.step]=["전투"]
	t.enter("전투")
	var fight=t.fight()
	assert(fight.hands[fight.actor].size()==5)
	fight.enemy=0
	t.victory(fight)
	assert(not t.boons.has("draw"))
	assert("개인" not in preload("res://forecast.gd").pending(t.boons))
	t=trip()
	t.page="growth"
	t.advance(false)
	t.road[0]=["선술집"]
	t.enter("선술집")
	t.choose_recruit(t.candidates[0])
	t.sign_on()
	cap=t.maximum[0]
	win(t,"보스",3,[12,0,0,0])
	assert(t.health==[12,5,0,5] and t.maximum[0]==cap)
	t.advance(false)
	cap=t.maximum[0]
	win(t,"보스",3,[12,1,0,1])
	assert(t.health==[14,1,0,1] and t.maximum[0]==cap+2)
	print("PASS five victory relics, health thresholds, revival, draw, boss survival and duplicate guards")
	quit()
