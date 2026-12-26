extends RefCounted
const Epilogues=preload("res://epilogues.gd")

static func build(t,win:bool) -> Dictionary:
	var life=t.life
	var bosses=0
	var turns=0
	for battle in t.victories:
		bosses+=int(battle[3])
		turns+=battle[2]
	var mastery=0
	for learned in t.boons.get("haki",{}).values(): mastery+=learned.size()
	var fruits=t.boons.get("fruits",{})
	var events=t.boons.get("visited_events",[])
	var trial=t.boons.get("trial_result",[])
	var conquered=trial.size()==3 and trial[1]
	var companions=t.roles.size()-1-int(t.roles.size()>2)
	var stages=clampi((t.chapter-2)*12+t.step+int(win),0,48)
	# Score completed stops, never the fight where the crew fell.
	var scores={
		"모험":life.notes.size()+stages,
		"전투":mini(40,t.victories.size()*2+bosses*2),
		"성장":mini(25,(t.strength+t.defense)*3+mastery*2+fruits.size()*2),
		"인연":mini(20,companions*3+t.journal.size()*5),
		"발견":mini(20,events.size()*2+t.relics.size()*2+fruits.size()*2),
		"도전":bosses*3+life.ascension*mini(3,bosses)+(10 if conquered else 0),
		"결말":40 if win else 0
	}
	var xp=0
	for points in scores.values(): xp+=points
	var title="다시 출항할 선장"
	if win:
		if conquered: title="마지막 수평선 너머"
		elif t.items.gear.all(func(weapon): return weapon==""): title="맨손의 전설"
		elif life.ascension>0: title="역풍을 가른 선장"
		elif t.journal.size()>=2: title="약속을 지킨 선장"
		elif t.relics.size()>=5: title="바다의 수집가"
		else: title="다섯 바다의 항해자"
	elif bosses>=3: title="끝까지 키를 쥔 선장"
	var ending=-1
	if win: ending=t.boons.get("epilogue",Epilogues.select(t))
	# All arrays and dictionaries must outlive the active voyage without aliasing it.
	return {
		"xp":xp,"scores":scores,"win":win,"title":title,"ascension":life.ascension,
		"chapter":t.chapter,"step":t.step,"ending":ending,"trial":trial,
		"background":life.background,"talent":life.talent,"gift":life.gift,"mentor":life.mentor,
		"friend_id":life.friend_id,"notes":life.notes,"memories":life.memories,"stats":life.stats,
		"pacts":t.boons.get("pacts",[]),"conversations":t.boons.get("conversations",{}),"hires":t.boons.get("hires",[]),"profiles":t.boons.get("profiles",{}),"stories":t.boons.get("stories",[]),"roles":t.roles,"decks":t.decks,"reserve":t.reserve,"items":t.items,"relics":t.relics,
		"consumed":t.boons.get("consumed",[]),"fruits":fruits,"fruit_paths":t.boons.get("fruit_paths",{}),"haki":t.boons.get("haki",{}),
		"gold":t.gold,"strength":t.strength,"defense":t.defense,"maximum":t.maximum,
		"peak_combos":t.boons.get("peak_combos",{}),"damage_stats":t.boons.get("damage_stats",{}),"plays":t.boons.get("plays",{}),"route":t.boons.get("route_log",[]),"history":t.history,"journal":t.journal,"events":events,"event_choices":t.boons.get("event_choices",{}),"victories":t.victories,
		"bosses":bosses,"turns":turns,"foe":t.foe
	}.duplicate(true)
