extends SceneTree

const Life = preload("res://childhood.gd")
const Voyage = preload("res://voyage.gd")

func _initialize():
	seed(307)
	var l = Life.new()
	l.begin(0)
	for j in range(3): l.choose(0)
	l.gift = ""
	l.background = 14
	l.talent = 71
	var t = Voyage.new(l)
	var c = t.fight()
	c.enemy = 0
	t.victory(c)
	t.advance(true)
	var preview = t.boons.preview.duplicate()
	assert(preview.size() == 3)
	t.road[t.step] = ["상점"]
	t.enter("상점")
	assert(t.stock == preview)
	assert(t.boons.wares.size() == 1)
	var card = t.boons.wares[0]
	t.gold = 17
	t.buy_card(card)
	assert(t.gold == 17 and t.page == "visit" and not t.boons.has("purchased"))
	t.gold = 18
	t.buy_card(card)
	assert(t.gold == 0 and card in t.reserve[2] and t.page == "map")
	assert(t.boons.has("shop_seen") and t.boons.has("purchased"))
	t.road[t.step] = ["상점"]
	t.enter("상점")
	assert(card not in t.boons.wares)
	var key = t.stock[0]
	var cost = Voyage.Relics.CATALOG[key][1]
	t.gold = cost
	t.acquire(key)
	assert(t.gold == 0 and key in t.relics and t.page == "map")
	t.page = "growth"
	t.advance(false)
	assert(not t.boons.has("purchased") and t.boons.has("shop_seen"))
	print("PASS shop preview, failed and successful purchases, chapter reset")
	quit()
