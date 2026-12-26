extends SceneTree

const Odds=preload("res://draw_odds.gd")

func hands(deck:Array,limit:int):
	var result=[]
	for mask in range(1 << deck.size()):
		var cards=[]
		for i in range(deck.size()):
			if mask & (1 << i): cards.append(deck[i])
		if cards.size()==mini(limit,deck.size()): result.append(cards)
	return result

func contains_all(hand:Array,required:Array):
	var unused=hand.duplicate()
	for card in required:
		if card not in unused: return false
		unused.erase(card)
	return true

func check(personal:Array,shared:Array,actor:int):
	var available=[]
	for i in range(personal.size()): available.append([actor,i])
	for i in range(shared.size()): available.append([2,i])
	var left=hands(personal,4)
	var right=hands(shared,2)
	for i in range(available.size()):
		for j in range(i+1,available.size()):
			for k in range(j+1,available.size()):
				var slots=[available[k],available[i],available[j]]
				var need_personal=[]
				var need_shared=[]
				for slot in slots:
					if slot[0]==2: need_shared.append(shared[slot[1]])
					else: need_personal.append(personal[slot[1]])
				var matches_count=0
				for a in left:
					for b in right:
						if contains_all(a,need_personal) and contains_all(b,need_shared):
							matches_count+=1
				var expected=float(matches_count)/(left.size()*right.size())
				var before=var_to_bytes([personal,shared,slots])
				var actual=Odds.trio(personal,shared,slots)
				assert(before==var_to_bytes([personal,shared,slots]))
				assert(is_equal_approx(actual,expected),str([slots,actual,expected]))

func _initialize():
	check(["베기","베기","베기","강타","속공","강타"],["엄호","물통","엄호","베기"],0)
	check(["강타","베기","베기"],["베기","엄호"],3)
	check([],["엄호","엄호","엄호"],1)
	check(["베기","강타","속공","베기","속공"],[],1)
	assert(Odds.trio(["베기","베기"],["엄호"],[[0,0],[2,0],[0,0]])==0.0)
	assert(Odds.trio(["강타"],["엄호","엄호"],[[2,1],[2,1],[1,0]])==0.0)
	var panel=preload("res://pair_panel.gd").new()
	panel.selected=[[2,0],[0,1],[2,1]]
	var note=panel.relay_note(["엄호","보고 즉시 반격","빈자리 메우기+"])
	assert("2번 충족" in note and "3번 충족" in note)
	panel.selected=[[0,0],[0,1]]
	assert("2번 미충족" in panel.relay_note(["베기","보고 즉시 반격"]))
	print("PASS trio odds, exhaustive distinct slots, repeated names and immutable inputs")
	quit()
