extends SceneTree
const Unlocks=preload("res://card_unlocks.gd")
const Life=preload("res://childhood.gd")
const Voyage=preload("res://voyage.gd")
const Save=preload("res://checkpoint.gd")

func _initialize():
	var save=Save.new()
	assert(Unlocks.counts(13)=={"crew":100,"cards":302,"mentors":20})
	assert(Unlocks.gains(1,2)=="동료 7명 · 스승 1명 · 카드 33장")
	assert(Unlocks.gains(1,3)=="동료 14명 · 스승 2명 · 카드 118장")
	assert(Unlocks.gains(4,5)=="동료 7명 · 스승 1명 · 카드 84장")
	assert(Unlocks.gains(12,13)=="동료 2명")
	assert(Unlocks.gains(13,14)=="")
	for level in range(6):
		for chapter in range(2,6):
			for owner in [0,2]:
				var pool=Unlocks.eligible(owner,level,chapter)
				var expected=0
				for i in range(Unlocks.group(owner).size()):
					var key=Unlocks.group(owner)[i]
					assert(Unlocks.Combat.CARDS.has(key) and not Unlocks.clue(key).is_empty())
					if level<[1,1,2,3,4,5,2,4,3,4,2][i] or chapter<[2,3,2,3,3,4,3,4,3,4,2][i]:
						assert(key not in pool)
						continue
					expected+=1
					var life=Life.new()
					life.card_level=level
					for n in range(3): life.choose(0)
					var t=Voyage.new(life)
					t.chapter=chapter-1
					t.page="growth"
					t.advance(true)
					t.reserve[owner]=Unlocks.Combat.CARDS.keys().filter(func(c): return c!=key and (Unlocks.clue(c)=="" or c in pool or c in Unlocks.Skills.ids or c in Voyage.Combat.RolePowers.ids))
					t.enter("전투")
					var c=t.fight()
					c.enemy=0
					t.victory(c)
					assert([owner,key] in t.offers)
					t.reserve[owner]=[]
					var snap={"version":1,"origin":save.fields(life),"trip":save.fields(t)}
					assert(save.decode(snap).size()==3)
					snap.origin.card_level=0
					assert(save.decode(snap).is_empty())
				assert(expected==pool.size())
	print("PASS captain/shared combo rewards, all levels and chapters, locked save protection")
	quit()
