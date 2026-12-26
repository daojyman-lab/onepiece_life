extends RefCounted

static func path(a:Vector2,b:Vector2) -> PackedVector2Array:
	if a.x==b.x or a.y==b.y: return PackedVector2Array([a,b])
	var dx=b.x-a.x
	var dy=b.y-a.y
	var right=Vector2(signf(dx),0)
	var forward=Vector2(0,signf(dy))
	var radius=minf(7.0,minf(absf(dx),absf(dy))*0.5)
	var first=a+forward*(absf(dy)*0.5-radius)
	var last=b-forward*(absf(dy)*0.5-radius)
	var points=PackedVector2Array([a])
	if first!=a: points.append(first)
	# Two tangent quarter circles, mirrored about the midpoint.
	for i in range(1,9):
		var angle=i*PI/16.0
		points.append(first+radius*(forward*sin(angle)+right*(1.0-cos(angle))))
	var corner=last-radius*(forward+right)
	if not points[-1].is_equal_approx(corner): points.append(corner)
	for i in range(1,8):
		var angle=i*PI/16.0
		points.append(corner+radius*(right*sin(angle)+forward*(1.0-cos(angle))))
	if last!=b: points.append(last)
	points.append(b)
	return points

static func _dash(canvas:Control,stroke:PackedVector2Array,color:Color,width:float):
	if stroke.size()<2: return
	canvas.draw_polyline(stroke,color,width,true)
	canvas.draw_circle(stroke[0],width*0.5,color,true,-1.0,true)
	canvas.draw_circle(stroke[-1],width*0.5,color,true,-1.0,true)

static func paint(canvas:Control,points:PackedVector2Array,color:Color,width:float) -> void:
	if points.size()<2 or width<=0: return
	var total=0.0
	for i in range(1,points.size()): total+=points[i-1].distance_to(points[i])
	if total<=0: return
	# Fit whole dashes at both ends. Carry the same spacing around every bend.
	var gap=maxf(5.0,width+3.0)
	var count=maxi(1,roundi((total+gap)/(maxf(5.0,width*2.0)+gap)))
	var dash=(total-gap*(count-1))/count
	var remaining=dash
	var drawing=true
	var stroke=PackedVector2Array([points[0]])
	for i in range(1,points.size()):
		var start=points[i-1]
		var delta=points[i]-start
		var length=delta.length()
		if length==0: continue
		var at=0.0
		while at<length:
			var step=minf(remaining,length-at)
			at+=step
			remaining-=step
			var p=start+delta*(at/length)
			if drawing: stroke.append(p)
			if remaining<=0.00001:
				if drawing: _dash(canvas,stroke,color,width)
				drawing=not drawing
				remaining=dash if drawing else gap
				stroke=PackedVector2Array([p]) if drawing else PackedVector2Array()
	if drawing: _dash(canvas,stroke,color,width)
