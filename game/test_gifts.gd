extends SceneTree
const Life = preload("res://childhood.gd")

func _initialize():
	assert(Life.GIFTS.size()==30)
	for name in ["붉은 끈","깨진 모래병","종이 갈매기","봉인된 금고"]:
		assert(not Life.GIFTS[name].is_empty())
	for i in range(24):
		seed(i)
		var life = Life.new()
		var next = randi()
		seed(i)
		var events = range(life.data.stories.size())
		events.shuffle()
		var homes = range(life.data.origins.size())
		homes.shuffle()
		assert(life.events==events.slice(0,2))
		assert(life.homes==homes.slice(0,3))
		assert(next==randi())
		assert(life.gift_options.size()==3 and life.gift.is_empty())
		for name in life.gift_options:
			assert(Life.GIFTS.has(name) and life.gift_options.count(name)==1)
		assert(not life.choose_gift(-1) and not life.choose_gift(3))
		var expected = life.gift_options[i%3]
		assert(life.choose_gift(i%3))
		assert(not life.choose_gift((i+1)%3))
		assert(life.gift==expected and life.notes.is_empty())
	print("PASS 24 gift draws, distinct choices, single selection, unchanged route RNG")
	quit()
