extends SceneTree

const Stats=preload("res://damage_stats.gd")

func check(values:Array,threshold:int,mean:float,p90:int,maximum:int,rate:float):
	var original=values.duplicate()
	var result=Stats.summarize(values,threshold)
	assert(values==original)
	assert(result.count==original.size())
	assert(is_equal_approx(result.mean,mean))
	assert(result.p90==p90 and result.maximum==maximum)
	assert(is_equal_approx(result.rate,rate))

func _initialize():
	check([],0,0.0,0,0,0.0)
	check([0,0,0],0,0.0,0,0,1.0)
	check([42],43,42.0,42,42,0.0)
	check([42],42,42.0,42,42,1.0)
	check([12,0,8,12,3],12,7.0,12,12,0.4)
	check([100,8,1,3,7,5,4,9,2,6],9,14.5,9,100,0.2)
	check([100,8,1,3,7,5,4,9,2,6,10],10,155.0/11,10,100,2.0/11)
	check([9000,4,4,4,4,4,4,4,4,4],5,903.6,4,9000,0.1)
	print("PASS damage statistics, nearest rank, inclusive threshold and input order")
	quit()
