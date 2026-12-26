extends RefCounted

# Resolve after gifts and reunion bonuses so a penalty consumes only one roll.
static func apply(trip,c):
	c.echoes.gift=trip.life.gift
	c.apply_fruit_guard()
	for k in c.living():
		if k in trip.boons.get("discipline",[]): c.block[k]+=3
	match trip.life.gift:
		"검은 깃펜":
			if trip.decks[0].any(func(card): return card in trip.Combat.CURSES): c.energy+=2
		"파도 유리": c.wet=2
		"돌고래 이빨":
			if c.hp[0]*2<=c.max_hp[0]: c.block[0]+=3
		"고양이 눈":
			c.echoes.opening_actor=c.actor
			c.echoes.sort_remaining=mini(3,c.piles[c.actor].size())
	match trip.life.talent:
		1,32: c.echoes.opening_actor=c.actor
		79: c.echoes.reroll=c.echoes.get("reroll",0)+1
		84: c.power+=1
		85: c.guard+=1
		86: c.lead+=1
		89:
			if trip.chapter==1 or trip.port=="보스": c.block[0]+=6
		94: c.energy+=1
		97:
			c.energy+=1
			if c.echoes.get("reroll",0)>0: c.echoes.reroll-=1
			elif c.bonus_roll: c.bonus_roll=false
			else: c.reroll=false
		99:
			if c.living().size()==1: c.energy+=1

static func available(c) -> bool:
	return c.talent in [1,32] and not c.echoes.has("trait_chosen") and c.turn==1 and not c.played and not c.finished() and c.echoes.get("opening_actor",-1)==c.actor and c.piles[c.actor].size()>=(2 if c.talent==1 else 1)

static func choose(c,index:int):
	if not available(c): return
	var pile=c.piles[c.actor]
	var hand=c.hands[c.actor]
	if c.talent==1 and index in [0,1]:
		if index==1:
			var top=pile[-1]
			pile[-1]=pile[-2]
			pile[-2]=top
	elif c.talent==32 and index>=0 and index<hand.size():
		var old=hand[index]
		hand[index]=pile[-1]
		pile[-1]=old
	else: return
	c.echoes.trait_chosen=true

static func sortable(c):
	if c.turn!=1 or c.played or c.finished() or c.echoes.get("opening_actor",-1)!=c.actor: return 0
	var count=c.echoes.get("sort_remaining",0)
	return count if count>=2 and c.piles[c.actor].size()>=count else 0

static func sort_pick(c,offset:int):
	var count=sortable(c)
	if offset<0 or offset>=count: return
	var pile=c.piles[c.actor]
	var end=mini(3,pile.size())-count
	var pick=pile.pop_at(pile.size()-1-end-offset)
	pile.insert(pile.size()-end,pick)
	c.echoes.sort_remaining=count-1
