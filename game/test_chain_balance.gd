extends "res://test_balance.gd"
const Skills=preload("res://role_skills.gd")
var prefer=false
var offered=[]
var equipped=[]
var played=[]
var seen={}

func chain(card):
	var id=Skills.ids.get(card.trim_suffix("+"),-1)
	return id>=Skills.ADVANCED.size() and id<Skills.ADVANCED.size()+Skills.CHAIN.size()

func select_reward(t):
	var chapter=t.chapter-1
	var choices=[]
	for i in range(t.offers.size()):
		var key=t.offers[i][1]
		if chain(key):
			assert(t.chapter>=Skills.chapter_of(Skills.ids[key]))
			choices.append(i)
			seen[key]=true
	if choices:
		offered[chapter]+=1
		if prefer: t.selected=choices[t.selected%choices.size()]
	var offer=t.offers[t.selected]
	super.select_reward(t)
	if chain(offer[1]) and t.decks[offer[0]][1]==offer[1]:
		equipped[chapter]+=1

func take_turn(c,guard):
	var before=c.echoes.get("plays",{}).duplicate()
	super.take_turn(c,guard)
	for card in c.echoes.get("plays",{}):
		if chain(card): played[c.chapter-1]+=c.echoes.plays[card]-before.get(card,0)

func _initialize():
	var args=OS.get_cmdline_user_args()
	var runs=int(args[0]) if args.size() else 100
	var start=int(args[1]) if args.size()>1 else 110
	assert(runs>0)
	unlock_level=5
	mentor=6
	var baseline=[]
	var wins=[]
	var gained=0
	var lost=0
	for priority in [false,true]:
		prefer=priority
		offered=[0,0,0,0,0]
		equipped=[0,0,0,0,0]
		played=[0,0,0,0,0]
		seen.clear()
		var stats=[]
		for i in range(5):
			stats.append({"reach":0,"clear":0,"battles":0,"turns":0,"losses":0,"bosses":0,"boss_turns":0,"boss_hp":0,"damage":[],"boss_damage":[],"boss_lengths":[]})
		for i in range(runs):
			companion=i%4
			var previous=stats[4].clear
			simulate(start+i*10000,"train",true,stats)
			assert(failure=="",failure)
			var won=stats[4].clear>previous
			if not priority: wins.append(won)
			elif wins[i] and not won: lost+=1
			elif not wins[i] and won: gained+=1
		assert(valid_totals(stats,runs))
		if priority: assert(stats.slice(0,2)==baseline)
		else: baseline=stats.slice(0,2)
		for i in range(5):
			assert(equipped[i]<=offered[i])
			if i<2: assert(offered[i]==0 and played[i]==0)
		print("priority=",priority," cleared=",stats.map(func(s):return s.clear)," offers=",offered," equipped=",equipped," plays=",played," unique=",seen.size())
	if runs>=100 and start==110: assert(played.max()>0 and equipped.max()>0)
	print("PASS paired chain reward policies gained=",gained," lost=",lost)
	quit()
