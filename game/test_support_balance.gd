extends "res://test_balance.gd"

var samples=20
var with_support=false
var active_turns=0
var strikes=0

func take_turn(c,guard):
	if not with_support: c.echoes.erase("support_hp")
	if c.echoes.get("support_hp",0)>0: active_turns+=1
	if Combat.Parts.strike(c): strikes+=1
	super.take_turn(c,guard)

func _initialize():
	var args=OS.get_cmdline_user_args()
	if not args.is_empty(): samples=int(args[0])
	assert(samples>0)
	mentor=6
	companion=1
	var runs=[]
	var results=[]
	for mode in [false,true]:
		with_support=mode
		active_turns=0
		strikes=0
		var stats=[]
		var clears=[]
		for chapter in range(5):
			stats.append({"reach":0,"clear":0,"battles":0,"turns":0,"losses":0,"bosses":0,"boss_turns":0,"boss_hp":0,
				"damage":[],"boss_damage":[],"boss_lengths":[]})
		for i in range(samples):
			var key=110+i*10000
			var before=stats[-1].clear
			simulate(key,"train",true,stats)
			clears.append(stats[-1].clear>before)
			if failure!="":
				printerr("support=",mode," seed=",key," ",failure)
				quit(1)
				return
		assert(valid_totals(stats,samples))
		assert(strikes>0 and (active_turns>0)==mode)
		runs.append(stats)
		results.append(clears)
	assert(runs[0][0]==runs[1][0])
	print("train/guard mentor 6 companion 1 | pairs [support off, support on]")
	for i in range(5):
		var a=runs[0][i]
		var b=runs[1][i]
		print("chapter ",i+1," reach ",[a.reach,b.reach]," clear ",[a.clear,b.clear])
	var gains=0
	var losses=0
	for i in range(samples):
		gains+=int(results[1][i] and not results[0][i])
		losses+=int(results[0][i] and not results[1][i])
	assert(gains-losses==runs[1][-1].clear-runs[0][-1].clear)
	print("gains ",gains," losses ",losses)
	print("PASS paired boss support, %d full voyage pairs"%samples)
	quit()
