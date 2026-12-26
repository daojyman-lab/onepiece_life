extends "res://test_crew_balance.gd"

const DamageStats=preload("res://damage_stats.gd")
var samples=[[],[],[],[],[]]
var peaks=[-1,-1,-1,-1,-1]
var sequences=[[],[],[],[],[]]
var voyage_totals={}
var defeats=[[],[],[],[],[]]
var remaining=[[],[],[],[],[]]

func observe_defeat(t,c):
	var row=preload("res://turn_damage.gd").recap(c)
	remaining[t.chapter-1].append(row.remaining)
	var total=0
	for n in range(1,c.turn+1):
		var value=c.echoes.turn_damage.get(n,0)
		defeats[t.chapter-1].append(value)
		total+=value
	assert(row.total==total and row.remaining==c.enemy)


func observe_victory(t,c):
	var index=t.chapter-1
	if not voyage_totals.has(t.chapter):
		voyage_totals[t.chapter]={"turns":0,"total":0,"peak":0,"high":0}
	var row=voyage_totals[t.chapter]
	for turn in range(1,c.turn+1):
		var value=c.echoes.turn_damage.get(turn,0)
		samples[index].append(value)
		row.turns+=1
		row.total+=value
		row.peak=maxi(row.peak,value)
		row.high+=int(value>=30)
		if value>peaks[index]:
			peaks[index]=value
			sequences[index]=c.echoes.get("turn_cards",{}).get(turn,[]).duplicate()
	assert(voyage_totals==t.boons.damage_stats,str([voyage_totals,t.boons.damage_stats]))

func _initialize():
	var s={"clears":[0,0,0,0,0],"lost":[0,0,0,0,0],"full":0,"hires":0,"actions":0,"turns":0,"fights":0,"max_turn":0}
	var args=OS.get_cmdline_user_args()
	var runs=100 if args.is_empty() else int(args[0])
	for i in range(runs):
		voyage_totals.clear()
		simulate(110+i*10000,4,s)
	print(runs," voyages, crew limit 4, victorious fights only, zero-damage turns included, clears ",s.clears)
	for i in range(5):
		var stats=DamageStats.summarize(samples[i],30)
		assert(stats.count>0 and stats.maximum==peaks[i])
		print("Chapter %d | turns %d | mean %.2f | >=30 %.2f%% | p90 %d | max %d | %s"%[
			i+1,stats.count,stats.mean,stats.rate*100,stats.p90,stats.maximum," → ".join(sequences[i])])
		assert(remaining[i].size()==s.lost[i])
		if defeats[i].is_empty(): continue
		var all_turns=DamageStats.summarize(samples[i]+defeats[i],30)
		var near=remaining[i].filter(func(hp):return hp<=10).size()
		print("Including losses | turns %d | mean %.2f | >=30 %.2f%% | defeats %d | remaining <=10: %d"%[all_turns.count,all_turns.mean,100*all_turns.rate,s.lost[i],near])
	print("PASS chapter damage samples agree with voyage records")
	quit()
