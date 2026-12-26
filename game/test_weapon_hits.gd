extends SceneTree

const Combat = preload("res://combat.gd")

func fresh():
	var c = Combat.new()
	c.weapon_bonus = [3,5]
	c.actor = 0
	c.enemy = 200
	c.hands = [["버티기","연격","베기"],[],["예비 탄환"]]
	return c

func check_hit(c,owner:int,expected:int):
	var before = c.enemy
	var prior_hits = c.hits
	var shield = c.armor
	var card:String = c.hands[owner][0]
	assert(c.preview_damage(owner,card)==expected,card)
	assert(c.enemy==before and c.hits==prior_hits and c.armor==shield)
	c.play(owner,0)
	assert(before-c.enemy==expected,card)

func _initialize():
	var c = fresh()
	c.play(0,0)
	assert(c.hits==0)
	check_hit(c,0,9)
	assert(c.hits==2)
	check_hit(c,0,6)
	c.end_turn()
	check_hit(c,2,4+c.weapon_bonus[c.actor])

	c = fresh()
	c.roll()
	assert(c.actor==1)
	check_hit(c,2,9)
	c.hands[1]=["난무"]
	check_hit(c,1,6)

	c = fresh()
	c.armor=20
	check_hit(c,2,0)
	assert(c.armor==13 and c.hits==1)
	c.hands[0]=["베기"]
	check_hit(c,0,0)
	assert(c.armor==7)

	c = fresh()
	c.chapter=5
	c.vulnerable=true
	c.armor=8
	c.hands[0]=["연격","베기"]
	# First hit (3 + 2 + 2 + 3) * 2 * 1.5, second floor(5 * 1.5).
	check_hit(c,0,29)
	check_hit(c,0,22)
	print("PASS weapon opening hits, shared attacks, reroll, armor, vulnerability, chapter 5 and previews")
	quit()

