extends RefCounted
# Original room graph, persistent progress and traversal. World coordinates are local to each room.
const SHORE="shore"
const Weighmaster=preload("res://weighmaster.gd")
const SAVE_PATH="user://echoes_expedition_017.json"
const TEST_SAVE="user://echoes_expedition_017_test.json"
const BLUE=Color("#8ad9e6")
const GOLD=Color("#d4b98a")
const PALE=Color("#d6e1e6")
const ROOMS={
	"cistern":{"name":"THE CISTERN","width":960,"floor":310,"art":"cistern","map":Vector2(1,1),"ledges":[Rect2(245,258,155,15),Rect2(380,205,220,15),Rect2(465,105,200,15)],"doors":[{"p":Vector2(55,310),"to":"shore","arrival":Vector2(4350,284),"name":"Silent Nave"},{"p":Vector2(905,310),"to":"gallery","arrival":Vector2(70,310),"name":"Hydraulic Gallery"},{"p":Vector2(550,105),"to":"archive","arrival":Vector2(65,310),"name":"Memory Archive","need":"impulse"},{"p":Vector2(790,310),"to":"houses","arrival":Vector2(70,310),"name":"Lower houses","need":"restored"}]},
	"gallery":{"name":"HYDRAULIC GALLERY","width":1320,"floor":310,"art":"gallery","map":Vector2(2,1),"ledges":[Rect2(190,258,120,14),Rect2(360,218,190,15),Rect2(600,255,130,14),Rect2(825,252,110,15),Rect2(835,151,190,15),Rect2(1050,258,160,14)],"doors":[{"p":Vector2(55,310),"to":"cistern","arrival":Vector2(885,310),"name":"Cistern"},{"p":Vector2(1260,310),"to":"archive","arrival":Vector2(1115,310),"name":"Archive service passage","need":"shortcut"}]},
	"archive":{"name":"MEMORY ARCHIVE","width":1180,"floor":310,"art":"archive","map":Vector2(1,0),"ledges":[Rect2(200,255,130,14),Rect2(330,202,165,14),Rect2(490,100,175,14),Rect2(670,158,125,14),Rect2(850,205,170,14)],"doors":[{"p":Vector2(55,310),"to":"cistern","arrival":Vector2(550,105),"name":"Cistern upper access"},{"p":Vector2(1115,310),"to":"gallery","arrival":Vector2(1240,310),"name":"Gallery service passage","need":"shortcut"},{"p":Vector2(620,310),"to":"conduit","arrival":Vector2(70,310),"name":"Pressure conduit","need":"memory"}]},
	"conduit":{"name":"PRESSURE CONDUIT","width":1440,"floor":310,"art":"conduit","map":Vector2(2,0),"ledges":[Rect2(245,255,145,14),Rect2(395,202,160,14),Rect2(535,154,235,14),Rect2(845,248,150,14),Rect2(1095,201,165,14)],"doors":[{"p":Vector2(50,310),"to":"archive","arrival":Vector2(620,310),"name":"Memory Archive"},{"p":Vector2(1380,310),"to":"weighhouse","arrival":Vector2(70,310),"name":"Weighhouse"},{"p":Vector2(1170,201),"to":"cistern","arrival":Vector2(550,105),"name":"Pressure bypass","need":"field"}]},
	"weighhouse":{"name":"THE WEIGHHOUSE","width":1140,"floor":310,"art":"weighhouse","map":Vector2(3,0),"ledges":[Rect2(280,250,110,14),Rect2(500,242,120,14)],"doors":[{"p":Vector2(50,310),"to":"conduit","arrival":Vector2(1360,310),"name":"Pressure conduit"}]},
	"houses":{"name":"THE LOWER HOUSES","width":1180,"floor":310,"art":"houses","map":Vector2(0,0),"ledges":[Rect2(285,255,145,14),Rect2(460,215,160,14),Rect2(710,255,145,14),Rect2(910,205,170,14)],"doors":[{"p":Vector2(50,310),"to":"cistern","arrival":Vector2(790,310),"name":"Cistern"}]}
}
var lab
var room="shore"
var discovered={"shore":true}
var weigh
var weigh_defeated=false
var field=false
var field_ready=false
var bypass_open=false
var signal_found=false
var vessel=false
var vessel_open=false
const VESSEL_POS=Vector2(746,154)
var dash_time=0.0
var dash_count=0
var salvage=[]
var salvage_collected=0
var impulse=false
var impulse_ready=false
var impulse_count=0
var shortcut=false
var lattice=false
var lattice_open=false
var charge_time=0.0
var charge_flash=0.0
var lore={}
var lore_text=""
var lore_clock=0.0
var props={}
const LATTICE_POS=Vector2(976,151)
const LORE={
 "cistern":[Vector2(680,310),"Water marks / 01","We built the reservoirs to contain the rain. In the end the rain taught us how to live."],
 "gallery":[Vector2(242,258),"Pressure log / 02","The valves respond to a burden shared across chambers. No single vessel can carry the weight."],
 "archive":[Vector2(575,100),"A voice / 03","I was sent to measure the silence. I began to mistake my measurements for the truth."],
 "conduit":[Vector2(685,154),"Pressure record / 04","The regulator closed every valve to preserve the supply. The lower houses went dry while its reservoir filled."],
 "houses":[Vector2(530,215),"Last letter / 05","If the water ever returns, leave a light in the window. Someone may still be looking for the way home."]
}
var memory=false
var coherent_visits=0
var map_open=false
var transition=0.0
var title_clock=0.0
var checkpoint={"room":"shore","x":120.0,"y":284.0}
var shore_terrain=[]
var shore_ledges=[]
var enemies=[]
var defeated={}
var floor_jets=[460.0,700.0,930.0]
var receiver_charge=0.0
var room_clock=0.0
var seen_doors={}
var visited_shore={}
var visited_cells={}
var save_present=false
var checkpoint_data={}
var station_cooldown=0.0
var burst_time=0.0
var pulses=0
var area_stream:AudioStreamPlayer
var pressure_stream:AudioStreamPlayer
var restore_stream:AudioStreamPlayer
var creature_frames=[]
var backgrounds={}
var last_interaction=""
var draw_count=0
var test_path=""
func _init(owner):
	lab=owner
	weigh=Weighmaster.new(lab,self)
	shore_terrain=lab.terrain.duplicate(true);shore_ledges=lab.ledges.duplicate(true)
	save_present=FileAccess.file_exists(SAVE_PATH)
	for id in ROOMS:
		var path="res://assets/expedition/"+ROOMS[id].art+".png"
		if ResourceLoader.exists(path):backgrounds[id]=load(path)
	for name in ["door","station","impulse","memory","vent","pressure_terrain"]:
		var path="res://assets/expedition/"+name+".png"
		if ResourceLoader.exists(path):props[name]=load(path)
	for i in range(12):
		var path="res://assets/expedition/drifter_%02d.png"%i
		if ResourceLoader.exists(path):creature_frames.append(load(path))
	area_stream=AudioStreamPlayer.new();lab.add_child(area_stream)
	if ResourceLoader.exists("res://assets/expedition/depths.wav"):
		var stream:AudioStreamWAV=load("res://assets/expedition/depths.wav")
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD;stream.loop_end=int(stream.get_length()*stream.mix_rate)
		area_stream.stream=stream;area_stream.volume_db=-55
		if not lab.testing:area_stream.play()
	pressure_stream=_music_player("pressure_score")
	restore_stream=_music_player("restored_score")
func _music_player(name:String)->AudioStreamPlayer:
	var p=AudioStreamPlayer.new();lab.add_child(p)
	var path="res://assets/expedition/"+name+".wav"
	if ResourceLoader.exists(path):
		var stream:AudioStreamWAV=load(path);stream.loop_mode=AudioStreamWAV.LOOP_FORWARD;stream.loop_end=int(stream.get_length()*stream.mix_rate)
		p.stream=stream;p.volume_db=-55
		if not lab.testing:p.play()
	return p
func width()->float:
	return lab.WORLD if room==SHORE else float(ROOMS[room].width)
func name_for(id:String)->String:
	return "FALLEN SHORE / SILENT NAVE" if id==SHORE else ROOMS[id].name
func is_depth()->bool:return room!=SHORE
func clear_world():
	for body in lab.get_tree().get_nodes_in_group("world_collision"):
		body.collision_layer=0
		body.collision_mask=0
		body.queue_free()
	lab.terrain.clear();lab.ledges.clear()
	lab.shots.clear();lab.particles.clear();lab.energy_impacts.clear()
	lab.rain_splashes.clear();lab.armor_rain.clear()
func enter(id:String,p:Vector2):
	if id!=SHORE and not ROOMS.has(id):return
	clear_world()
	room=id;discovered[id]=true;room_clock=0;transition=.52;title_clock=2.8
	receiver_charge=0;enemies.clear();salvage.clear();dash_time=0;field_ready=field;map_open=false;lore_text="";charge_time=0
	if room==SHORE:
		for poly in shore_terrain:lab._ground_poly(poly)
		for r in shore_ledges:lab._ledge(r)
	else:
		var w=width()
		var floor_y=float(ROOMS[id].floor)
		lab._ground_poly(PackedVector2Array([Vector2(0,floor_y),Vector2(w,floor_y),Vector2(w,360),Vector2(0,360)]))
		for r in ROOMS[id].ledges:lab._ledge(r)
		if room=="gallery":
			_spawn("g1",Vector2(550,242),112,3)
			_spawn("g2",Vector2(1080,247),60,4)
		elif room=="archive":_spawn("a1",Vector2(805,152),75,4)
		elif room=="conduit":
			_spawn("c1",Vector2(440,263),105,4)
			_spawn("c2",Vector2(1090,263),78,5)
		elif room=="weighhouse":weigh.reset(weigh_defeated)
	lab.actor.position=p-Vector2(0,.2);lab.actor.velocity=Vector2.ZERO
	lab.camera_x=clampf(p.x-285,0,width()-lab.W);lab.weather_camera=lab.camera_x
	lab.coyote=0;lab.buffer=0;lab.land=0;lab.fire_pose=0;lab.recoil=0;lab.shield=false;lab.shield_release=0;lab.muzzle_flash=0
	lab.gait_moving=false;lab.flip_active=false;impulse_ready=false
	lab.shelter=1 if is_depth() else smoothstep(2790.0,3100.0,p.x)
	coherent_visits+=1
func _spawn(id:String,p:Vector2,radius:float,hp:int):
	if defeated.get(id,false):return
	enemies.append({"id":id,"base":p,"p":p,"radius":radius,"hp":hp,"max":hp,"t":0.0,"mode":"drift","flash":0.0,"clock":0.0})
func unlocked(d:Dictionary)->bool:
	match d.get("need",""):
		"impulse":return impulse
		"shortcut":return shortcut
		"resonance":return lab.resonance
		"memory":return memory
		"field":return bypass_open
		"restored":return weigh_defeated
	return true
func doors()->Array:
	if room==SHORE:return [{"p":Vector2(4430,284),"to":"cistern","arrival":Vector2(75,310),"name":"Depths beneath the nave","need":"resonance"}]
	return ROOMS[room].doors
func stations()->Array:
	if room==SHORE:return [Vector2(120,284),Vector2(3015,284)]
	if room=="cistern":return [Vector2(140,310)]
	if room=="archive":return [Vector2(145,310)]
	if room=="weighhouse":return [Vector2(145,310)]
	if room=="houses":return [Vector2(145,310),Vector2(1060,310)]
	return []
func notice(t:String):
	lab.note=t;lab.note_time=4.0
func interact()->bool:
	if transition>.10:return false
	var p:Vector2=lab.actor.position
	if room=="houses" and p.distance_to(Vector2(988,205))<35 and lab.ground and not signal_found:
		lab._begin_dialogue("lower_signal");last_interaction="signal";return true
	for d in doors():
		if p.distance_to(d.p)<31 and lab.ground:
			seen_doors[room+":"+d.to]=true
			if not unlocked(d):
				notice("The passage is sealed." if d.get("need","")!="impulse" else "The upper passage is beyond the suit's reach.")
				last_interaction="locked"
				return true
			enter(d.to,d.arrival);last_interaction="door";lab.sfx("shield_open",-12,.75);return true
	if LORE.has(room):
		var log=LORE[room]
		if p.distance_to(log[0])<32 and lab.ground:
			lore[room]=true;lore_text=log[1]+"\n"+log[2];lore_clock=0;lab.actor.velocity=Vector2.ZERO;last_interaction="log";return true
	for station in stations():
		if p.distance_to(station)<32 and lab.ground:
			if station_cooldown<=0:
				lab.player_hp=lab.max_integrity;lab.shield_charge=100
				checkpoint={"room":room,"x":station.x,"y":station.y}
				var written=save();station_cooldown=1.2;last_interaction="save"
				if written:notice("Anchor recorded. Suit integrity restored.")
				lab.sfx("anchor",-8)
			return true
	return false
func update(dt:float):
	transition=maxf(0,transition-dt);title_clock=maxf(0,title_clock-dt);station_cooldown=maxf(0,station_cooldown-dt);burst_time=maxf(0,burst_time-dt);charge_flash=maxf(0,charge_flash-dt)
	# Discover in proximity, not on first map render.
	for d in doors():
		if lab.actor.position.distance_to(d.p)<125:seen_doors[room+":"+d.to]=true
	if room==SHORE:
		visited_shore[str(int(lab.actor.position.x/320))]=true
		return
	visited_cells[room+":"+str(int(lab.actor.position.x/160))+":"+str(int(lab.actor.position.y/110))]=true
	room_clock+=dt
	if room=="conduit" and vessel_open and not vessel and lab.actor.position.distance_to(VESSEL_POS)<28:
		vessel=true;lab.max_integrity+=20;lab.player_hp=lab.max_integrity
		lab._burst(VESSEL_POS-Vector2(0,30),GOLD,35,90);notice("VESSEL RECEIVED  |  Suit integrity expanded.")
		lab.presentation.acquire("VESSEL","A preserved reserve expands the capacity of your suit by twenty integrity.","PASSIVE  •  permanent expansion","memory")
	if room=="conduit" and field and not bypass_open and dash_time>0 and lab.actor.position.distance_to(Vector2(1100,220))<65:
		bypass_open=true;lab._burst(Vector2(1100,220),BLUE,30,100);notice("Pressure bypass aligned. The upper hatch is now open.");lab.sfx("impact",-7,.7)
	if room=="weighhouse":
		weigh.update(dt)
		if weigh_defeated and not field and lab.dialogue_kind=="" and lab.actor.position.distance_to(Vector2(1020,310))<36:
			field=true;field_ready=true;lab.shield_charge=100;lab.player_hp=lab.max_integrity
			lab._burst(Vector2(1020,275),BLUE,45,110);lab.sfx("shield_sfx",-5,.65)
			notice("DRIFT RECEIVED  |  V / R3 in the air for a directional field burst.")
			lab.presentation.acquire("DRIFT","A directional burst suspends your descent and carries the suit across a gap.","V / R3  •  while airborne","reserve")
	for i in range(salvage.size()-1,-1,-1):
		var q=salvage[i];q.age+=dt
		var target:Vector2=lab.actor.position+Vector2(0,-25)
		if q.p.distance_to(target)<125:q.p=q.p.move_toward(target,dt*160)
		if q.p.distance_to(target)<17:
			lab.player_hp=mini(lab.max_integrity,lab.player_hp+12);lab.shield_charge=minf(100,lab.shield_charge+8);salvage_collected+=1
			lab.sfx("anchor",-18,1.5);salvage.remove_at(i)
		elif q.age>15:salvage.remove_at(i)
	for e in enemies:
		e.flash=maxf(0,e.flash-dt);e.t+=dt;e.clock+=dt
		if e.mode=="drift":
			e.p=e.base+Vector2(sin(e.t*.78)*e.radius,sin(e.t*1.8)*14) if e.id!="c2" else e.base+Vector2(sin(e.t*.57)*e.radius,0)
			if e.clock>2.0 and e.p.distance_to(lab.actor.position+Vector2(0,-32))<310:
				e.mode="warn";e.clock=0.0;lab.sfx("custodian_charge",-17,1.5)
		elif e.mode=="warn" and e.clock>.65:
			e.mode="recover";e.clock=0.0
			var direction=(lab.actor.position+Vector2(0,-32)-e.p).normalized()
			for i in range(1 if e.id=="c2" else (2 if e.id!="g2" else 3)):
				var angle=0.0 if e.id=="c2" else (i-(.5 if e.id!="g2" else 1.0))*.24
				lab.shots.append({"p":e.p,"v":direction.rotated(angle)*(250 if e.id=="c2" else 190),"life":3.0,"hostile":true,"depth_enemy":e.id,"age":0.0,"travel":0.0})
				pulses+=1
			lab.sfx("shot",-16,.8)
		elif e.mode=="recover" and e.clock>1.0:e.mode="drift";e.clock=0.0
		if e.p.distance_to(lab.actor.position+Vector2(0,-28))<26:lab._hurt(10)
	if room=="gallery":
		for i in range(floor_jets.size()):
			var p=floor_jets[i]
			var cycle=fposmod(room_clock+i*1.38,4.2)
			if cycle>=1.05 and cycle-dt<1.05 and absf(lab.actor.position.x-p)<180:lab.sfx("charge_release",-22,1.7)
			if cycle>1.05 and cycle<1.68 and absf(lab.actor.position.x-p)<17 and lab.actor.position.y>246:
				lab._hurt(14)
		if lattice_open and not lattice and lab.actor.position.distance_to(LATTICE_POS)<35:
			lattice=true;lab.shield_charge=100;lab._burst(LATTICE_POS-Vector2(0,25),BLUE,35,90)
			notice("LATTICE RECEIVED  |  Shield reflections consume half the charge.")
			lab.presentation.acquire("LATTICE","The field recycles incoming force. Reflections now consume half the energy.","PASSIVE  •  permanently fitted","lattice")
			lab.sfx("shield_sfx",-7,.8)
		if not impulse and defeated.get("g2",false) and lab.actor.position.distance_to(Vector2(1140,310))<30:
			impulse=true;impulse_ready=true;burst_time=.6;lab._burst(lab.actor.position-Vector2(0,30),BLUE,45,105)
			lab.sfx("shield_sfx",-5,.8);notice("IMPULSE RECEIVED  |  Press jump again in the air.")
			lab.presentation.acquire("IMPULSE","The suit stores a second upward impulse after leaving the ground.","SPACE / A  •  press again in the air","impulse")
	elif room=="archive":
		# The archive responds to sustained field contact after its guardian is cleared.
		var near=lab.actor.position.distance_to(Vector2(920,205))<36
		if not memory and defeated.get("a1",false) and near and lab.shield:
			receiver_charge=minf(1.0,receiver_charge+dt*.85)
			if receiver_charge>=1:
				memory=true;shortcut=true;lab.max_integrity+=20;lab.player_hp=lab.max_integrity
				lab.sfx("shield_sfx",-7,.58);lab._burst(Vector2(920,170),GOLD,48,110)
				notice("MEMORY RESTORED  |  Hold Q / LB, release for a charged discharge.")
				lab.presentation.acquire("MEMORY CORE","An expanded integrity reserve and a charged cannon discharge.","HOLD Q / LB  •  release to fire","memory")
		elif not memory:receiver_charge=maxf(0,receiver_charge-dt*.7)
func reflect_target(s:Dictionary)->Vector2:
	if s.get("weigh",false):return Weighmaster.CORE
	for e in enemies:
		if e.id==s.get("depth_enemy",""):return e.p
	return s.p-s.v.normalized()*100
func hit(s:Dictionary)->bool:
	if room=="conduit" and not vessel_open and s.p.distance_to(VESSEL_POS-Vector2(0,43))<24:
		if s.get("charged",false):
			vessel_open=true;lab._burst(s.p,GOLD,32,95);lab.sfx("impact",-7,.8);notice("The sealed reserve opens.")
		else:lab._burst(s.p,BLUE,4,40)
		return true
	if room=="weighhouse" and weigh.hit(s):return true
	if room=="gallery" and not lattice_open and s.p.distance_to(LATTICE_POS-Vector2(0,51))<26:
		if s.get("charged",false):
			lattice_open=true;lab._burst(s.p,GOLD,40,115);lab.sfx("impact",-5,.7)
			notice("The sealed lattice fractures.")
		else:
			lab._burst(s.p,Color("#7c858b"),4,45)
		return true
	for i in range(enemies.size()-1,-1,-1):
		var e=enemies[i]
		if s.p.distance_to(e.p)<24:
			if e.id=="c2" and e.mode!="recover" and not s.get("charged",false) and not s.get("reflected",false):
				lab._burst(s.p,BLUE,5,40);return true
			e.hp-=3 if s.get("charged",false) else (2 if s.has("depth_enemy") else 1);e.flash=.18
			lab._burst(s.p,GOLD,8,70);lab.sfx("impact",-11)
			if e.hp<=0:
				defeated[e.id]=true;enemies.remove_at(i);lab._burst(e.p,BLUE,25,85)
				if room=="conduit":salvage.append({"p":e.p,"age":0.0})
				else:lab.player_hp=mini(lab.max_integrity,lab.player_hp+12)
				if e.id=="g2":notice("The current has stilled. Something remains ahead.")
			return true
	return false
func apply_air_impulse()->bool:
	if not impulse or not impulse_ready:return false
	impulse_ready=false;impulse_count+=1;burst_time=.35
	lab.actor.velocity.y=-330;lab.buffer=0;lab.coyote=0;lab.jump_anim=0;lab.descent_progress=0;lab.flip_active=false
	lab._burst(lab.actor.position+Vector2(0,-5),BLUE,24,125)
	lab.sfx("jump_foley",-7,1.35);return true
func audio(dt:float):
	if lab.testing:return
	var combat=room=="weighhouse" and weigh.active()
	var restored=room in ["conduit","weighhouse","houses"] and weigh_defeated
	var a=1-exp(-2.1*dt)
	var duck=8.0 if lab.dialogue_kind!="" else 0.0
	area_stream.volume_db=lerpf(area_stream.volume_db,-16.0-duck if is_depth() and not combat and not restored else -55.0,a)
	pressure_stream.volume_db=lerpf(pressure_stream.volume_db,-12.0-duck if combat else -55.0,a)
	restore_stream.volume_db=lerpf(restore_stream.volume_db,-17.0-duck if restored else -55.0,a)
	
func snapshot()->Dictionary:
	return {"version":1,"signal_found":signal_found,"vessel":vessel,"vessel_open":vessel_open,"bypass_open":bypass_open,"field":field,"weigh_defeated":weigh_defeated,"checkpoint":checkpoint.duplicate(true),"discovered":discovered.duplicate(true),"impulse":impulse,"shortcut":shortcut,"memory":memory,"lattice":lattice,"lattice_open":lattice_open,"lore":lore.duplicate(true),"defeated":defeated.duplicate(true),"seen_doors":seen_doors.duplicate(true),"visited_shore":visited_shore.duplicate(true),"visited_cells":visited_cells.duplicate(true),"resonance":lab.resonance,"shore_cache":lab.shore_cache,"relay_quiet":lab.relay_quiet,"chapter_entered":lab.chapter_entered,"boss_defeated":lab.boss_defeated,"enemy_defeated":lab.enemy_defeated,"relic_taken":lab.relic_taken,"max_integrity":lab.max_integrity}
func valid(data)->bool:
	if not data is Dictionary or data.get("version",0)!=1:return false
	var c=data.get("checkpoint",{})
	if not c is Dictionary:return false
	var id=c.get("room","")
	if id!=SHORE and not ROOMS.has(id):return false
	if not c.get("x") is float and not c.get("x") is int:return false
	if not c.get("y") is float and not c.get("y") is int:return false
	var upper=lab.WORLD if id==SHORE else ROOMS[id].width
	if c.x<20 or c.x>upper-20 or c.y<40 or c.y>320:return false
	var allowed=[Vector2(120,284),Vector2(3015,284)] if id==SHORE else ([Vector2(140,310)] if id=="cistern" else ([Vector2(145,310)] if id in ["archive","weighhouse"] else ([Vector2(145,310),Vector2(1060,310)] if id=="houses" else [])))
	var at_anchor=false
	for p in allowed:
		if Vector2(c.x,c.y).distance_to(p)<2:at_anchor=true
	if not at_anchor:return false
	if id!=SHORE and (not data.get("resonance",false) or not data.get("boss_defeated",false)):return false
	for key in ["signal_found","vessel","vessel_open","bypass_open","field","weigh_defeated","impulse","shortcut","memory","lattice","lattice_open","resonance","shore_cache","relay_quiet","chapter_entered","boss_defeated","enemy_defeated","relic_taken"]:
		if not data.get(key,false) is bool:return false
	if data.get("memory",false) and not data.get("impulse",false):return false
	if data.get("field",false) and not data.get("weigh_defeated",false):return false
	if data.get("vessel",false) and not data.get("vessel_open",false):return false
	if data.get("bypass_open",false) and not data.get("field",false):return false
	if id in ["conduit","weighhouse","houses"] and not data.get("memory",false):return false
	if id=="houses" and not data.get("weigh_defeated",false):return false
	for key in ["discovered","defeated","seen_doors","visited_shore","visited_cells","lore"]:
		if not data.get(key,{}) is Dictionary:return false
	return true
func save()->bool:
	checkpoint_data=snapshot()
	if lab.testing and test_path=="":return true
	var path=test_path if test_path!="" else SAVE_PATH
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify(checkpoint_data));f.flush();f.close()
	var result=DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))
	if result==OK:save_present=true;return true
	notice("Anchor retained for this session, but disk write failed.")
	return false
func load_slot()->bool:
	var path=test_path if test_path!="" else SAVE_PATH
	var f=FileAccess.open(path,FileAccess.READ)
	if f==null:return false
	var parser=JSON.new();var result=parser.parse(f.get_as_text());f.close()
	if result!=OK:return false
	var data=parser.data
	if not valid(data):return false
	checkpoint_data=data;restore(data);return true
func restore(data:Dictionary):
	checkpoint=data.checkpoint.duplicate(true)
	signal_found=data.get("signal_found",false);vessel=data.get("vessel",false);vessel_open=data.get("vessel_open",false);bypass_open=data.get("bypass_open",false);field=data.get("field",false);weigh_defeated=data.get("weigh_defeated",false)
	discovered=data.get("discovered",{"shore":true}).duplicate(true)
	defeated=data.get("defeated",{}).duplicate(true)
	seen_doors=data.get("seen_doors",{}).duplicate(true);visited_shore=data.get("visited_shore",{}).duplicate(true);visited_cells=data.get("visited_cells",{}).duplicate(true)
	impulse=data.get("impulse",false);shortcut=data.get("shortcut",false);memory=data.get("memory",false);lattice=data.get("lattice",false);lattice_open=data.get("lattice_open",false);lore=data.get("lore",{}).duplicate(true)
	lab.resonance=data.get("resonance",false);lab.shore_cache=data.get("shore_cache",false);lab.relay_quiet=data.get("relay_quiet",false);lab.target_hp=0 if lab.relay_quiet else 4;lab.chapter_entered=data.get("chapter_entered",false)
	lab.boss_defeated=data.get("boss_defeated",false);lab.boss_intro_seen=lab.boss_defeated
	lab.boss_hp=0 if lab.boss_defeated else 3;lab.boss_withdraw=1.0 if lab.boss_defeated else 0.0
	lab.boss_state="guard";lab.boss_clock=0;lab.boss_reflected=0;lab.boss_blocked=0;lab.dialogue_kind=""
	lab.enemy_defeated=data.get("enemy_defeated",false);lab.enemy_hp=0 if lab.enemy_defeated else 5;lab.relic_taken=data.get("relic_taken",false)
	lab.max_integrity=100+(20 if memory else 0)+(20 if vessel else 0);lab.player_hp=lab.max_integrity;lab.shield_charge=100
	lab.narrative_stage=3 if lab.chapter_entered else 0;lab.finish=lab.chapter_entered;lab.chapter_complete=lab.boss_defeated
	enter(checkpoint.room,Vector2(checkpoint.x,checkpoint.y))
func respawn():
	if not checkpoint_data.is_empty():restore(checkpoint_data)
	else:
		# If no anchor has been recorded below, preserve earned abilities and return to cistern.
		lab.player_hp=lab.max_integrity;lab.shield_charge=100
		enter("cistern",Vector2(140,310))
	lab.hurt_timer=1.6;notice("Signal reacquired at the last anchor.")
func new_run():
	signal_found=false;vessel=false;vessel_open=false;field=false;field_ready=false;bypass_open=false;weigh_defeated=false;room=SHORE;discovered={"shore":true};impulse=false;impulse_ready=false;shortcut=false;memory=false;lattice=false;lattice_open=false;lore={};defeated={};seen_doors={};visited_shore={};visited_cells={};checkpoint_data={}
	checkpoint={"room":"shore","x":120.0,"y":284.0};map_open=false;lab.max_integrity=100
	enter(SHORE,Vector2(120,284))
func _door_sprite(p:Vector2,active:bool,known:bool=true):
	if props.has("door"):
		lab.draw_texture_rect(props["door"],Rect2(p-Vector2(27,82),Vector2(54,82)),false,Color.WHITE if active else Color(.64,.56,.47))
		if active:lab._glow(p-Vector2(0,32),19,.35)
		return
	# In-world portal masonry, inset and emissive seam.
	var c=BLUE if active else Color("#756652")
	var verts=PackedVector2Array([p+Vector2(-19,1),p+Vector2(-19,-50),p+Vector2(-12,-63),p+Vector2(0,-70),p+Vector2(12,-63),p+Vector2(19,-50),p+Vector2(19,1)])
	lab.draw_colored_polygon(verts,Color("#20313c"))
	lab.draw_polyline(verts,Color("#617982"),2.0)
	lab.draw_rect(Rect2(p+Vector2(-13,-50),Vector2(26,50)),Color("#070f18"))
	for i in range(6):
		lab.box(p.x-19,p.y-9-i*8,4,4,Color("#47606a"))
		lab.box(p.x+15,p.y-9-i*8,4,4,Color("#47606a"))
	lab.box(p.x-8,p.y-48,16,2,c)
	lab.box(p.x-1,p.y-42,2,35,Color(c,.55+.2*sin(lab.time*3)))
	if active:lab._glow(p-Vector2(0,25),22,.34)
func _station_sprite(p:Vector2):
	if props.has("station"):
		lab.draw_texture_rect(props["station"],Rect2(p-Vector2(16,60),Vector2(32,60)),false)
		lab._glow(p-Vector2(0,45),20,.36+.1*sin(lab.time*2.4))
		return
	var v=PackedVector2Array([p+Vector2(-19,0),p+Vector2(-13,-17),p+Vector2(-11,-41),p+Vector2(-4,-49),p+Vector2(5,-49),p+Vector2(12,-35),p+Vector2(14,-16),p+Vector2(19,0)])
	lab.draw_colored_polygon(v,Color("#263643"))
	lab.draw_polyline(v,Color("#738988"),1)
	for i in range(6):lab.box(p.x-6+i*2,p.y-12,1,6,Color("#64726c"))
	lab.draw_arc(p-Vector2(0,34),9,0,TAU,24,GOLD,1,false)
	lab._glow(p-Vector2(0,34),22,.47+.1*sin(lab.time*2.5))
	lab.draw_circle(p-Vector2(0,34),3,GOLD)
func draw_shore(cx:float):
	for d in doors():
		var p:Vector2=d.p-Vector2(cx,0)
		if p.x>=-45 and p.x<=685:
			_door_sprite(p,unlocked(d))
			if lab.actor.position.distance_to(d.p)<70:lab.label("E / Y  DESCEND" if unlocked(d) else "SEALED",p.x-30,p.y-78,9,PALE)
	for station in stations():
		var p:Vector2=station-Vector2(cx,0)
		if p.x>-30 and p.x<670:
			_station_sprite(p)
			if lab.actor.position.distance_to(station)<48:lab.label("E / Y  ANCHOR",p.x-35,p.y-57,9,GOLD)
	if transition>0:lab.draw_rect(Rect2(0,0,640,360),Color(.015,.024,.035,smoothstep(0.0,.52,transition)))
func _terrain(cx:float):
	var t:Texture2D=lab.textures["ground_ruins"]
	var w=width()
	var floor_y=float(ROOMS[room].floor)
	# Irregular floor silhouette, texture UV tied to world position.
	var verts=PackedVector2Array();var uv=PackedVector2Array()
	var start=maxf(0,cx-8);var end=minf(w,cx+648)
	var pieces=maxi(1,int((end-start)/7))
	for i in range(pieces+1):
		var x=lerpf(start,end,float(i)/pieces)
		verts.append(Vector2(x-cx,floor_y+sin(x*.22)*1.2+sin(x*.83)*1.15));uv.append(Vector2(x/w,0))
	verts.append(Vector2(end-cx,360));verts.append(Vector2(start-cx,360));uv.append(Vector2(end/w,1));uv.append(Vector2(start/w,1))
	lab.draw_polygon(verts,PackedColorArray([Color("#a8b7be") if room!="archive" else Color("#c8baa1")]),uv,t)
	if room in ["conduit","weighhouse","houses"] and props.has("pressure_terrain"):
		var tint=Color("#a0b5b7") if room=="conduit" else (Color("#c7af8b") if room=="weighhouse" else Color("#b9c6a4"))
		for i in range(ceili(w/430.0)):
			var start_x=i*430.0
			if start_x+430<cx or start_x>cx+640:continue
			lab.draw_texture_rect(props["pressure_terrain"],Rect2(start_x-cx,floor_y-5,430,55),false,tint)
	# Recessed structural buttresses make the platforms part of the ruins rather than floating slabs.
	# They are deliberately darker than the collision layer and read as background architecture.
	for r in lab.ledges:
		if r.end.x-cx<0 or r.position.x-cx>640:continue
		for j in range(2 if r.size.x>150 else 1):
			var px=r.position.x+r.size.x*(.27+.48*j)-cx
			var base_y=r.position.y+12
			var height=maxf(0,floor_y-base_y)
			if height>0:
				var pw=17.0 if room=="gallery" else 25.0
				var tint=Color(.27,.40,.45,.85) if room!="archive" else Color(.36,.33,.27,.86)
				var offset=fposmod(r.position.x*7+j*127,t.get_width()-100.0)
				lab.draw_texture_rect_region(t,Rect2(px-pw/2,base_y,pw,height),Rect2(offset,0,100,t.get_height()),tint)
				lab.draw_rect(Rect2(px-pw/2-5,base_y,pw+10,6),Color("#364a53") if room!="archive" else Color("#504b40"))
	for r in lab.ledges:
		if r.end.x-cx<0 or r.position.x-cx>640:continue
		if not lab.rock_variants.is_empty():
			var count=ceili(r.size.x/35.0)
			var base:Texture2D=lab.rock_variants[int(r.position.x)%lab.rock_variants.size()]
			lab.draw_texture_rect(base,Rect2(r.position-Vector2(cx+3,3),Vector2(r.size.x+6,28)),false,Color("#a7b6bd"))
			for i in range(count):
				var rock:Texture2D=lab.rock_variants[(i+int(r.position.x))%lab.rock_variants.size()]
				lab.draw_texture_rect(rock,Rect2(r.position+Vector2(i*r.size.x/count-cx-3,-4-(i%3)),Vector2(38,20+2*(i%4))),false,Color("#bdc9ce"))
	for i in range(0,int(w),37):
		var xx=float(i)+fposmod(i*1.43,12)
		if xx-cx< -28 or xx-cx>670:continue
		var rock:Texture2D=lab.rock_variants[(i/37)%lab.rock_variants.size()]
		lab.draw_texture_rect(rock,Rect2(xx-cx-8,floor_y-5,19+float(i%23),17),false,Color("#657f85"))
func draw(cx:float):
	draw_count+=1
	var t:Texture2D=backgrounds.get(room)
	if t:
		var h=float(t.get_height());var sw=h*640.0/360.0
		var offset=maxf(0,t.get_width()-sw)*lerpf(.07,.93,clampf(cx/maxf(1,width()-640),0,1))
		lab.draw_texture_rect_region(t,Rect2(0,0,640,360),Rect2(offset,0,sw,h),Color("#c1d0d6") if room!="archive" else Color.WHITE)
	else:lab.draw_rect(Rect2(0,0,640,360),Color("#10242e"))
	# Floating motes are spatially coherent, not attached to camera.
	for i in range(92):
		var x=fposmod(float(i*137)+sin(lab.time*.3+i)*16,width())-cx
		var y=fposmod(float(i*53)-lab.time*(1.9+i%4*.8),320.0)
		if x>=0 and x<640:
			var c=Color(.48,.83,.86,.21+.15*sin(lab.time+i)) if room!="archive" else Color(.91,.78,.48,.2+.12*sin(lab.time+i))
			lab.box(x,y,.6+(i%3)*.4,.6+(i%3)*.4,c)
	if room in ["conduit","weighhouse","houses"] and weigh_defeated:
		lab.draw_rect(Rect2(0,0,640,360),Color(.94,.62,.30,.045))
		for i in range(44):
			var xx=fposmod(float(i*101)+room_clock*24,width())-cx
			if xx>=0 and xx<=640:lab.box(xx,296+(i%5)*2,12+(i%9),1,Color(.72,.83,.67,.25))
	if room!="archive":
		for i in range(46):
			var wx=fposmod(float(i*113)+lab.time*6*(1+i%3),width())-cx
			var yy=282+float((i*17)%20)
			if wx>=0 and wx<640:
				var a=.06+.09*(.5+.5*sin(lab.time*2+i))
				lab.box(wx,yy,6+(i%11),.65,Color(.35,.78,.86,a))
	_terrain(cx)
	for station in stations():
		var p:Vector2=station-Vector2(cx,0);_station_sprite(p)
		if lab.actor.position.distance_to(station)<48:lab.label("E / Y  ANCHOR",p.x-35,p.y-58,9,GOLD)
	for d in doors():
		var p:Vector2=d.p-Vector2(cx,0)
		_door_sprite(p,unlocked(d))
		if lab.actor.position.distance_to(d.p)<70:
			lab.label("E / Y  "+d.name if unlocked(d) else "SEALED  /  "+d.name,p.x-42,p.y-79,9,PALE)
	if room=="gallery":
		for i in range(floor_jets.size()):
			var p=Vector2(floor_jets[i]-cx,310)
			var cycle=fposmod(room_clock+i*1.38,4.2)
			if props.has("vent"):lab.draw_texture_rect(props["vent"],Rect2(p-Vector2(16,4),Vector2(32,8)),false)
			else:lab.box(p.x-10,p.y-3,20,6,Color("#344c57"))
			if cycle<1.05:
				for j in range(4):lab.box(p.x-7+j*4,p.y-6,2,2,Color(1,.65,.32,.4+.4*sin(cycle*8+j)))
			elif cycle<1.68:
				for j in range(22):
					var phase=fposmod(cycle*7+j*.18,1.0)
					var y=p.y-phase*76
					var x=p.x+sin(j*3.1+room_clock*9)*9*(1-phase*.5)
					lab.box(x,y,2+(j%3),6+(j%5),Color(.51,.86,.95,(1-phase)*.65))
				lab._glow(p-Vector2(0,34),20,.4)
		if not impulse:_relic(Vector2(1140-cx,310),defeated.get("g2",false),BLUE)
		if not lattice:
			var p=LATTICE_POS-Vector2(cx,0)
			_relic(p,lattice_open,BLUE)
			if not lattice_open:
				lab.draw_rect(Rect2(p-Vector2(25,68),Vector2(50,68)),Color(.08,.13,.17,.72))
				for j in range(5):
					lab.draw_line(p+Vector2(-24+j*11,-65),p+Vector2(-24+j*11,0),Color("#7a7770"),2,false)
				if lab.actor.position.distance_to(LATTICE_POS)<90:lab.label("A brittle lattice seal",p.x-46,p.y-73,9,GOLD)
	if room=="archive":
		_relic(Vector2(920-cx,205),defeated.get("a1",false),GOLD,receiver_charge)
		if not memory and defeated.get("a1",false) and lab.actor.position.distance_to(Vector2(920,205))<70:lab.label("HOLD SHIELD",885-cx,126,9,PALE)
		if memory:
			lab._glow(Vector2(920-cx,160),57,.32)
			lab.label("MEMORY RESTORED",855-cx,145,10,GOLD)
	if LORE.has(room):
		var log=LORE[room]
		var p:Vector2=log[0]-Vector2(cx,0)
		lab.box(p.x-7,p.y-19,14,19,Color("#38505a"))
		lab.box(p.x-4,p.y-16,8,6,GOLD if lore.has(room) else BLUE)
		if lab.actor.position.distance_to(log[0])<45:lab.label("E / Y  RECORD",p.x-37,p.y-26,9,PALE)
	for e in enemies:
		var p:Vector2=e.p-Vector2(cx,0)
		if p.x< -50 or p.x>690:continue
		if not creature_frames.is_empty():
			var t2:Texture2D=creature_frames[int(e.t*(12 if e.mode=="drift" else 8))%creature_frames.size()]
			lab.draw_texture_rect(t2,Rect2(p-Vector2(38,21),Vector2(76,42)),false,Color(1.5,1.4,1.2) if e.flash>0 else (Color("#d5c7a5") if e.id in ["a1","c2"] else Color.WHITE))
		if e.mode=="warn":
			lab._glow(p,15+e.clock*26,.55+.3*sin(e.clock*25))
			lab.draw_arc(p,20+e.clock*13,0,TAU,32,Color(GOLD,.8),1,false)
		if lab.actor.position.distance_to(e.p)<220:
			lab.box(p.x-16,p.y-29,32,2,Color("#1a2930"));lab.box(p.x-16,p.y-29,32.0*e.hp/e.max,2,GOLD)
	if room=="houses":
		var signal_pos=Vector2(988-cx,205)
		_relic(signal_pos,true,GOLD,1.0 if signal_found else 0.0)
		if not signal_found and lab.actor.position.distance_to(Vector2(988,205))<65:lab.label("E / Y  LISTEN",signal_pos.x-34,129,10,GOLD)
		for i in range(10):
			var xx=70+i*113-cx
			if xx>=0 and xx<640:lab._glow(Vector2(xx,236+sin(i)*18),13,.25+.08*sin(lab.time*.7+i))
	if room=="conduit":
		if not vessel:
			var vp=VESSEL_POS-Vector2(cx,0)
			_relic(vp,vessel_open,GOLD)
			if not vessel_open:
				lab.draw_rect(Rect2(vp-Vector2(22,57),Vector2(44,55)),Color(.08,.13,.17,.68))
				for i in range(5):lab.draw_line(vp+Vector2(-20+i*10,-57),vp+Vector2(-20+i*10,-2),Color("#687c83"),1.5,false)
				if lab.actor.position.distance_to(VESSEL_POS)<100:lab.label("SEALED RESERVE",vp.x-43,vp.y-62,9,GOLD)
		var vane=Vector2(1100-cx,220)
		for j in range(6):
			lab.box(vane.x-7+j*3,vane.y-30,2,60,Color(BLUE,.4 if bypass_open else .17+.13*sin(lab.time*6+j)))
		lab._glow(vane,26,.38 if bypass_open else .16)
		if lab.actor.position.distance_to(Vector2(1100,220))<120 and field and not bypass_open:lab.label("V / R3  THROUGH THE VANE",1005-cx,172,10,GOLD)
	if room=="weighhouse":
		weigh.draw(cx)
		if weigh_defeated and not field:_relic(Vector2(1020-cx,310),true,BLUE)
	for q in salvage:
		var p:Vector2=q.p-Vector2(cx,sin(q.age*4)*3)
		lab._glow(p,12,.45);lab.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-6),p+Vector2(5,0),p+Vector2(0,6),p+Vector2(-5,0)]),GOLD)
	# Reuse the actual animated cannon and shield VFX, not substitutes.
	for s in lab.shots:
		var p:Vector2=s.p-Vector2(cx,0)
		var frame=int(s.get("age",0.0)*36)%12
		var clip=maxi(0,172-roundi(float(s.get("travel",0))*lab.FX_DENSITY)-8)
		if not s.hostile:lab._glow(p,24,.62)
		lab._draw_energy("hostile" if s.hostile else "bolt",frame,p,s.v.angle(),1,clip,Color(1.0,1.0,.6) if s.get("charged",false) else Color.WHITE)
	for e in lab.energy_impacts:lab._draw_energy("impact",lab._fx_frame(e.age/lab.IMPACT_DURATION,12),e.p-Vector2(cx,0))
	for p in lab.particles:lab.box(p.p.x-cx,p.p.y,2,2,Color(p.c,maxf(0,p.life*3)))
	lab._draw_actor(cx)
	if burst_time>0:
		var p:Vector2=lab.actor.position-Vector2(cx,2)
		lab.draw_arc(p,12+32*(1-burst_time/.6),0,TAU,32,Color(BLUE,clampf(burst_time*2,0,1)),1.3,false)
	if lab.hurt_timer>.68:lab.draw_rect(Rect2(0,0,640,360),Color(.49,.22,.12,(lab.hurt_timer-.68)*.22))
	lab._draw_hud()
	if room=="weighhouse" and weigh.active():lab.presentation.boss_bar(weigh.hp,18,weigh.state.to_upper())
	if lab.dialogue_kind!="":lab._draw_dialogue()
	lab.label("TAB / SELECT  |  CHART",470,350,9,PALE)
	if title_clock>0:
		var alpha=smoothstep(0.0,.5,title_clock)*smoothstep(2.8,2.25,title_clock)
		lab._center_text(name_for(room),88,17,Color(GOLD,alpha))
	if transition>0:lab.draw_rect(Rect2(0,0,640,360),Color(.015,.024,.035,smoothstep(0.0,.52,transition)))
	if map_open:draw_map()
	if lore_text!="":draw_lore()
	if not lab.presentation.acquisition.is_empty():lab.presentation.draw_acquisition()
func _relic(p:Vector2,active:bool,c:Color,charge:float=0.0):
	var key="memory" if c==GOLD else "impulse"
	if props.has(key):
		var dims=Vector2(68,58) if key=="memory" else Vector2(62,47)
		lab.draw_texture_rect(props[key],Rect2(p-Vector2(dims.x/2,dims.y),dims),false,Color.WHITE if active else Color(.55,.6,.64))
		var center=p-Vector2(0,dims.y*.68)
		if active:lab._glow(center,32,.42+.12*sin(lab.time*3))
		if charge>0:lab.draw_arc(center,17,-PI*.5,-PI*.5+TAU*charge,32,c,1.5,false)
		return
	var v=PackedVector2Array([p+Vector2(-24,1),p+Vector2(-17,-24),p+Vector2(-10,-37),p+Vector2(10,-37),p+Vector2(19,-20),p+Vector2(24,1)])
	lab.draw_colored_polygon(v,Color("#263845"));lab.draw_polyline(v,Color("#66828b"),1.4)
	var center=p-Vector2(0,37)
	for i in range(5):lab.box(p.x-15+i*6,p.y-7,4,3,Color("#657e83"))
	lab.draw_colored_polygon(PackedVector2Array([center+Vector2(0,-10),center+Vector2(8,0),center+Vector2(0,13),center+Vector2(-8,0)]),c if active else Color("#4c5760"))
	if active:lab._glow(center,32,.45+.2*sin(lab.time*3))
	if charge>0:lab.draw_arc(center,15,-PI*.5,-PI*.5+TAU*charge,32,c,1.5,false)
func draw_map():
	lab.draw_rect(Rect2(0,0,640,360),Color(.025,.043,.06,.96))
	lab.box(27,23,586,312,Color("#172730"))
	lab.draw_rect(Rect2(27,23,586,312),Color("#677d83"),false,1)
	lab.label("A U R E L I O N   /   EXPEDITION CHART",45,48,15,GOLD)
	lab.label("Discovered routes are recorded as you explore.",45,67,10,PALE)
	var coords={"shore":Vector2(84,179),"cistern":Vector2(241,179),"gallery":Vector2(398,179),"houses":Vector2(84,99),"archive":Vector2(241,99),"conduit":Vector2(398,99),"weighhouse":Vector2(555,99)}
	for pair in [["shore","cistern"],["cistern","gallery"],["cistern","archive"],["gallery","archive"],["archive","conduit"],["conduit","weighhouse"],["conduit","cistern"],["cistern","houses"]]:
		var a:String=pair[0];var b:String=pair[1]
		if not discovered.has(a) and not discovered.has(b):continue
		if not (discovered.has(a) and discovered.has(b)) and not seen_doors.has(a+":"+b) and not seen_doors.has(b+":"+a):continue
		var active=not ((b=="archive" and a=="cistern" and not impulse) or (b=="archive" and a=="gallery" and not shortcut) or (a=="archive" and b=="conduit" and not memory) or (a=="conduit" and b=="cistern" and not bypass_open) or (b=="houses" and not weigh_defeated))
		var p:Vector2=coords[a];var q:Vector2=coords[b]
		lab.draw_line(p,q,Color("#6eb4b9") if active else Color("#927b59"),2,false)
	for id in coords:
		var p:Vector2=coords[id]
		var known=discovered.has(id)
		if not known:
			var hint=false
			for seen in seen_doors:
				if seen.ends_with(":"+id):hint=true
			if not hint:continue
		lab.draw_rect(Rect2(p-Vector2(61,17),Vector2(122,34)),Color("#243e49") if known else Color("#101e27"))
		lab.draw_rect(Rect2(p-Vector2(61,17),Vector2(122,34)),GOLD if id==room else Color("#50727a"),false,1)
		lab.label(("SHORE / NAVE" if id=="shore" else name_for(id)) if known else "UNEXPLORED",p.x-53,p.y+4,9,GOLD if id==room else PALE)
		if id==room:lab.draw_circle(p+Vector2(52,-10),3,GOLD)
		if known and id!=SHORE:
			var cols=ceili(float(ROOMS[id].width)/160)
			for iy in range(3):
				for ix in range(cols):
					var cell=id+":"+str(ix)+":"+str(iy)
					lab.box(p.x-51+ix*12,p.y+21+iy*4,10,3,Color("#79aab0") if visited_cells.has(cell) else Color("#293944"))
			if id==room:
				lab.box(p.x-51+int(lab.actor.position.x/160)*12,p.y+21+int(lab.actor.position.y/110)*4,10,3,GOLD)
	lab.label("SHORE ROUTE",45,226,9,GOLD)
	for i in range(14):
		lab.box(146+i*13,219,11,7,Color("#69a3aa") if visited_shore.has(str(i)) else Color("#31434c"))
	lab.label("SUIT SYSTEMS",45,238,11,GOLD)
	lab.label(("RESONANCE  •  " if lab.resonance else "")+("IMPULSE  •  " if impulse else "")+("FIELD HARMONICS  •  " if lab.shore_cache else "")+("MEMORY CORE  •  " if memory else "")+("LATTICE  •  " if lattice else "")+("DRIFT  •  " if field else "")+("VESSEL" if vessel else ""),45,258,11,PALE)
	lab.label("Records recovered: %d / 5   |   %s"%[lore.size(),"Lattice fitted" if lattice else "Lattice not fitted"],45,272,10,PALE)
	lab.label("Integrity %d / %d   |   Anchored at %s"%[lab.player_hp,lab.max_integrity,name_for(checkpoint.room)],45,291,10,PALE)
	lab.label("TAB / SELECT  CLOSE CHART",45,312,10,GOLD)

func draw_lore():
	var a=smoothstep(0,.25,lore_clock)
	lab.draw_rect(Rect2(0,0,640,360),Color(.018,.028,.04,.85*a))
	var y=99+8*(1-a)
	lab.presentation.panel("record",Rect2(76,y,488,162),Color(1,1,1,a))
	var lines=lore_text.split("\n")
	lab.label("RECOVERED RECORD",98,y+24,10,Color(BLUE,a))
	lab.label(lines[0].to_upper(),98,y+43,15,Color(GOLD,a))
	var wrapped=lab.presentation.text_wrap(lines[1],435,13)
	var remaining=int(lore_clock*40)
	for i in range(wrapped.size()):
		var line=wrapped[i];var visible=clampi(remaining,0,line.length())
		lab.label(line.substr(0,visible),98,y+72+i*19,13,Color(PALE,a));remaining-=line.length()+1
	lab.label("E / Y  CLOSE RECORD",98,y+142,10,Color(GOLD,a))
