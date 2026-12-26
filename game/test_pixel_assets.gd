extends SceneTree
const Art=preload("res://pixel_assets.gd")
func _initialize():
	var variants={}
	for id in range(100):
		var job=Art.Profiles.role(id)
		var name=Art.actor(job,false,0,id)
		assert(name==Art.recruit(id))
		var identity=name+Art.tint(id).to_html()
		assert(not variants.has(identity),identity)
		variants[identity]=true
		for suffix in ["_Faceset","_Idle","_Attack"]:
			var sprite=Art.texture("ninja/"+name+suffix)
			assert(sprite!=null and sprite.get_width()>=16,name)
		assert(Art.texture("icons/"+Art.TOOLS[job+1])!=null)
	for enemy in [false,true]:
		for i in range(5 if enemy else 8):
			var base="ninja/"+Art.actor(i-1,enemy,i)
			for suffix in ["_Idle","_Attack","_Faceset"]:
				var texture=Art.texture(base+suffix)
				assert(texture!=null and texture==Art.texture(base+suffix),base)
				assert(texture.get_width()>=16 and texture.get_height()>=16)
	for icon in preload("res://route_map.gd").Port.ICONS.values():
		assert(Art.texture("icons/"+icon).get_width()==32)
	for atlas in ["Plant","Props"]:
		assert(Art.texture("terrain/TX "+atlas+" with Shadow").get_width()>=380)
	for icon in preload("res://held_weapon.gd").ICONS.values():
		assert(Art.texture("icons/"+icon)!=null,icon)
	for weapon in preload("res://armory.gd").WEAPONS.keys()+["귀향검",""]:
		var figure=preload("res://deck_figure.gd").new()
		figure.size=Vector2(120,120)
		figure.weapon=weapon
		root.add_child(figure)
	await process_frame
	await process_frame
	print("PASS party and enemy graphics, faces, actions, 10 route icons and scenery")
	quit()
