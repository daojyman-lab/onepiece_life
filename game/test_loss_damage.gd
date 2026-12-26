extends SceneTree

const Stats=preload("res://voyage_stats.gd")

func _initialize():
	var loss={"win":false,"chapter":3,"ascension":2,"foe":["설원 순찰대",145,"전투"],
		"damage_stats":{3:{"turns":2,"total":35,"peak":20,"high":0}},
		"peak_combos":{3:{"damage":20,"turn":1,"cards":["베기"],"foe":"경비대"}},
		"defeat":{"turns":4,"remaining":50,"total":95,"peak":42,"peak_turn":3,"cards":["강타","강타"],"high":2}}
	var legacy={"win":false,"chapter":4,"defeat":loss.defeat.duplicate(true),"foe":["옛 상대"]}
	legacy.defeat.erase("high")
	var win={"win":true,"chapter":5,"defeat":loss.defeat.duplicate(true),"foe":["결전의 선봉"]}
	var other={"win":false,"chapter":3,"foe":["독무의 감시자"],
		"defeat":{"turns":2,"remaining":80,"total":45,"peak":30,"peak_turn":1,"cards":["베기"],"high":1}}
	var records=[loss,legacy,win,other]
	var before=var_to_bytes(records)
	var normal=Stats.summarize(records)
	assert(normal==Stats.summarize(records,-1,false))
	assert(normal.damage==loss.damage_stats and normal.peaks==loss.peak_combos)
	var combined=Stats.summarize(records,-1,true)
	assert(combined.damage=={3:{"turns":8,"total":175,"peak":42,"high":3}})
	assert(combined.peaks=={3:{"damage":42,"turn":3,"cards":["강타","강타"],"foe":"설원 순찰대"}})
	assert(combined.losses==normal.losses and combined.runs==4 and combined.wins==1)
	var tier=Stats.summarize(records,2,true)
	assert(tier.damage=={3:{"turns":6,"total":130,"peak":42,"high":2}} and tier.peaks==combined.peaks)
	var base=Stats.summarize(records,0,true)
	assert(base.damage=={3:{"turns":2,"total":45,"peak":30,"high":1}})
	assert(base.peaks.size()==1 and base.peaks[3].foe=="독무의 감시자")
	combined.peaks[3].cards.clear()
	assert(before==var_to_bytes(records))
	assert(combined.tracked==2 and combined.close==0)
	loss.defeat.remaining=10
	other.defeat.remaining=11
	assert(Stats.summarize(records).close==1)
	assert(Stats.summarize(records,0).close==0)
	assert(Stats.summarize(records,2).close==1)
	print("PASS opt-in defeat damage, peak sequence, tier isolation and immutable records")
	quit()
