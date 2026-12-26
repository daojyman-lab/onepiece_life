extends SceneTree
func _initialize():
	call_deferred("capture")

func capture():
	if DisplayServer.window_get_current_screen()==DisplayServer.get_primary_screen():
		quit(1)
		return
	print("Secondary window ",root.position)
	seed(210)
	var ui=load("res://battle.tscn").instantiate()
	ui.checkpoint=null
	root.add_child(ui)
	ui.endings=preload("res://collection.gd").new("res://.preview-blank-endings.json")
	ui.ledger=preload("res://logbook.gd").new("res://.preview-blank-runs")
	ui.life.gift_options=["수선 가위","접이식 지도","낡은 나침반"]
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	var opening=root.get_texture().get_image()
	assert(opening.save_png("res://.gift-choice.png")==OK)
	var center=opening.get_pixel(opening.get_width()/2,80)
	assert(center.r>0.78 and center.g>0.6,"Swaddled child missing at center")
	print("PASS centered swaddle and gift choices")
	ui.endings=null
	ui.ledger=null
	var grid=GridContainer.new()
	grid.columns=6
	grid.size=root.get_visible_rect().size
	grid.add_theme_constant_override("h_separation",0)
	grid.add_theme_constant_override("v_separation",0)
	ui.visible=false
	root.add_child(grid)
	for key in ui.life.GIFTS:
		var icon=preload("res://gift_badge.gd").new()
		icon.key=key
		icon.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		icon.size_flags_vertical=Control.SIZE_EXPAND_FILL
		grid.add_child(icon)
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.gift-icons.png")==OK)
	grid.queue_free()
	ui.visible=true
	for i in range(3): ui.life.choose(i)
	ui.life.choose_mentor(6)
	ui.life.choose_friend(1)
	ui.life.promise(false)
	ui.depart()
	ui.render()
	for side in [false,true]:
		var stage=ui.content.get_node("BattleStage")
		stage.switch_side(side)
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		var img=root.get_texture().get_image()
		assert(img.save_png("res://.battle-%s.png"%("enemy" if side else "crew"))==OK)
		print("PASS battle ",stage.size," viewport ",img.get_size()," height ",ui.content.size.y)
	var initial=ui.state
	ui.state=ui.trip.fight()
	ui.state.actor=0
	ui.state.crew_roles=[-1,2]
	ui.state.hp[0]=ui.state.max_hp[0]-3
	ui.state.cover_bonus=2
	ui.state.hands=[["버티기","호위","응급 이송","닻 내리기"],[],["엄호","붕대"]]
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.guard-check.png")==OK)
	print("PASS guard ",ui.content.size)
	var preferences=ui.options.duplicate()
	ui.options.reduced=true
	ui.options.tips=true
	ui.state.actor=1
	ui.state.energy=3
	ui.state.weak=0
	ui.state.hands=[[],["회전 뒤꿈치차기","잽","강타","버티기"],["연막","엄호"]]
	ui.render()
	await process_frame
	for b in ui.content.find_children("*","Button",true,false):
		if b.get_meta("hand_slot",Vector2i(-1,-1))==Vector2i(1,0): b.grab_focus()
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.chain-focus.png")==OK)
	ui.options=preferences
	ui.state=initial
	var t=ui.trip
	ui.state.enemy=0
	t.victory(ui.state)
	for chapter in range(2,6):
		t.page="growth"
		if chapter!=4:
			t.advance(true)
			continue
		ui.Years.begin(t,true)
		var saved_boons=t.boons.duplicate(true)
		var saved_gold=t.gold
		var saved_talent=t.life.talent
		t.life.talent=92
		t.boons.fruits={0:"ember"}
		t.gold=30
		ui.Years.select_site(t,1)
		ui.Years.invest(t)
		ui.render()
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_png("res://.year-awakening.png")==OK)
		t.boons=saved_boons
		t.gold=saved_gold
		t.life.talent=saved_talent
		for site in [0,1,2,3]:
			if site in [1,2]: ui.Years.select_site(t,site)
			if site==3:
				for k in t.crew():
					ui.Years.select_site(t,1)
					ui.Years.choose(t,0)
			ui.render()
			await process_frame
			await process_frame
			RenderingServer.force_draw(false)
			assert(root.get_texture().get_image().save_png("res://.year-%d.png"%site)==OK)
			print("PASS year ",site," ",ui.content.size)
		ui.Years.reunite(t)
		ui.render()
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_png("res://.return-check.png")==OK)
		for k in t.crew(): ui.next_return(true)
		ui.render()
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_png("res://.drill-check.png")==OK)
		print("PASS drill ",ui.content.size)
		ui.state.enemy=0
		ui.Years.finish_duel(t,ui.state)
	t.relics=["대형 식탁","해적단 깃발","승선 명부"]
	for job in [0,2,3,4,5]:
		t.road[t.step]=["선술집"]
		t.enter("선술집")
		if job==0:
			t.candidates=[0,2,3,4]
			for selected in [false,true]:
				if selected: t.choose_recruit(0)
				ui.render()
				await process_frame
				await process_frame
				RenderingServer.force_draw(false)
				assert(root.get_texture().get_image().save_png("res://.inn-%s.png"%("deck" if selected else "offers"))==OK)
				print("PASS inn ",selected," ",ui.content.size)
			t.recruit_id=-1
		t.candidates=[job]
		t.choose_recruit(job)
		t.sign_on()
	t.step=11
	t.enter("보스")
	ui.state=t.fight()
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	var group=root.get_texture().get_image()
	assert(group.save_png("res://.battle-party.png")==OK)
	print("PASS group ",t.crew().size()," stage ",ui.content.get_node("BattleStage").size," height ",ui.content.size.y)
	ui.odds_panel=preload("res://odds_panel.gd").new()
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.weighted-check.png")==OK)
	print("PASS weighted ",ui.content.size)
	ui.odds_panel=null
	var c=ui.state
	c.enemy=floori(c.enemy_max*0.5)
	c.end_turn()
	c.actor=0
	c.energy=3
	c.hands[0]=["베기","강타","버티기","전투 준비"]
	c.hands[2]=["엄호","예비 탄환"]
	ui.render()
	ui.content.get_node("BattleStage").switch_side(true)
	ui.commit(ui.select_card.bind(0,0))
	var stage=ui.content.get_node("BattleStage")
	await process_frame
	await process_frame
	assert(stage.escort.visible and stage.escort.ratio==0.8)
	await create_timer(0.11).timeout
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.battle-impact.png")==OK)
	print("PASS visible strike and escort")
	t.page="map"
	t.step=1
	var original_links=t.links
	var original_chapter=t.chapter
	t.links={1:{"id":0,"branch":0,"chapter":2}}
	t.chapter=2
	t.road[1]=["인연"]
	t.enter("인연")
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.reunion-check.png")==OK)
	print("PASS reunion ",ui.content.size)
	t.page="map"
	t.links=original_links
	t.chapter=original_chapter
	t.road[1]=["사건"]
	t.enter("사건")
	for id in [24,34,44,54,65]:
		t.events=[id]
		ui.render()
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_png("res://.event-%d.png"%id)==OK)
		print("PASS event ",id," ",ui.content.size)
	t.page="map"
	t.page="reward"
	t.port="전투"
	t.offers=[[0,"속공"],[1,"받아넘기기"],[2,"물통"],[0,"각오"],[2,"빈틈 만들기"],[2,"비상식량"],[3,"돌풍"],[4,"응급 봉합"],[5,"조준 사격"],[6,"배식"]]
	for slot in [-1,0]:
		t.selected=slot
		ui.render()
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_png("res://.reward-%d.png"%slot)==OK)
		print("PASS reward ",slot," ",ui.content.size)
	t.selected=-1
	t.offers.clear()
	t.page="map"
	ui.toggle_crew()
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.crew-check.png")==OK)
	print("PASS crew ",ui.content.size)
	ui.toggle_crew()
	ui.inventory(0)
	t.reserve[0]=["강타","버티기","쌍격","연격","속공"]
	for slot in [-1,0]:
		t.bag_slot=slot
		ui.render()
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_png("res://.inventory-%d.png"%slot)==OK)
		print("PASS inventory ",slot," ",ui.content.size)
	t.bag_slot=-1
	t.page="map"
	t.road[1]=["보물"]
	t.cache_step=1
	t.enter("보물")
	t.stock=["은빛 나침반","삼색 신호기","탐사 수첩"]
	t.boons.fruit_offer="ember"
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.treasure-check.png")==OK)
	print("PASS treasure ",ui.content.size)
	t.boons.erase("fruit_offer")
	t.page="map"
	t.road[1]=["정비"]
	t.enter("정비")
	t.relics.append("교대 종")
	for k in t.crew(): t.health[k]-=k+5
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.camp-check.png")==OK)
	print("PASS camp ",ui.content.size)
	t.page="map"
	t.road[1]=["상점"]
	t.gold=55
	ui.life.gift="접이식 지도"
	t.enter("상점")
	t.stock=["은빛 나침반","삼색 신호기","탐사 수첩"]
	t.boons.wares=["물통"]
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.shop-check.png")==OK)
	print("PASS shop ",ui.content.size)
	ui.visible=false
	var relics=GridContainer.new()
	var relic_bounds=Rect2(Vector2.ZERO,Vector2(960,540))
	relics.columns=ceili(sqrt(t.Relics.CATALOG.size()*relic_bounds.size.aspect()))
	relics.size=relic_bounds.size
	relics.add_theme_constant_override("h_separation",0)
	relics.add_theme_constant_override("v_separation",0)
	root.add_child(relics)
	for key in t.Relics.CATALOG:
		var badge=preload("res://gift_badge.gd").new()
		badge.key=key
		badge.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		badge.size_flags_vertical=Control.SIZE_EXPAND_FILL
		relics.add_child(badge)
	await process_frame
	await process_frame
	assert(relics.get_child_count()==t.Relics.CATALOG.size())
	for item in relics.get_children():
		assert(relic_bounds.encloses(item.get_rect()),item.key)
		assert(item.size.x>=48 and item.size.y>=48,item.key)
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.relic-icons.png")==OK)
	print("PASS relic grid")
	relics.queue_free()
	var gallery=GridContainer.new()
	gallery.columns=6
	gallery.size=root.get_visible_rect().size
	root.add_child(gallery)
	var keys=t.Armory.WEAPONS.keys()+["귀향검"]
	for key in keys:
		var icon=preload("res://gift_badge.gd").new()
		icon.key=key
		icon.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		icon.size_flags_vertical=Control.SIZE_EXPAND_FILL
		gallery.add_child(icon)
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.weapon-icons.png")==OK)
	gallery.queue_free()
	ui.visible=true
	t.items.bag=keys.filter(func(key):return key not in t.items.gear)
	ui.select_holder(0)
	ui.render()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	assert(root.get_texture().get_image().save_png("res://.armory-check.png")==OK)
	print("PASS armory grid ",ui.content.size)
	ui.queue_free()
	quit()
