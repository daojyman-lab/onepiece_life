extends RefCounted

static func summarize(values:Array,threshold:int) -> Dictionary:
	var n=values.size()
	var sorted=values.duplicate()
	sorted.sort()
	var total=0
	var high=0
	for value in values:
		total+=value
		high+=int(value>=threshold)
	return {"count":n,"mean":float(total)/maxi(1,n),"rate":float(high)/maxi(1,n),
		"p90":sorted[ceili(n*0.9)-1] if n else 0,"maximum":sorted.back() if n else 0}
