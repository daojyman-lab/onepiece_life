extends SceneTree

const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Settlement=preload("res://settlement.gd")
const Save=preload("res://checkpoint.gd")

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
	c.hands[0]=["베기"]
	c.play(0,0)
	c.end_turn()
	assert(c.turn==2 and c.enemy==39)
	c.actor=0
	c.energy=6
	c.armor=0
	c.hands[0]=["강타","강타","강타","강타","불면"]
	c.hands[2]=["빈틈 만들기"]
	c.play(2,0)
	c.play(0,0)
	c.play(0,0)
	assert(c.enemy==3)
	assert(not c.can_play_at(0,2))
	c.play(0,2)
	c.play(0,0)
	assert(c.finished())
	c.play(0,0)
	t.victory(c)
	var expected={"damage":39,"turn":2,"cards":["빈틈 만들기","강타","강타","강타"],"foe":t.foe[0]}
	assert(t.boons.peak_combos[1]==expected)
	var store=Save.new()
	var snap={"version":1,"origin":store.fields(life),"trip":store.fields(t)}
	var restored=store.decode(bytes_to_var(var_to_bytes(snap)))
	assert(restored.size()==3 and restored[1].boons.peak_combos[1]==expected)
	var record=Settlement.build(restored[1],false)
	assert(record.peak_combos[1]==expected)
	restored[1].boons.peak_combos[1].cards.clear()
	assert(record.peak_combos[1]==expected and t.boons.peak_combos[1]==expected)
	var lines=preload("res://archive_detail.gd").lines(record,2)
	assert("빈틈 만들기 → 강타 → 강타 → 강타" in lines)
	var stats=preload("res://voyage_stats.gd").summarize([record])
	assert(stats.peaks[1]==expected)
	snap.trip.boons.peak_combos[1].damage=38
	assert(store.decode(snap).is_empty())
	print("PASS peak turn combo, setup, duplicates, invalid play, checkpoint and settlement copy")
	quit()
