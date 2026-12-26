extends Control

var enemy_side=false:
	set(value):
		if enemy_side==value: return
		enemy_side=value
		queue_redraw()

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true

func _place(x:float,y:float,local_scale:Vector2=Vector2.ONE):
	var ratio=size/Vector2(1100,200)
	draw_set_transform(Vector2(x,y)*ratio,0,ratio*local_scale)

func _box(x:float,y:float,w:float,h:float,tint:Color):
	draw_rect(Rect2(x,y,w,h),tint)

func _shape(coords:Array,tint:Color):
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2): points.append(Vector2(coords[i],coords[i+1]))
	draw_colored_polygon(points,tint)

func _bands(top:int,bottom:int,a:Color,b:Color):
	for y in range(top,bottom,2):
		_box(0,y,1100,2.1,a.lerp(b,float(y-top)/(bottom-top)))

func _cloud(x:float,y:float,scale_factor:float):
	_place(x,y,Vector2.ONE*scale_factor)
	var shadow=Color("854469") if enemy_side else Color("df8491")
	var light=Color("f59086") if enemy_side else Color("ffe2ae")
	_shape([0,0,16,0,16,-4,29,-4,29,-9,42,-9,42,-13,60,-13,60,-8,71,-8,
		71,-5,86,-5,86,-12,95,-12,95,-19,107,-19,107,-24,131,-24,131,-20,
		142,-20,142,-12,152,-12,152,-6,178,-6,178,-3,202,-3,202,0],shadow)
	_box(9,0,171,2,light)
	_box(47,5,53,1.5,light)
	_box(170,4,49,1.5,light)
	_box(-17,2,18,1.5,light)
	_box(85,-5,39,1.5,shadow.lerp(light,0.45))
	_box(130,-9,21,2,shadow.lerp(light,0.4))

func _island(x:float,y:float,s:float,rock:Color):
	_place(x,y,Vector2(s,absf(s)))
	var face=rock.lightened(0.16)
	_shape([0,0,7,-4,22,-6,29,-15,41,-17,50,-39,58,-42,65,-57,86,-56,
		91,-46,101,-45,105,-25,115,-21,121,-27,137,-26,146,-8,169,-4,176,0],rock)
	_shape([42,-5,57,-37,65,-38,68,-52,77,-52,75,-40,68,-36,59,-13],face)
	_shape([105,-5,122,-23,128,-23,119,-7],face)
	_shape([177,0,187,-9,193,-10,198,-4,204,0],rock)
	_box(37,-2,90,2,face)
	_box(155,2,39,1,face)

func _fort(x:float):
	_place(x,107)
	var stone=Color("35223f")
	var glow=Color("ffa169")
	_shape([-92,3,-83,-6,-61,-9,-52,-19,51,-19,64,-8,85,-4,92,3],stone)
	_box(-55,-31,110,20,stone)
	for i in range(11): _box(-54+i*10,-35,5,5,stone)
	for pos in [-47,-17,17,47]:
		var height=56 if abs(pos)<30 else 38
		_box(pos-8,-height,16,height-14,stone)
		_box(pos-10,-height,20,5,stone)
		_shape([pos-10,-height,pos,-height-15,pos+10,-height],stone)
		_box(pos-7,-height+6,2,height-23,Color("603251"))
		for row in range(2):
			_box(pos-3,-height+8+row*8,2,4,glow)
			_box(pos+2,-height+8+row*8,2,4,glow)
	_box(-4,-25,8,12,Color("1a1930"))
	_box(17,-84,1,17,stone)
	_shape([18,-84,39,-81,33,-78,38,-75,18,-77],Color("b12e52"))

func _deck():
	var outline=Color("26182c") if enemy_side else Color("362338")
	var wood=Color("723447") if enemy_side else Color("975036")
	var rim=Color("e77a61") if enemy_side else Color("ffc47a")
	var plank=Color("87404b") if enemy_side else Color("b4603b")
	# Rail openings leave the horizon visible between the balusters.
	for i in range(23):
		var x=i*50
		_box(x-4,140,8,18,outline)
		_box(x-2,142,4,14,wood)
		_box(x+1,143,1,12,rim)
	_box(0,135,1100,8,outline)
	_box(0,136,1100,4,wood)
	_box(0,136,1100,1.5,rim)
	for i in range(9):
		var x=10+i*135
		_box(x-7,132,14,25,outline)
		_box(x-5,135,10,20,wood)
		_box(x-4,136,2,17,rim.darkened(0.25))
		_box(x-9,130,18,6,outline)
		_box(x-8,131,16,2,rim)
		_box(x-6,144,12,4,outline)
		_box(x-4,145,3,2,rim)
	_box(0,155,1100,45,outline)
	_box(0,156,1100,3,wood)
	var rng=RandomNumberGenerator.new()
	rng.seed=312
	var cuts=[159,166,175,186,201]
	for row in range(4):
		var y=cuts[row]
		var bottom=cuts[row+1]-1.5
		var surface=plank.darkened(row*0.055)
		_box(0,y,1100,bottom-y,surface)
		_box(0,y,1100,1.2,rim.darkened(0.16+row*0.075))
		for i in range(34):
			var x=rng.randi_range(0,1040)
			_box(x,rng.randi_range(y+2,int(bottom)-1),rng.randi_range(6,55),0.8,wood.darkened(0.11))
		for i in range(-4,5):
			var offset=i*168+(-76 if row%2 else 12)
			var a=550+offset*(1+(y-159)*0.012)
			var b=550+offset*(1+(bottom-159)*0.012)
			_shape([a-1,y,a+1,y,b+1,bottom,b-1,bottom],outline)
			for side in [-1,1]:
				_box((a+b)/2+side*6,(y+bottom)/2,2,1.5,outline)

func _draw():
	if size.x<=0 or size.y<=0: return
	# The drawing helpers use local transforms relative to the 1100 x 200 stage.
	var scale_xy=size/Vector2(1100,200)
	var sky=Color("422751") if enemy_side else Color("af6686")
	var horizon=Color("ff765a") if enemy_side else Color("ffcd8a")
	var sea=Color("67385f") if enemy_side else Color("516f91")
	var glint=Color("ff9271") if enemy_side else Color("ffdfa2")
	var sun_x=321 if enemy_side else 774
	draw_set_transform(Vector2.ZERO,0,scale_xy)
	_bands(0,76,sky,sky.lerp(horizon,0.73))
	_bands(76,114,sky.lerp(horizon,0.73),horizon)
	draw_set_transform(Vector2(sun_x,85)*scale_xy,0,Vector2.ONE*scale_xy.y)
	for radius in [70,57,46,38]: draw_circle(Vector2.ZERO,radius,Color(glint,0.09))
	draw_circle(Vector2.ZERO,31,Color("ffbe83") if enemy_side else Color("ffefb5"))
	draw_set_transform(Vector2.ZERO,0,scale_xy)
	for stripe in [91,97,104,108]: _box(sun_x-32*scale_xy.y/scale_xy.x,stripe,64*scale_xy.y/scale_xy.x,1.6,horizon)
	for cloud in [[-53,43,1.22],[182,25,0.71],[325,65,0.95],[592,38,0.66],[855,52,1.32],[50,88,0.47],[510,92,0.45]]:
		_cloud(cloud[0],cloud[1],cloud[2])
	draw_set_transform(Vector2.ZERO,0,scale_xy)
	_bands(112,158,sea.lightened(0.19),sea.darkened(0.39))
	_box(0,112,1100,1.4,glint)
	var rng=RandomNumberGenerator.new()
	rng.seed=450
	for i in range(126):
		var x=rng.randi_range(0,1080)
		var y=rng.randi_range(114,155)
		_box(x,y,rng.randi_range(3,20),1,Color(glint,0.17) if i%3 else Color(sea.darkened(0.45),0.46))
	for i in range(23):
		var w=rng.randi_range(10,58)
		_box(sun_x-w*0.5+rng.randi_range(-24,24),113+i*1.7,w,1.3,Color(glint,0.82-i*0.022))
	var far=sky.lerp(sea,0.45)
	_island(474,113,0.47,far)
	_island(1095,115,-0.79,far)
	_island(-32,117,0.98,far.darkened(0.29))
	_island(1154,119,-1.1,far.darkened(0.3))
	if enemy_side: _fort(757)
	else: _island(268,113,-0.52,far)
	draw_set_transform(Vector2.ZERO,0,scale_xy)
	_deck()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var art=preload("res://pixel_assets.gd")
	art.prop(self,Rect2(159,151,34,40),Rect2(1010,104,51,60))
	art.prop(self,Rect2(157,16,37,48),Rect2(1046,108,44,58))
