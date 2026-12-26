extends SceneTree

const Combat=preload("res://combat.gd")
const Analysis=preload("res://deck_analysis.gd")

func check(cards:Array,costs:Array,average:float,types:Dictionary,x_count:int=0):
	var before=var_to_bytes(cards)
	var result=Analysis.summarize(cards)
	assert(result.total is int and result.total==cards.size())
	assert(result.x_count is int and result.x_count==x_count)
	assert(result.costs is Array and result.costs==costs)
	assert(result.average is float and is_equal_approx(result.average,average))
	assert(result.types is Dictionary and result.types==types)
	assert(result==Analysis.summarize(cards))
	assert(var_to_bytes(cards)==before)

func _initialize():
	var catalog=var_to_bytes(Combat.CARDS)
	check([],[0,0,0,0],0.0,{})
	check(["베기","베기","강타"],[0,2,1,0],4.0/3.0,{"공격":3})
	check(["심해의 낙인","불면","빚 독촉","불면"],[4,0,0,0],0.0,{"저주":4})
	check(["기함 일제사격","물통","엄호","전투 준비","잔향","불면","베기"],
		[2,3,1,1],8.0/7.0,{"공격":2,"기술":1,"방어":1,"전술":1,"지속":1,"저주":1})
	var cards=Combat.CARDS.keys()
	assert(not Combat.X_CARDS.is_empty())
	var x=Combat.X_CARDS.keys()[0]
	var kind=Combat.category_of(x)
	var mixed={"공격":1}
	mixed[kind]=mixed.get(kind,0)+2
	check([x,x,"강타"],[0,0,1,0],2.0,mixed,2)
	check([x,x],[0,0,0,0],0.0,{kind:2},2)
	assert("X 비용 2장" in Analysis.describe([x,x,"강타"]))
	assert("평균 기본 비용 —" in Analysis.describe([x,x]))
	var costs=[0,0,0,0]
	var types={}
	var total_cost=0
	for card in cards:
		var cost=Combat.CARDS[card][0]
		var category=Combat.category_of(card)
		types[category]=types.get(category,0)+1
		if Combat.cost_text(card)=="X": continue
		costs[mini(3,cost)]+=1
		total_cost+=cost
	assert(costs[3]>0 and types["저주"]==Combat.CURSES.size())
	check(cards,costs,float(total_cost)/(cards.size()-(Combat.X_CARDS.size()+1)),types,(Combat.X_CARDS.size()+1))
	assert(var_to_bytes(Combat.CARDS)==catalog)
	print("PASS deck analysis, empty deck, duplicates, curses, all ",cards.size()," cards and unchanged inputs")
	quit()
