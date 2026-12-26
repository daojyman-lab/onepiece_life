extends Control

# Render from a fixed 180-unit horizon. Decorative only, so clicks pass through.
func _init():
	custom_minimum_size = Vector2(0,180)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true

func _notification(what):
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

func _star(at:Vector2, radius:float):
	var points = PackedVector2Array()
	for n in range(8):
		var width = radius if n%2==0 else radius*0.27
		points.append(at+Vector2.from_angle(n*PI/4.0)*width*Vector2(0.74,1))
	draw_circle(at,radius*1.65,Color("ffcf6320"))
	draw_colored_polygon(points,Color("ffda86"))

func _oval(at:Vector2, rx:float, ry:float, tint:Color):
	var points = PackedVector2Array()
	for i in range(64):
		points.append(at+Vector2.from_angle(TAU*i/64.0)*Vector2(rx,ry))
	draw_colored_polygon(points,tint)
	points.append(points[0])
	draw_polyline(points,tint,1.0,true)

func _draw():
	if size.x<1 or size.y<1:
		return
	var half = size.x*0.5
	var ink = Color("17233c")
	var gold = Color("efc26d")
	draw_set_transform(Vector2(half,0))
	for i in range(22):
		draw_rect(Rect2(-half,5*i,size.x,5),Color("101932").lerp(Color("254b65"),i/21.0))
	for i in range(64):
		var x = fmod(i*0.618034,1.0)*size.x-half
		var y = 10.0+fmod(i*31.0,82.0)
		if absf(x)>105:
			if i%6==0: _star(Vector2(x,y),5.0+i%5)
			else: draw_circle(Vector2(x,y),0.7+i%3*0.35,Color("fff1bdad"))
	for i in range(3):
		draw_circle(Vector2(0,86),94-i*9,Color("ffd99b10"))
	draw_arc(Vector2(0,86),82,PI,TAU,80,gold,1.5,true)
	for layer in range(4):
		var crest = PackedVector2Array()
		for i in range(ceili(size.x/4)+1):
			var x = 4.0*i-half
			var y = 106+layer*19+sin(x/48+layer*1.9)*6+cos(x/19-layer*1.6)*3
			crest.append(Vector2(x,y))
		var wave = crest.duplicate()
		wave.append(Vector2(half+4,181))
		wave.append(Vector2(-half,181))
		draw_colored_polygon(wave,[Color("23516a"),Color("1d3e5c"),Color("142e49"),Color("101e36")][layer])
		draw_polyline(crest,Color("87d7d469"),1.4,true)
	for side in [-1,1]:
		_star(Vector2(95*side,52),9)
		_star(Vector2(122*side,73),4)
		for i in range(7):
			var p = Vector2(side*(86+i*16),126+i%3*13)
			draw_line(p,p+Vector2(side*(6+i%4),0),Color("efc26d9f"),1.5,true)
	_oval(Vector2(0,162),63,5,Color("07132280"))
	# A diagonal quilt, with a contrasting seam and a small brass star clasp.
	draw_set_transform(Vector2(half,87),-0.47)
	_oval(Vector2.ZERO,45,78,ink)
	_oval(Vector2.ZERO,42,75,Color("61aaa9"))
	_oval(Vector2(0,-25),42,48,ink)
	_oval(Vector2(0,-25),39,45,Color("fff2cd"))
	_oval(Vector2(0,-26),33,35,Color("e9bd85"))
	_oval(Vector2(0,-24),30,31,Color("ffdab0"))
	for side in [-1,1]:
		_oval(Vector2(19*side,-18),6,3.3,Color("f5a188"))
		draw_arc(Vector2(12*side,-28),6,0.32,PI-0.32,15,ink,2.1,true)
	draw_arc(Vector2(0,-17),4,0.52,PI-0.52,14,Color("9f5352"),1.6,true)
	draw_arc(Vector2(-3,-51),7,-1.55,2.8,24,Color("704137"),2.5,true)
	draw_arc(Vector2(-5,-50),4,-2.84,0.1,16,Color("704137"),2.5,true)
	draw_colored_polygon(PackedVector2Array([Vector2(-40,-4),Vector2(37,31),Vector2(24,56),Vector2(-36,35)]),Color("39828d"))
	draw_line(Vector2(-40,-4),Vector2(36,31),ink,3,true)
	draw_line(Vector2(-39,1),Vector2(34,35),gold,2,true)
	draw_colored_polygon(PackedVector2Array([Vector2(-33,42),Vector2(40,-5),Vector2(38,28),Vector2(22,58),Vector2(-20,63)]),Color("61aaa9"))
	draw_line(Vector2(-33,42),Vector2(40,-5),ink,3,true)
	draw_line(Vector2(-30,46),Vector2(40,1),gold,2,true)
	draw_circle(Vector2(3,24),11,ink)
	_star(Vector2(3,24),8)
