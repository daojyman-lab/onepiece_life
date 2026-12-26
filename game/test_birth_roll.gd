extends SceneTree
const Birth = preload("res://birth.gd")

func _initialize():
	assert(Birth.data.backgrounds.size()==30 and Birth.data.talents.size()==100)
	var ids = range(100)
	for bg in range(-1,31):
		for talent in range(-1,101):
			var allowed = bg>=0 and bg<30 and talent in ids
			assert(Birth.valid(bg,talent)==allowed)
	assert(Birth.rarity(-1)=="" and Birth.rarity(100)=="")
	assert(Birth.rarity(63)=="일반" and Birth.rarity(64)=="희귀")
	assert(Birth.rarity(89)=="희귀" and Birth.rarity(90)=="특별")
	var rng=RandomNumberGenerator.new()
	var replay=RandomNumberGenerator.new()
	rng.seed=311
	replay.seed=311
	seed(933)
	var expected=randi()
	seed(933)
	var counts={"일반":0,"희귀":0,"특별":0}
	var seen={}
	for i in range(50000):
		var pair=Birth.roll(rng)
		assert(pair==Birth.roll(replay))
		assert(Birth.valid(pair[0],pair[1]))
		assert(Birth.data.backgrounds[pair[0]].size()==3)
		assert(Birth.data.talents[pair[1]].size()>=2)
		counts[Birth.rarity(pair[1])]+=1
		seen[pair[0]*100+pair[1]]=true
	assert(randi()==expected)
	assert(seen.size()==30*ids.size())
	assert(absi(counts["일반"]-35000)<500)
	assert(absi(counts["희귀"]-12500)<500)
	assert(absi(counts["특별"]-2500)<500)
	print("PASS 3000 birth pairs, seed replay, isolated draws and tier counts ",counts)
	quit()
