extends Control

# The horizon stays fixed while the two shores frame the available width.
func _init():
	custom_minimum_size=Vector2(0,155)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	resized.connect(queue_redraw)

func _shape(points:Array, tint:String):
	var path=PackedVector2Array()
	for i in range(0,points.size(),2):
		path.append(Vector2(points[i],points[i+1]))
	draw_colored_polygon(path,Color(tint))

func _stroke(x1,y1,x2,y2,tint:String,weight=1.0):
	draw_line(Vector2(x1,y1),Vector2(x2,y2),Color(tint),weight,true)

func _sea(w:float,sun:float):
	for y in range(155):
		var tone=Color("915775").lerp(Color("ffae6c"),minf(y/56.0,1.0))
		if y>=56: tone=Color("ffae6c").lerp(Color("ffdf94"),(y-56)/29.0)
		if y>=85: tone=Color("c87962").lerp(Color("26344c"),(y-85)/70.0)
		draw_rect(Rect2(0,y,w,1.1),tone)
	for r in [66,49,36]: draw_circle(Vector2(sun,61),r,Color("ffe19e24"))
	draw_circle(Vector2(sun,61),22,Color("fff4ba"))
	for i in range(18):
		var x=fmod(189.0*i+54.0,w)
		var y=8+i*31%64
		var length=42+i*17%104
		_shape([x,y,x+length*0.33,y-4,x+length,y,x+length*0.6,y+1],"ffd89854")
	for i in range(135):
		var x=fmod(117.6*i+5,w)
		var y=86+i*41%69
		_stroke(x,y,x+6+i*23%32,y,"ffd69755" if i%3 else "262f494d")
	for i in range(35):
		var x=sun+sin(i*5.7)*(11+i*0.9)
		var y=86+i*1.7
		_stroke(x-4-i*0.3,y,x+10,y,"ffe79f" if i<13 else "ffc17bb2",1.6)
	for i in range(3):
		var x=sun-94+i*20
		var y=[26,16,33][i]
		_stroke(x-6,y-2,x,y+1,"6d4451",1.5)
		_stroke(x,y+1,x+5,y-3,"6d4451",1.5)

func _shore():
	_shape([0,48,48,45,74,62,96,57,127,77,212,85,0,85],"945268")
	_shape([0,63,25,60,58,78,102,77,156,88,0,92],"493b55")
	_shape([80,81,85,34,96,34,101,81],"ffc383")
	_shape([80,81,85,34,90,34,90,81],"88475a")
	draw_rect(Rect2(82,25,17,11),Color("452f47"))
	draw_rect(Rect2(86,26,11,7),Color("ffdc87"))
	_shape([78,25,90,16,103,25],"5a344a")
	_stroke(90,18,90,11,"5a344a",2)
	_stroke(79,36,102,36,"553745",3)
	for i in range(7):
		_stroke(20+i*19,93,10+i*19,93,"50394e",2)

func _ship():
	_shape([-34,1,33,1,22,9,-23,9],"392e42")
	_stroke(-36,1,39,0,"512e38",2)
	for x in [-15,6]:
		_stroke(x,1,x,-49 if x==6 else -36,"532f3b",1.7)
	_shape([5,-43,-8,-34,-13,-15,5,-13],"ffdc98")
	_shape([8,-41,21,-28,27,-7,8,-10],"fff2bd")
	_shape([-17,-32,-26,-23,-32,-6,-17,-10],"ffe4a0")
	_shape([5,-49,-12,-47,5,-43],"aa3942")
	_shape([-27,12,25,12,8,15,-11,14],"6a3d5080")
	_stroke(-25,4,26,4,"ea9458",1.3)
	_stroke(-42,10,41,10,"ffdc95",1.2)

func _captain():
	# Shoulders, collar, embroidered coat and a windblown silver ponytail.
	_shape([-85,155,-76,132,-57,116,-29,106,-24,88,19,88,25,106,58,119,77,155],"192338")
	_shape([-76,155,-65,130,-31,113,-3,132,20,109,54,120,71,155],"2f3950")
	_shape([15,110,54,118,77,155,65,155,49,125],"ca6a50")
	_shape([-52,118,-24,102,22,101,48,116,12,131,-22,129],"8e3844")
	_stroke(-37,117,-6,129,"e8af69",2)
	_stroke(-6,129,37,116,"ffca79",2)
	_shape([-19,96,-16,109,12,117,21,90],"a75544")
	draw_circle(Vector2(4,74),29,Color("9f5142"))
	_shape([21,61,29,65,31,75,37,81,30,83,28,96,19,103,7,90],"ffc379")
	draw_circle(Vector2(17,78),6,Color("e99364"))
	_shape([31,85,25,86,16,80,11,96,23,113,30,100],"fff0cd")
	draw_circle(Vector2(-3,66),30,Color("ece0cc"))
	draw_circle(Vector2(-23,75),12,Color("94a0ae"))
	_shape([-31,59,-23,44,-4,41,18,50,26,61,14,59,16,73,8,69,9,87,1,98,-20,104,-32,89],"a3abb6")
	_shape([-34,69,-26,46,-8,37,12,38,29,49,32,57,16,54,3,65,-3,77,-6,59,-18,83,-19,62,-29,77],"fff0d2")
	_shape([-14,95,-27,101,-29,115,-43,132,-15,124,-6,111,-4,98],"c9cdd1")
	_stroke(-26,100,-6,104,"c4844b",5)
	_stroke(-28,99,-7,102,"ffcf7e",2)
	for i in range(3): _stroke(25,74+i*2,29,74+i*2,"b66648",0.8)
	_stroke(25,72,30,71,"492538",1.4)
	_stroke(40,129,55,136,"f0ba70",2)
	_stroke(39,134,54,141,"f0ba70",2)

func _journal():
	_shape([-63,8,-55,-20,0,-21,52,-20,62,8,0,15],"46263a")
	_shape([-59,5,-51,-24,-27,-27,-1,-21,0,10,-21,4],"edba78")
	_shape([0,10,-1,-21,24,-28,48,-26,57,4,25,3],"ffdf99")
	_stroke(0,-21,0,10,"a15f48",2)
	for i in range(5):
		_stroke(-44,-19+i*4,-9-i%2*9,-15+i*4,"aa654c",1.2)
	draw_arc(Vector2(28,-12),9,0,TAU,24,Color("ad694d"),1.0,true)
	_shape([28,-24,30,-14,40,-12,30,-10,28,0,26,-10,16,-12,26,-14],"a4543f")
	_shape([6,4,13,3,14,17,10,14,6,18],"ad3741")

func _draw():
	if size.x<1: return
	var w=maxf(size.x,620)
	var scale_x=size.x/w
	var zoom=Vector2(scale_x,size.y/155.0)
	draw_set_transform(Vector2.ZERO,0,zoom)
	_sea(w,w*0.58)
	_shore()
	draw_set_transform(Vector2(size.x,0),0,Vector2(-zoom.x,zoom.y))
	_shape([0,32,59,43,94,62,121,58,153,80,217,86,0,89],"82485b")
	_shape([0,55,49,65,84,79,160,92,0,97],"413548")
	draw_set_transform(Vector2(size.x*0.74,85*zoom.y),0,zoom)
	_ship()
	draw_set_transform(Vector2.ZERO,0,zoom)
	draw_rect(Rect2(0,133,w,22),Color("392435"))
	_stroke(0,134,w,134,"da8760",4)
	_stroke(0,142,w,142,"764347",3)
	for x in [20,w-52]:
		draw_rect(Rect2(x,106,32,49),Color("372638"))
		for y in [110,115,120]: _stroke(x-2,y,x+34,y,"b36e4f",3)
	draw_set_transform(Vector2(size.x*0.36,0),0,zoom)
	_captain()
	draw_set_transform(Vector2(size.x*0.36+130*zoom.x,139*zoom.y),0,zoom)
	_journal()
