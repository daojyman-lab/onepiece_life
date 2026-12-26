extends SceneTree
const Endings=preload("res://epilogues.gd")
const Voyage=preload("res://voyage.gd")
const Life=preload("res://childhood.gd")

func _initialize():
	seed(409)
	var life=Life.new()
	life.begin(0)
	for i in range(3): life.choose(0)
	life.gift=""
	life.talent=0
	var t=Voyage.new(life)
	t.chapter=5
	t.page="ending"
	assert(Endings.STORIES.size()==10)
	assert(Endings.select(null)==9 and Endings.select({})==9)
	assert(Endings.select({"gold":450})==7)
	var titles=[]
	for id in range(9,-1,-1):
		match id:
			9:
				t.gold=449
				t.defense=5
			8: t.defense=6
			7: t.gold=450
			6: t.relics=Voyage.Relics.CATALOG.keys().slice(0,4)
			5:
				t.decks[0][1]="베기+"
				t.decks[0][2]="강타+"
				t.decks[2][0]="엄호+"
			4: t.roles=[-1,1,-1,2,3]
			3: t.history.append("선의와 작별")
			2: t.journal=[{"title":"A"},{"title":"B"}]
			1: t.history.append("저주 해제 · 불면")
			0: t.decks[0].append("심해의 낙인")
		var story=Endings.STORIES[id]
		assert(story.size()==3 and story[0] not in titles)
		for text in story: assert(not text.is_empty())
		titles.append(story[0])
		assert(Endings.select(t)==id and Endings.select(t)==id)
	print("PASS ten old captain stories, precedence and legacy fallback")
	quit()
