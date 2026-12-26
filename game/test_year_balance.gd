extends "res://test_crew_balance.gd"

const Years=preload("res://year_flow.gd")
var policy=""
var challenge=false

func advance_crew(t,s,key):
	if t.chapter!=3 or policy=="base":
		t.advance(true)
		return
	Years.begin(t,true)
	for k in t.crew():
		var site=2 if policy in ["guard","haki"] else 1
		Years.select_site(t,site)
		var index=0 if policy=="guard" else 1
		if policy=="paid" and t.gold>=Years.FEE:
			Years.invest(t)
			s.spent+=Years.FEE
			index=2
		var option=Years.Training.options(t,k,site)[index]
		var effect=option[0].get_slice(":",0)
		s.effects[effect]=s.effects.get(effect,0)+1
		Years.choose(t,index)
		assert(Years.valid(t))
	Years.reunite(t)
	for k in t.crew(): Years.welcome(t,challenge)
	assert(t.port=="재회전")
	seed(key+5)
	var c=t.fight()
	while not c.finished():
		assert(c.turn<=120)
		take_turn(c)
		c.end_turn()
	if Years.grade(c)=="목표 달성": s.goals+=1
	s.duels+=1
	s.drills+=c.turn
	if c.hp[0]>0: s.won+=1
	Years.finish_duel(t,c)
	assert(t.page=="map" and t.chapter==4 and t.step==0)

func _initialize():
	var args=OS.get_cmdline_user_args()
	challenge=args.size()>2 and args[2]=="challenge"
	var runs=int(args[0]) if args.size()>0 else 40
	var start=int(args[1]) if args.size()>1 else 110
	for limit in [4,7]:
		var baseline=[]
		for mode in ["base","guard","skill","haki","paid"]:
			policy=mode
			var s={"goals":0,"clears":[0,0,0,0,0],"lost":[0,0,0,0,0],"full":0,"hires":0,"actions":0,"turns":0,"fights":0,"max_turn":0,"spent":0,"duels":0,"drills":0,"won":0,"effects":{}}
			var gains=0
			var losses=0
			for i in range(runs):
				var old=s.clears[4]
				var reached=s.clears[2]
				simulate(start+i*10000,limit,s)
				var won=s.clears[4]>old
				if mode=="base": baseline.append([s.clears[2]>reached,won])
				else:
					assert(baseline[i][0]==(s.clears[2]>reached))
					if won and not baseline[i][1]: gains+=1
					if not won and baseline[i][1]: losses+=1
			if mode!="base": assert(s.duels==s.clears[2] and s.duels>0)
			assert(s.clears[4]==s.clears[3]-s.lost[4])
			print("Crew ",limit," ",mode," clears ",s.clears," gains ",gains," losses ",losses," drill ",s.won,"/",s.duels," goals ",s.goals," turns ",s.drills," paid ",s.spent," ",s.effects)
	print("PASS paired year training, identical chapter 4 entry and mock duel isolation")
	quit()
