extends RefCounted
static func take(t,slot:int=1):
	var k=t.offers[t.selected][0]
	if not t.full_deck(k):
		t.equip(slot)
		return
	for i in range(t.reserve[k].size()):
		if t.can_forget(k,i):
			t.equip(slot,i)
			return
	t.resolve(false)
