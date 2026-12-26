extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")

func _initialize():
	seed(947)
	var life=Life.new()
	for i in range(3): life.choose(i)
	var t=Voyage.new(life)
	var c=t.fight()
	c.actor=0
	c.power=0
	c.slash_bonus=0
	c.talent=-1
	c.birth=-1
	c.weapon_bonus[0]=0
	c.hands[0]=["베기","강타","강타"]
	c.energy=3
	c.armor=8
	assert(c.turn==1 and c.enemy==45)
	c.play(0,0)
	assert(c.enemy==45 and c.armor==2 and c.echoes.get("turn_damage",{}).get(1,0)==0)
	c.play(0,0)
	assert(c.enemy==35 and c.echoes.turn_damage[1]==10)
	c.play(0,0)
	assert(c.enemy==35 and c.echoes.turn_damage=={1:10})
	c.end_turn()
	assert(c.turn==2 and c.echoes.turn_damage.get(1)==10)
	c.actor=0
	c.energy=8
	c.armor=0
	c.hands[0]=["강타","강타","강타","강타"]
	for i in range(3): c.play(0,0)
	assert(c.finished() and c.enemy==0)
	assert(c.echoes.turn_damage=={1:10,2:35})
	c.play(0,0)
	assert(c.echoes.turn_damage=={1:10,2:35})
	t.victory(c)
	assert(t.boons.damage_stats[1]=={"turns":2,"total":45,"peak":35,"high":1})
	t.victory(c)
	assert(t.boons.damage_stats[1].total==45)
	var second=Voyage.new(life)
	var exact=second.fight()
	exact.actor=0
	exact.hands[0]=["강타"]
	exact.enemy=30
	exact.power=18
	exact.weapon_bonus[0]=0
	exact.talent=-1
	exact.play(0,0)
	assert(exact.echoes.turn_damage=={1:30})
	second.victory(exact)
	assert(second.boons.damage_stats[1]=={"turns":1,"total":30,"peak":30,"high":1})
	var settlement=preload("res://settlement.gd")
	var stats=preload("res://voyage_stats.gd").summarize([settlement.build(t,false),settlement.build(second,false),{"win":false,"chapter":1}])
	assert(stats.damage[1]=={"turns":3,"total":75,"peak":35,"high":2})
	var store=preload("res://checkpoint.gd").new()
	var snap={"version":1,"origin":store.fields(life),"trip":store.fields(second)}
	var loaded=store.decode(snap)
	assert(loaded.size()==3 and loaded[1].boons.damage_stats==second.boons.damage_stats)
	snap.trip.boons.damage_stats[1].high=2
	assert(store.decode(snap).is_empty())
	print("PASS turn damage, armor, invalid play, overkill and chapter victory totals")
	quit()
