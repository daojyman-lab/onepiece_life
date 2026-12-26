extends SceneTree
const Combat=preload("res://combat.gd")

func play(c,card):
	c.hands[c.actor]=[card]
	c.play(c.actor,0)

func switch_actor(c):
	var old=c.actor
	c.actor=1-old
	c.on_switch(old)

func _initialize():
	seed(570)
	var c=Combat.new()
	c.actor=0
	c.energy=20
	c.enemy=100
	play(c,"강타")
	c.armor=1
	play(c,"연격")
	var hp=c.enemy
	var energy=c.energy
	play(c,"잔향")
	assert(c.energy==energy-2 and c.has_power("잔향"))
	assert("잔향 · 남은 2회" in c.intent_detail())
	var before=[c.used,c.hits,c.energy]
	c.armor=20
	c.on_switch(c.actor)
	assert(c.enemy==hp)
	switch_actor(c)
	assert(c.enemy==hp-2 and c.armor==20 and before==[c.used,c.hits,c.energy])
	assert(c.has_power("잔향") and "잔향 · 남은 1회" in c.intent_detail())
	switch_actor(c)
	assert(c.enemy==hp-2)
	play(c,"베기")
	switch_actor(c)
	assert(c.enemy==hp-2 and c.echoes.echo_used==1)
	c.armor=0
	c.hands[2]=["예비 탄환"]
	c.play(2,0)
	hp=c.enemy
	switch_actor(c)
	assert(c.enemy==hp-2 and "잔향 · 남은 0회" in c.intent_detail())
	play(c,"강타")
	hp=c.enemy
	switch_actor(c)
	assert(c.enemy==hp)
	c=Combat.new()
	c.actor=0
	c.enemy=8
	c.energy=3
	play(c,"잔향")
	play(c,"베기")
	c.played=false
	c.reroll=true
	c.hands[1].clear()
	c.roll()
	assert(c.finished() and c.enemy==0 and c.hands[1].is_empty())
	print("PASS echo power: net damage, team cap, no recursion, lethal switch")
	quit()
