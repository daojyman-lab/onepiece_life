extends SceneTree

const Progression=preload("res://progression.gd")
const Unlocks=preload("res://card_unlocks.gd")
const Profiles=preload("res://crew_profiles.gd")
const Skills=preload("res://role_skills.gd")
const Powers=preload("res://role_powers.gd")

func _initialize():
	var crew=[0,0,0,0,0,0,0]
	var cards=[0,0,0,0,0,0,0,0,0]
	var mentors=0
	for invalid in [-1,0,14,100]:
		var none=Progression.breakdown(invalid)
		assert(none.crew==crew and none.cards==cards and none.mentors==0)
	for level in range(1,14):
		var gain=Progression.breakdown(level)
		assert(gain.crew.size()==7 and gain.cards.size()==Skills.NAMES.size())
		assert(gain.mentors is int and gain.mentors>=0)
		mentors+=gain.mentors
		for job in range(7):
			assert(gain.crew[job] is int and gain.crew[job]>=0)
			crew[job]+=gain.crew[job]
			assert(crew[job]==Profiles.pool(job,level).size())
		for job in range(9):
			assert(gain.cards[job] is int and gain.cards[job]>=0)
			cards[job]+=gain.cards[job]
			var owner=1
			if job==7: owner=0
			if job==8: owner=2
			var roles=[-1,job]
			var known=Skills.eligible(owner,roles,level,5).size()+Powers.eligible(owner,roles,level,5).size()
			assert(cards[job]==known+Unlocks.eligible(owner,level,5).size())
		for chapter in range(2,6):
			var distinct={}
			for job in range(9):
				var owner=1 if job<7 else (0 if job==7 else 2)
				var roles=[-1,job]
				for source in [Skills,Powers]:
					for name in source.eligible(owner,roles,level,chapter):
						if name not in source.eligible(owner,roles,level-1,chapter) and name not in source.eligible(owner,roles,level,chapter-1): distinct[name]=true
				for name in Unlocks.eligible(owner,level,chapter):
					if name not in Unlocks.eligible(owner,level-1,chapter) and name not in Unlocks.eligible(owner,level,chapter-1): distinct[name]=true
			assert(distinct.size()==gain.chapters[chapter])
		var counts=Unlocks.counts(level)
		assert(crew.reduce(func(a,b): return a+b,0)==counts.crew)
		assert(cards.reduce(func(a,b): return a+b,0)==counts.cards)
		assert(mentors==counts.mentors)
	assert(crew==[15,15,14,14,14,14,14] and mentors==20)
	assert(cards==[31,31,31,31,31,31,31,42,43])
	assert(Unlocks.counts(13)=={"crew":100,"mentors":20,"cards":302})
	print("PASS incremental progression, per-role availability and cumulative totals")
	quit()
