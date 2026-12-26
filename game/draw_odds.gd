extends RefCounted

# Probability of seeing at least one copy in a sample without replacement.
static func _chance(size:int,copies:int,draws:int) -> float:
	if copies==0 or draws<=0: return 0.0
	if draws>size-copies: return 1.0
	var miss=1.0
	for i in range(draws):
		miss*=float(size-copies-i)/(size-i)
	return 1.0-miss

static func chances(pile:Array,discard:Array,draws:int) -> Dictionary:
	var current={}
	var recycled={}
	for card in pile: current[card]=current.get(card,0)+1
	for card in discard: recycled[card]=recycled.get(card,0)+1
	# Canonical key order prevents even the display order from revealing the pile.
	var names=current.keys()
	for card in recycled:
		if card not in current: names.append(card)
	names.sort()
	var result={}
	for card in names:
		if card in current:
			result[card]=_chance(pile.size(),current[card],draws)
		else:
			result[card]=_chance(discard.size(),recycled[card],maxi(0,draws)-pile.size())
	return result

# Two named cards in the opening hand. Slots in different decks are independent.
static func pair(a:Array,draw_a:int,first:String,b:Array,draw_b:int,second:String,same:bool) -> float:
	var n=a.size()
	var k=clampi(draw_a,0,n)
	var copies=a.count(first)
	var p=_chance(n,copies,k)
	if not same:
		return p*_chance(b.size(),b.count(second),draw_b)
	if k<2 or copies==0: return 0.0
	if first!=second:
		var other=a.count(second)
		return clampf(p+_chance(n,other,k)-_chance(n,copies+other,k),0.0,1.0)
	if copies<2: return 0.0
	# Exactly one success can occur in any one of k positions.
	var one=k*float(copies)/n
	for i in range(1,k):
		one*=float(maxi(0,n-copies-i+1))/(n-i)
	return clampf(p-one,0.0,1.0)

static func _choose(n:int,k:int) -> int:
	if k<0 or k>n: return 0
	var result=1
	for i in range(1,k+1): result=result*(n-i+1)/i
	return result

# Count unordered hands by number taken from each required name.
static func _ways(groups:Array,index:int,remaining:int,draws:int) -> int:
	if index==groups.size(): return _choose(remaining,draws)
	var copies=groups[index][0]
	var total=0
	for taken in range(groups[index][1],mini(copies,draws)+1):
		total+=_choose(copies,taken)*_ways(groups,index+1,remaining-copies,draws-taken)
	return total

static func _opening(deck:Array,n:int,required:Dictionary) -> float:
	var groups=[]
	for name in required: groups.append([deck.count(name),required[name]])
	var draws=mini(n,deck.size())
	return float(_ways(groups,0,deck.size(),draws))/_choose(deck.size(),draws)

static func trio(personal:Array,shared:Array,slots:Array) -> float:
	if slots.size()!=3: return 0.0
	var needs=[{},{}]
	var actor=-1
	for slot in slots:
		if not slot is Array or slot.size()!=2 or slots.count(slot)!=1: return 0.0
		if not slot[0] is int or not slot[1] is int or slot[0]<0: return 0.0
		if slot[0]!=2:
			if actor!=-1 and actor!=slot[0]: return 0.0
			actor=slot[0]
		var deck=shared if slot[0]==2 else personal
		if slot[1]<0 or slot[1]>=deck.size(): return 0.0
		var name=deck[slot[1]]
		var group=needs[int(slot[0]==2)]
		group[name]=group.get(name,0)+1
	return _opening(personal,4,needs[0])*_opening(shared,2,needs[1])
