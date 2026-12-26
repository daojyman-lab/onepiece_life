extends SceneTree

const Odds=preload("res://draw_odds.gd")

# Each physical card occupies a distinct slot even when its name repeats.
func hands(pile:Array,n:int) -> Array:
	var result=[]
	for mask in range(1 << pile.size()):
		var hand=[]
		for i in range(pile.size()):
			if mask & (1 << i): hand.append(pile[i])
		if hand.size()==clampi(n,0,pile.size()): result.append(hand)
	return result

func check(a:Array,b:Array):
	var before=var_to_bytes([a,b])
	for n in range(a.size()+3):
		var left=hands(a,n)
		for m in range(b.size()+3):
			var right=hands(b,m)
			for first in ["베기","엄호","강타"]:
				for second in ["베기","엄호","강타"]:
					var shared=0
					var separate=0
					for h in left:
						if first not in h: continue
						var remaining=h.duplicate()
						remaining.erase(first)
						if second in remaining: shared+=1
						for other in right:
							if second in other: separate+=1
					var together=Odds.pair(a,n,first,b,m,second,true)
					var independent=Odds.pair(a,n,first,b,m,second,false)
					assert(is_equal_approx(together,float(shared)/left.size()))
					assert(is_equal_approx(independent,float(separate)/(left.size()*right.size())))
	assert(before==var_to_bytes([a,b]))

func _initialize():
	check([],[])
	check([],["베기"])
	check(["베기","베기"],[])
	check(["엄호"],["엄호"])
	check(["베기","엄호","베기","엄호","강타"],["엄호","베기","베기"])
	print("PASS pair odds against exhaustive slot combinations for shared and separate piles")
	quit()
