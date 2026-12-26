extends SceneTree
const C=preload("res://combat.gd")
const S=preload("res://signatures.gd")
func _initialize():
	assert(S.ids.size()==100 and C.CARDS.size()==C.BASE_CARDS.size()+S.ROWS.size()+2*S.Skills.ROWS.size()+C.RolePowers.ROWS.size())
	var specs=[]
	for row in S.ROWS+S.Skills.ROWS:
		var card:String=row[0]
		assert(row.slice(1) not in specs and not C.describe(card).is_empty(),card)
		specs.append(row.slice(1))
		for enabled in [true,false]:
			var c=C.new()
			c.actor=1
			c.hands=[[],[card],[]]
			c.piles=[[],["베기","베기"],["엄호","엄호"]]
			c.used=1
			c.energy=5
			c.hp[0]=1
			c.enemy=100
			if enabled:
				c.wet=1
				c.mark=1
				c.weak=1
				c.oil=1
				c.previous_attack=true
				c.used=0 if row[5]=="open" else 2
				c.hp[1]=19
				c.hits=2
				c.block[1]=1
				c.energy=row[1]
			var ally_hp=c.hp[1-c.actor]
			match row[5]:
				"spent_pile": c.discard[c.actor]=["베기","베기","베기"] if enabled else ["베기","베기"]
				"shared_spent": c.discard[2]=["엄호","엄호"] if enabled else ["엄호"]
				"both_spent":
					c.discard[2]=["엄호"]
					if enabled: c.discard[c.actor]=["베기"]
				"early": c.turn=2 if enabled else 3
				"late": c.turn=4 if enabled else 3
				"last_ally":
					if not enabled: c.hp[1-c.actor]=c.max_hp[1-c.actor]
					ally_hp=c.hp[1-c.actor]
				"thin_pile":
					if enabled: c.piles[c.actor]=["베기","베기"]
				"armored": c.armor=int(enabled)
				"wounded_foe": c.enemy_max=200 if enabled else 199
				"exposed": c.vulnerable=enabled
				"after_shared": c.echoes.previous_shared=enabled
				"after_personal": c.echoes.previous_shared=not enabled
				"tactic": c.echoes.previous_tactic=enabled
				"ashes":
					if enabled: c.ashes=["연막"]
				"full":
					if enabled: c.hands[1].append_array(["베기","베기","베기","베기","베기","베기"])
				"fifth": c.used=4 if enabled else 3
				"empty_guard": c.block[1]=int(not enabled)
				"shared_hand":
					if enabled: c.hands[2]=["엄호","엄호"]
				"many_hits": c.hits=4 if enabled else 3
				"low_hand":
					if not enabled: c.hands[1].append_array(["베기","베기","베기"])
				"stored":
					if enabled: c.echoes.powers={"잔향":-1}
			var personal=c.hands[1].size()-1
			var shared=c.hands[2].size()
			if row[5]!="thin_pile" or not enabled: c.piles[1].append("베기")
			var triggered=enabled or row[5]=="always"
			assert(S.active(c,card,row[1])==triggered)
			var predicted=c.preview_damage(1,card)
			var energy=c.energy-row[1]
			var shield=c.block[1]+row[4]
			c.play(1,0)
			assert(100-c.enemy==predicted,card)
			var extra=row[7] if triggered else 0
			match row[6]:
				"draw": assert(c.hands[1].size()==personal+extra)
				"shared": assert(c.hands[2].size()==shared+extra)
				"energy": assert(c.energy==energy+extra)
				"shield": assert(c.block[1]==shield+extra)
				"team": assert(c.block==[extra,shield+extra])
				"heal": assert(c.hp[0]==ally_hp+extra)
				"mark","weak","wet","oil": assert(c.get(row[6])==maxi(int(enabled),extra))
				_: assert(false)
	var bases=C.CARDS.keys().filter(func(n): return not n.ends_with("+") and n not in C.CURSES)
	assert(bases.size()>=500)
	for key in bases: assert(not C.describe(key).is_empty(),key)
	print("Base cards excluding upgrades and curses ",bases.size())
	print("PASS 100 signature and 217 role skills, 634 plays, %d total cards"%C.CARDS.size())
	quit()
