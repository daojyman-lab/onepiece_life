# --script test_ascension_balance.gd -- 100
# Paired train/guard policy; fixed starting kit, no randomized gift or talent.
extends "res://test_balance.gd"

const TIERS=[0,5,10]

func sample(seed_id:int,tier:int) -> int:
	seed(seed_id)
	var life=Life.new()
	life.ascension=tier
	for j in range(3): life.choose(randi()%3)
	if not life.choose_mentor(6) or not life.choose_friend(1) or not life.promise(false):
		failure="Starting kit unavailable"
		return -1
	var t=Voyage.new(life)
	for visit in range(250):
		var key=seed_id+t.chapter*1000+t.step*10
		seed(key)
		match t.page:
			"fight":
				var c=t.fight()
				if c.echoes.get("ascension",0)!=tier:
					failure="Ascension not propagated"
					return -1
				while not c.finished():
					if c.turn>150:
						failure="Stalled battle at "+str(key)
						return -1
					take_turn(c,true)
					if failure!="": return -1
					c.end_turn()
				if c.hp[0]<=0: return t.chapter-1
				seed(key+1)
				t.victory(c)
			"growth":
				seed(seed_id+(t.chapter+1)*1000-1)
				t.advance(true)
			"map":
				for node in ROUTES.train:
					if node in t.road[t.step]:
						t.enter(node)
						break
			"visit":
				match t.port:
					"인연": t.resolve(Voyage.Reunions.allowed(t,true))
					"상점": t.resolve(not t.shop_locked() and t.gold>=Voyage.Market.price(t,30,"training"))
					"정비":
						t.service("휴식")
						if t.page=="visit": t.service("수련")
					"사건": t.resolve(t.health[0]<t.maximum[0]-10 and t.gold>=10)
					_: t.resolve(true)
			"reward":
				if t.offers.is_empty(): t.resolve(false)
				else:
					seed(key+2)
					t.selected=randi()%t.offers.size()
					preload("res://test_reward_policy.gd").take(t)
			"ending": return 5
			_:
				failure="Unexpected page "+t.page
				return -1
	failure="Stalled voyage at %s %s %d %d gold %d" % [t.page,t.port,t.chapter,t.step,t.gold]
	return -1

func summarize(n:int,tier:int) -> Dictionary:
	var clears=[0,0,0,0,0]
	var outcomes=[]
	for i in range(n):
		var cleared=sample(110+i*10000,tier)
		if cleared<0: return {}
		outcomes.append(cleared)
		for chapter in range(cleared): clears[chapter]+=1
	return {"clears":clears,"outcomes":outcomes}

func _initialize():
	var args=OS.get_cmdline_user_args()
	var n=int(args[0]) if not args.is_empty() else 10
	if n<1:
		printerr("Expected positive samples per tier")
		quit(1)
		return
	for tier in TIERS:
		var result=summarize(n,tier)
		if result.is_empty() or result!=summarize(n,tier):
			printerr("Ascension ",tier," replay mismatch or simulation failure ",failure)
			quit(1)
			return
		var reached=n
		for clears in result.clears:
			if clears<0 or clears>reached:
				printerr("Invalid chapter counts")
				quit(1)
				return
			reached=clears
		print("Tier ",tier," | N ",n," | chapter clears ",result.clears," | wins ",100.0*reached/n,"%")
	print("PASS paired ascension train/guard, per-seed replay and chapter totals")
	quit()
