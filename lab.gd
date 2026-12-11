extends Node2D
# Movement quality laboratory. Gameplay and camera use independent coordinates.
const Expedition=preload("res://expedition.gd")
var expedition
var max_integrity=100
const DENSITY=2.0 # existing sprite/effect texture scale
const CANVAS_DENSITY=4.5
const W=640
const H=360
const WORLD=4480
const SHORE_END=2880
const BOSS_X=4110.0
const TARGET_X=2600.0
const DESTINATION=2800.0
const GROUND=284.0
const GOLD=Color("#d4b98a")
const BLUE=Color("#8ad9e6")
const PALE=Color("#d6e1e6")
const SPEED=166.0
const GAIT_DISTANCE=76.0
const GAIT_STANCE=.36
const WALK_DISTANCE=52.0
const WALK_STANCE=.54
const SPRINT=222.0
const JUMP=335.0
const GRAV=870.0
const MUZZLE_DURATION=.18
const IMPACT_DURATION=.24
# Atlas tiles have a shared native pixel grid and fixed attachment anchors.
const FX_DENSITY=4.0
const FX_SPEC={
	"muzzle":[Vector2i(256,160),Vector2(48,80),12],
	"bolt":[Vector2i(208,100),Vector2(172,50),12],
	"hostile":[Vector2i(208,100),Vector2(172,50),12],
	"shield_open":[Vector2i(224,280),Vector2(64,140),12],
	"shield_live":[Vector2i(224,280),Vector2(64,140),24],
	"shield_close":[Vector2i(224,280),Vector2(64,140),12],
	"impact":[Vector2i(208,208),Vector2(104,104),12],
}
var actor:CharacterBody2D
var camera_x=0.0
var time=0.0
var face=1
var ground=false
var coyote=0.0
var buffer=0.0
var fire_cd=0.0
var fire_pose=0.0
var shield=false
var shield_time=0.0
var shield_charge=100.0
var land=0.0
var land_total=.28
var jump_anim=0.0
var flip_active=false
var flip_direction=1
var flip_progress=0.0
var flip_count=0
var landing_moving=false
var descent_from_flip=false
var descent_progress=0.0
const FLIP_FRAME_COUNT=12
var shield_release=0.0
var shield_impact=0.0
var muzzle_flash=0.0
var energy_atlases={}
var energy_impacts:Array=[]
var shield_release_from=1.0
var shield_hit_angle=0.0
var energy_events={"shot":0,"reflection":0,"target":0}
var muzzle_world=Vector2.ZERO
var muzzle_aim=Vector2.RIGHT
var rain_splashes:Array=[]
var rain_wind=0.0
var rain_hits=0
var weather_rng=RandomNumberGenerator.new()
var storm_light=0.0
var storm_clock=8.0
var thunder_delay=-1.0
var storm_events=0
var puddle_ripples:Array=[]
var ripple_events=0
var puddles:Array=[]
var current_gust=0.0
var fire_anim=0.0
var audio_events={}
var rock_variants:Array=[]
var air_time=0.0
var run_cycle=0.0
var idle_cycle=0.0
var recoil=0.0
var shake=0.0
var aim=Vector2.RIGHT
var shots:Array=[]
var particles:Array=[]
var rain:Array=[]
var terrain:Array=[]
var ledges:Array=[]
var textures={}
var frames={}
var rng=RandomNumberGenerator.new()
var sound={}
var audio_players:Array=[]
var music:AudioStreamPlayer
var ambience:AudioStreamPlayer
var shield_hum:AudioStreamPlayer
var weather_camera=0.0
var armor_rain:Array=[]
var rain_armor_hits=0
var flash=0.0
var target_hp=4
var relay_quiet=false
var target_time=1.0
var hits=0
var reflects=0
var debug=false
var muted=false
var paused=false
var note=""
var note_time=0.0
var foot=0.0
var testing=false
var use_atlas=false
var last_frame=""
var test_start=0.0
var last_vy=0.0
var last_ground=false
var was_shield=false
var shield_exhausted=false
var start_time=0.0
var moving_intent=0.0
var motion_pose=0.0
var finish=false
var foot_anchors={}
var muzzle_anchors={}
var enemy_frames=[]
var enemy_x=1960.0
var enemy_face=-1
var enemy_hp=5
var enemy_state="patrol"
var enemy_timer=0.0
var enemy_flash=0.0
var enemy_anim=0.0
var player_hp=100
var hurt_timer=0.0
var enemy_defeated=false
var enemy_hits=0
var title_screen=true
var chapter_entered=false
var relic_taken=false
var boss_hp=3
var boss_state="guard"
var boss_clock=0.0
var boss_flash=0.0
var boss_frames=[]
var boss_defeated=false
var chapter_complete=false
var boss_attacks=0
var chapter_music:AudioStreamPlayer
var narrative_stage=0
var resonance=false
var shore_cache=false
var cache_seen=false
var cache_charge=0.0
const CACHE_POS=Vector2(922,226)
var presentation
const Presentation=preload("res://presentation.gd")
var dialogue_kind=""
var dialogue_index=0
var dialogue_clock=0.0
var boss_intro_seen=false
var boss_reflected=0
var boss_blocked=0
var boss_withdraw=0.0
var gait_half=0
var gait_run=false
var gait_moving=false
var shelter=0.0
const LOWER_SIGNAL=[
	["SENTINEL","Water in the channels. Lamps in the windows. But no voices."],
	["DISTANT SIGNAL","...if anyone can hear... the valley remembers..."],
	["SENTINEL","This is Aurelion expedition. Identify yourself."],
	["DISTANT SIGNAL","...the lantern is not extinguished..."],
	["SENTINEL","There is someone beyond the valley. I am not alone."],
	["SENTINEL","I thought the darkness meant nothing was here. Perhaps I was only looking for myself."]
]
const WEIGH_INTRO=[
	["SENTINEL","The entire reservoir is being held here. Why are the houses empty?"],
	["WEIGHMASTER","A reserve cannot be spent. It must be sufficient."],
	["SENTINEL","Sufficient for what?"],
	["WEIGHMASTER","For the day there is not enough."],
	["SENTINEL","That day has already come."],
	["WEIGHMASTER","Then I must hold what remains."]
]
const WEIGH_OUTRO=[
	["WEIGHMASTER","My measures... are falling."],
	["SENTINEL","The water is moving again."],
	["WEIGHMASTER","What will remain for me?"],
	["SENTINEL","I don’t know. But look where it is going."],
	["WEIGHMASTER","The lower houses. I had forgotten their names."],
	["SENTINEL","Rest. I will carry the signal farther."]
]
const INTRO=[
	["SENTINEL","My suit says I am alive. The stars say otherwise."],
	["CUSTODIAN","You carry yourself as though the storm has wronged you."],
	["SENTINEL","Where am I? How do you know me?"],
	["CUSTODIAN","Somewhere your instruments cannot name."],
	["SENTINEL","Am I alive?"],
	["CUSTODIAN","Is that what you fear losing?"],
	["SENTINEL","I need to find a way home."],
	["CUSTODIAN","And if home is the place from which you needed to be delivered?"],
	["SENTINEL","Stand aside."],
	["CUSTODIAN","Ah. The language of a man who has never learned to be still."]
]
const OUTRO=[
	["SENTINEL","Why didn't you finish me?"],
	["CUSTODIAN","Because you have not yet begun."],
	["SENTINEL","What do you want from me?"],
	["CUSTODIAN","Nothing you can give me."],
	["CUSTODIAN","You will descend where your armor cannot protect you."],
	["CUSTODIAN","You will discover things you wish had remained buried."],
	["SENTINEL","Then what am I supposed to do?"],
	["CUSTODIAN","Learn the difference between carrying a burden..."],
	["CUSTODIAN","...and refusing to lay it down."],
	["CUSTODIAN","The light was never yours to make. Follow it. We will meet again."]
]


func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	get_viewport().canvas_transform=Transform2D().scaled(Vector2(CANVAS_DENSITY,CANVAS_DENSITY))
	rng.seed=405
	weather_rng.seed=812
	_setup_input()
	for n in ["idle","walk","run","jump","fire","shield","crouch","sky","ridge","near_ridge","exterior","stone","wreck","panorama","terrain_tile","ledge_tile","debris_tile","mist_distant","mist_near","energy_glow","ground_wreck","ground_shore","ground_ruins","cathedral","title_art"]: 
		var path="res://assets/"+n+".png"
		if ResourceLoader.exists(path): textures[n]=load(path)
	for label in ["idle","run","rise","apex","fall","land","fire","shield","start","brake","crouch","updiag","up","recover","fire_seq","run_fire","shield_deploy","shield_walk","jump_seq","land_seq","shield_retract","aim_fire","forward_flip","air_descend","land_run"]:
		var ar=[]
		for i in range(FLIP_FRAME_COUNT if label=="forward_flip" else 6):
			var path="res://assets/frames/"+label+"_"+str(i)+".png"
			if ResourceLoader.exists(path): ar.append(load(path))
		if not ar.is_empty():frames[label]=ar
	for name in ["idle","run","run_fire","shield_walk","fire_seq","shield_deploy","shield_retract","jump_seq","land_seq","air_descend","land_run","aim_fire"]:
		var upgraded=[]
		for i in range(12):
			var path="res://assets/motion/"+name+"_"+str(i)+".png"
			if ResourceLoader.exists(path):upgraded.append(load(path))
		if upgraded.size()>=11:frames[name]=upgraded
	# New authored high-detail combat poses; old keyframes retained as fallback.
	for name in ["aim_hold","air_fire","air_diag","air_up","run","run_fire","walk","walk_fire","idle"]:
		var ar=[]
		for i in range(32):
			var path="res://assets/combat_v12/"+name+"_"+str(i)+".png"
			if ResourceLoader.exists(path):ar.append(load(path))
		if ar.size()>=4:frames[name]=ar
	for i in range(8):
		var path="res://assets/veilback/veilback_"+str(i)+".png"
		if ResourceLoader.exists(path):enemy_frames.append(load(path))
	# Measure actual pixel soles; the sprite origin is not the same as the bottom
	# of the transparent atlas cell. Grounded poses are anchored to the support plane.
	for name in frames:
		var values=[]
		var muzzles=[]
		for t in frames[name]:
			var im:Image=t.get_image()
			var used=im.get_used_rect()
			var bottom=used.end.y-1
			var total_x=0.0
			var count=0
			for y in range(maxi(0,bottom-3),bottom+1):
				for x in range(used.position.x,used.end.x):
					if im.get_pixel(x,y).a>.65:total_x+=x;count+=1
			var scale=4.0 if im.get_width()==400 else DENSITY
			values.append(Vector2((total_x/maxi(count,1)-im.get_width()*.5)/scale,(im.get_height()-bottom-1)/scale))
			if name in ["aim_hold","air_fire","air_diag","air_up","run_fire","walk_fire"] and im.get_width()==400:
				var tip_x=used.end.x-1
				var tip_y=used.position.y
				if name=="air_up":
					var xx=0.0
					var nn=0
					for y in range(used.position.y,mini(used.position.y+7,im.get_height())):
						for x in range(used.position.x,used.end.x):
							if im.get_pixel(x,y).a>.7:xx+=x;nn+=1
					tip_x=roundi(xx/maxi(nn,1))
				else:
					var top_stop=mini(im.get_height(),roundi(im.get_height()*.65))
					tip_x=0
					for y in range(used.position.y,top_stop):
						for x in range(used.position.x,used.end.x):
							if im.get_pixel(x,y).a>.7:tip_x=maxi(tip_x,x)
					var yy=0.0
					var nn=0
					for y in range(used.position.y,top_stop):
						for x in range(maxi(0,tip_x-5),tip_x+1):
							if im.get_pixel(x,y).a>.7:yy+=y;nn+=1
					tip_y=roundi(yy/maxi(nn,1))
				muzzles.append(Vector2((tip_x-im.get_width()*.5)/scale,(tip_y-im.get_height())/scale))
		foot_anchors[name]=values
		if not muzzles.is_empty():muzzle_anchors[name]=muzzles
	use_atlas=frames.has("run") and frames["run"].size()>=4
	for name in FX_SPEC:
		energy_atlases[name]=load("res://assets/vfx/"+name+".png")
	for i in range(8):
		var bp="res://assets/boss/boss_"+str(i)+".png"
		if ResourceLoader.exists(bp):boss_frames.append(load(bp))
	for i in range(8):
		var rp="res://assets/rocks/rock_"+str(i)+".png"
		if ResourceLoader.exists(rp):rock_variants.append(load(rp))
	for n in ["shot","step","step_stone","custodian_charge","shield_sfx","impact","jump_foley","land_soft","land_heavy","shield_open","shield_close","storm_thunder"]:
		var p="res://assets/"+n+".wav"
		if ResourceLoader.exists(p):sound[n]=load(p)
	for n in ["charge_build","charge_release","anchor","text_tick"]:
		var p="res://assets/expedition/"+n+".wav"
		if ResourceLoader.exists(p):sound[n]=load(p)
	for i in range(12):
		var a=AudioStreamPlayer.new()
		add_child(a)
		audio_players.append(a)
	music=AudioStreamPlayer.new();add_child(music)
	ambience=AudioStreamPlayer.new();add_child(ambience)
	chapter_music=AudioStreamPlayer.new();add_child(chapter_music)
	if ResourceLoader.exists("res://assets/custodian_music.wav"):
		var boss_score:AudioStreamWAV=load("res://assets/custodian_music.wav")
		boss_score.loop_mode=AudioStreamWAV.LOOP_FORWARD;boss_score.loop_end=int(boss_score.get_length()*boss_score.mix_rate)
		chapter_music.stream=boss_score
		chapter_music.volume_db=-55
	music.volume_db=-12
	ambience.volume_db=-9
	if ResourceLoader.exists("res://assets/shore_music.wav"):
		var score:AudioStreamWAV=load("res://assets/shore_music.wav")
		score.loop_mode=AudioStreamWAV.LOOP_FORWARD;score.loop_begin=0;score.loop_end=int(score.get_length()*score.mix_rate)
		music.stream=score;music.play()
	if ResourceLoader.exists("res://assets/rain_deep.wav"):
		var st:AudioStreamWAV=load("res://assets/rain_deep.wav")
		st.loop_mode=AudioStreamWAV.LOOP_FORWARD;st.loop_begin=0;st.loop_end=int(st.get_length()*st.mix_rate)
		ambience.stream=st;ambience.play()
	shield_hum=AudioStreamPlayer.new();add_child(shield_hum)
	if ResourceLoader.exists("res://assets/shield_hum.wav"):
		var sh:AudioStreamWAV=load("res://assets/shield_hum.wav");sh.loop_mode=AudioStreamWAV.LOOP_FORWARD;sh.loop_begin=0;sh.loop_end=int(sh.get_length()*sh.mix_rate)
		shield_hum.stream=sh;shield_hum.volume_db=-55;shield_hum.play()
	for i in range(1180):
		var layer=0 if i<800 else (1 if i<1100 else 2)
		var speed=rng.randf_range(80,170) if layer==0 else (rng.randf_range(230,410) if layer==1 else rng.randf_range(440,680))
		rain.append(Vector4(rng.randf_range(0,W),rng.randf_range(0,H),speed,layer))
	# A single continuous floor. Shallow gradients and ledges, never a pit.
	_ground_poly(PackedVector2Array([Vector2(0,284),Vector2(330,284),Vector2(435,265),Vector2(545,265),Vector2(620,284),Vector2(710,284),Vector2(805,292),Vector2(925,284),Vector2(1040,284),Vector2(1170,260),Vector2(1370,260),Vector2(1445,284),Vector2(1580,284),Vector2(1675,292),Vector2(1790,284),Vector2(1980,284),Vector2(2120,270),Vector2(2280,270),Vector2(2400,284),Vector2(2650,284),Vector2(2880,284),Vector2(3050,284),Vector2(3200,270),Vector2(3330,270),Vector2(3450,284),Vector2(3650,284),Vector2(3780,276),Vector2(3900,284),Vector2(WORLD,284),Vector2(WORLD,360),Vector2(0,360)]))
	for p in [Rect2(250,225,122,12),Rect2(405,189,133,12),Rect2(660,229,105,12),Rect2(860,226,125,12),Rect2(1100,204,125,12),Rect2(1235,173,104,12),Rect2(1515,225,135,12),Rect2(1740,227,112,12),Rect2(2070,214,110,12),Rect2(2300,217,124,12),Rect2(2680,229,112,12),Rect2(3070,228,120,12),Rect2(3230,215,125,12),Rect2(3480,231,120,12),Rect2(3730,222,120,12)]: _ledge(p)
	# Puddles on the continuous floor, including the new cathedral approach.
	for v in [Vector2(93,284),Vector2(217,284),Vector2(650,284),Vector2(950,284),Vector2(1260,260),Vector2(1505,284),Vector2(1810,284),Vector2(1930,284),Vector2(2210,270),Vector2(2480,284),Vector2(2720,284)]:
		puddles.append({"p":v,"width":weather_rng.randf_range(15,36)})
	actor=CharacterBody2D.new()
	actor.name="Sentinel"
	actor.floor_snap_length=7
	actor.floor_max_angle=deg_to_rad(49)
	actor.floor_constant_speed=true
	actor.safe_margin=.08
	actor.position=Vector2(120,GROUND-1)
	var col=CollisionShape2D.new()
	var shape=RectangleShape2D.new()
	shape.size=Vector2(20,55)
	col.shape=shape;col.position=Vector2(0,-27.5)
	actor.add_child(col);add_child(actor)
	testing="--test" in OS.get_cmdline_user_args() or "--route" in OS.get_cmdline_user_args() or "--chapter" in OS.get_cmdline_user_args() or "--campaign" in OS.get_cmdline_user_args() or "--polish" in OS.get_cmdline_user_args() or "--expedition" in OS.get_cmdline_user_args() or "--full-expedition" in OS.get_cmdline_user_args() or "--deep" in OS.get_cmdline_user_args() or "--full-deep" in OS.get_cmdline_user_args() or "--presentation" in OS.get_cmdline_user_args()
	expedition=Expedition.new(self)
	presentation=Presentation.new(self)
	title_screen=not testing
	if testing:
		music.stop();ambience.stop();shield_hum.stop()
		if "--presentation" in OS.get_cmdline_user_args():call_deferred("_presentation_test")
		elif "--deep" in OS.get_cmdline_user_args():call_deferred("_deep_test")
		elif "--full-expedition" in OS.get_cmdline_user_args() or "--full-deep" in OS.get_cmdline_user_args():call_deferred("_full_expedition_test")
		elif "--expedition" in OS.get_cmdline_user_args():call_deferred("_expedition_test")
		elif "--polish" in OS.get_cmdline_user_args():call_deferred("_polish_test")
		elif "--campaign" in OS.get_cmdline_user_args():call_deferred("_campaign_test")
		elif "--chapter" in OS.get_cmdline_user_args():call_deferred("_chapter_test")
		elif "--route" in OS.get_cmdline_user_args():call_deferred("_route")
		else:call_deferred("_test")
func _setup_input():
	var keys={"left":[KEY_A,KEY_LEFT],"right":[KEY_D,KEY_RIGHT],"up":[KEY_W,KEY_UP],"down":[KEY_S,KEY_DOWN],"jump":[KEY_SPACE,KEY_Z],"fire":[KEY_X,KEY_J],"shield":[KEY_C,KEY_K],"sprint":[KEY_SHIFT],"reset":[KEY_R],"debug":[KEY_F1],"pause":[KEY_ESCAPE],"mute":[KEY_M],"fullscreen":[KEY_F11],"begin":[KEY_ENTER],"interact":[KEY_E],"map":[KEY_TAB],"new_run":[KEY_N],"charge":[KEY_Q],"drift":[KEY_V]}
	for a in keys:
		if not InputMap.has_action(a):InputMap.add_action(a)
		for k in keys[a]:
			var e=InputEventKey.new();e.physical_keycode=k;InputMap.action_add_event(a,e)
	var pad={"jump":JOY_BUTTON_A,"fire":JOY_BUTTON_X,"shield":JOY_BUTTON_B,"sprint":JOY_BUTTON_RIGHT_SHOULDER,"left":JOY_BUTTON_DPAD_LEFT,"right":JOY_BUTTON_DPAD_RIGHT,"up":JOY_BUTTON_DPAD_UP,"down":JOY_BUTTON_DPAD_DOWN,"pause":JOY_BUTTON_START,"begin":JOY_BUTTON_START,"interact":JOY_BUTTON_Y,"map":JOY_BUTTON_BACK,"new_run":JOY_BUTTON_LEFT_SHOULDER,"charge":JOY_BUTTON_LEFT_SHOULDER,"drift":JOY_BUTTON_RIGHT_STICK}
	for a in pad:
		var e=InputEventJoypadButton.new();e.button_index=pad[a];InputMap.action_add_event(a,e)
	for a in ["left","right","up","down"]:
		var axis_event=InputEventJoypadMotion.new()
		axis_event.axis=JOY_AXIS_LEFT_X if a in ["left","right"] else JOY_AXIS_LEFT_Y
		axis_event.axis_value=-1.0 if a in ["left","up"] else 1.0
		InputMap.action_add_event(a,axis_event)
		InputMap.action_set_deadzone(a,.22)
func _ground_poly(poly:PackedVector2Array):
	terrain.append(poly)
	var b=StaticBody2D.new()
	var c=CollisionPolygon2D.new();c.polygon=poly
	b.add_child(c);add_child(b);b.add_to_group("world_collision")
func _ledge(r:Rect2):
	ledges.append(r)
	var b=StaticBody2D.new();b.position=r.get_center()
	var c=CollisionShape2D.new();var s=RectangleShape2D.new();s.size=r.size;c.shape=s;c.one_way_collision=true;c.one_way_collision_margin=2
	b.add_child(c);add_child(b);b.add_to_group("world_collision")
func sfx(n:String,db:float=-12,pitch:float=1):
	audio_events[n]=audio_events.get(n,0)+1
	if testing or not sound.has(n):return
	var priority=1 if n in ["step","step_stone"] else (3 if n in ["shot","shield_sfx","custodian_charge","impact","land_heavy","charge_release"] else 2)
	var available:AudioStreamPlayer
	var weakest:AudioStreamPlayer
	var weakest_priority=priority
	var same=0
	for p in audio_players:
		if not p.playing:
			if available==null:available=p
			continue
		if p.get_meta("sound_name","")==n:same+=1
		var old=int(p.get_meta("priority",1))
		if old<weakest_priority:weakest=p;weakest_priority=old
	if same>=(3 if n=="shot" else 2):return
	if available==null:available=weakest
	if available==null:return
	available.stop()
	available.set_meta("sound_name",n);available.set_meta("priority",priority)
	available.stream=sound[n];available.volume_db=db
	available.pitch_scale=pitch;available.play()
func _reset():
	if expedition!=null:expedition.new_run()
	if is_instance_valid(chapter_music):chapter_music.stop()
	dialogue_kind="";dialogue_index=0;boss_intro_seen=false;boss_reflected=0;boss_blocked=0;boss_withdraw=0;gait_half=0;gait_run=false;gait_moving=false;run_cycle=0;shelter=0;narrative_stage=0;resonance=false;shore_cache=false;cache_seen=false;cache_charge=0;chapter_entered=false;relic_taken=false;boss_hp=3;boss_state="guard";boss_clock=0;boss_defeated=false;chapter_complete=false;boss_attacks=0
	actor.position=Vector2(120,GROUND-1);actor.velocity=Vector2.ZERO
	camera_x=0;weather_camera=0;target_hp=4;relay_quiet=false;hits=0;reflects=0;shield_charge=100;shots.clear();particles.clear()
	enemy_x=1960;enemy_face=-1;enemy_hp=5;enemy_state="patrol";enemy_timer=0;enemy_defeated=false;enemy_hits=0;player_hp=100;hurt_timer=0;face=1;finish=false;note="";coyote=0;buffer=0;shield_time=0;fire_cd=0;shield_exhausted=false;shield_release=0;shield_impact=0;land=0;fire_pose=0;fire_anim=0;was_shield=false;muzzle_flash=0;shield=false;shield_release_from=1.0;energy_impacts.clear();flip_active=false;flip_progress=0.0;landing_moving=false;descent_from_flip=false;descent_progress=0.0
func _physics_process(dt):
	if not is_instance_valid(actor):return
	if title_screen:
		time+=dt
		_update_rain(dt)
		if Input.is_action_just_pressed("new_run"):
			_reset();title_screen=false;time=0;note="Heartbeat detected. Stars unrecognized. Am I awake?";note_time=5
		elif Input.is_action_just_pressed("begin") or Input.is_action_just_pressed("jump"):
			title_screen=false;time=0
			if not expedition.load_slot():note="Anchor unreadable. Beginning at the wreck." if expedition.save_present else "Heartbeat detected. Stars unrecognized. Am I awake?";note_time=5
			else:note="Anchor signal restored.";note_time=3
		return
	if Input.is_action_just_pressed("pause") and dialogue_kind=="" and expedition.lore_text=="" and presentation.acquisition.is_empty():
		if expedition.map_open:expedition.map_open=false
		else:paused=not paused
	if Input.is_action_just_pressed("fullscreen") and not testing:
		var win=get_window()
		win.mode=Window.MODE_MAXIMIZED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if Input.is_action_just_pressed("debug"):debug=not debug
	if Input.is_action_just_pressed("mute"):muted=not muted;AudioServer.set_bus_mute(0,muted)
	if Input.is_action_just_pressed("reset"):
		if expedition.is_depth() or not expedition.checkpoint_data.is_empty():expedition.respawn()
		else:_reset()
	if paused:return
	if not presentation.acquisition.is_empty():
		presentation.acquisition_tick(dt);return
	if Input.is_action_just_pressed("map") and dialogue_kind=="":expedition.map_open=not expedition.map_open
	if expedition.map_open:return
	if expedition.lore_text!="":
		expedition.lore_clock+=dt
		if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("begin"):expedition.lore_text=""
		return
	if dialogue_kind!="":
		_dialogue_tick(dt)
		return
	time+=dt
	if not testing and not expedition.is_depth():
		if narrative_stage==0 and actor.position.x>600:
			narrative_stage=1;note="The wreck is behind me. I can still fix this.";note_time=5
		elif narrative_stage==1 and actor.position.x>1450:
			narrative_stage=2;note="Unknown transmission: ...not by strength alone...";note_time=5
		elif narrative_stage==2 and actor.position.x>2400:
			narrative_stage=3;note="My instruments disagree. The signal is all I have.";note_time=5
	hurt_timer=maxf(0,hurt_timer-dt)
	_update_storm(dt)
	note_time=maxf(0,note_time-dt)
	fire_cd=maxf(0,fire_cd-dt);fire_pose=maxf(0,fire_pose-dt)
	var prior_land=land
	land=maxf(0,land-dt);shield_release=maxf(0,shield_release-dt);shield_impact=maxf(0,shield_impact-dt);muzzle_flash=maxf(0,muzzle_flash-dt);fire_anim+=dt;recoil=move_toward(recoil,0,32*dt);shake=move_toward(shake,0,28*dt)
	flash=maxf(0,flash-dt)
	if prior_land>0 and land<=0 and landing_moving:
		landing_moving=false
	var axis=Input.get_axis("left","right")
	if absf(axis)>.12 and absf(moving_intent)<.12:motion_pose=.10
	if absf(axis)<.12 and absf(moving_intent)>.12:motion_pose=.12
	moving_intent=axis
	motion_pose=maxf(0,motion_pose-dt)
	var up=Input.is_action_pressed("up")
	var down=Input.is_action_pressed("down")
	ground=actor.is_on_floor()
	if ground:coyote=.105;expedition.impulse_ready=expedition.impulse;expedition.field_ready=expedition.field
	else:coyote=maxf(0,coyote-dt)
	if Input.is_action_just_pressed("jump"):buffer=.12
	else:buffer=maxf(0,buffer-dt)
	if not Input.is_action_pressed("shield"):shield_exhausted=false
	if shield_charge<=0.8:shield_exhausted=true
	shield=Input.is_action_pressed("shield") and not shield_exhausted
	if shield and not was_shield:shield_time=0;shield_release=0;sfx("shield_open",-11)
	if not shield and was_shield:
		shield_release_from=clampf(shield_time/.22,0,1)
		shield_release=.24;sfx("shield_close",-14)
	if shield:shield_time+=dt;shield_charge=maxf(0,shield_charge-(10.0 if shore_cache else 14.0)*dt)
	else:shield_charge=minf(100,shield_charge+28*dt)
	was_shield=shield
	
	var limit=SPEED
	if Input.is_action_pressed("sprint"):limit=SPRINT
	if shield:limit*=.48
	if down and ground:limit*=.38
	var desired=axis*limit
	if ground and land>land_total-.085:desired*=.70
	var accel=(850.0 if absf(actor.velocity.x)<65 else 1250.0) if ground else 780.0
	if absf(axis)<.12:accel=1500.0 if ground else 450.0
	elif signf(axis)!=signf(actor.velocity.x):accel=1780.0 if ground else 850.0
	actor.velocity.x=move_toward(actor.velocity.x,desired,accel*dt)
	# A turn decelerates through zero rather than showing a forward run while sliding backward.
	# Aiming and shielding retain immediate directional response.
	if absf(axis)>.12 and (Input.is_action_pressed("fire") or shield or absf(actor.velocity.x)<20 or signf(actor.velocity.x)==signf(axis)):
		face=1 if axis>0 else -1
	aim=Vector2(face,0)
	if up:aim=Vector2(face*0.707,-0.707) if absf(axis)>.12 else Vector2.UP
	if buffer>0 and coyote>0 and not shield:
		actor.velocity.y=-JUMP;buffer=0;coyote=0;ground=false;land=0;air_time=0
		_burst(actor.position,Color("#7a9098"),9,55)
		sfx("jump_foley",-11,rng.randf_range(.96,1.04))
		jump_anim=0
		flip_active=absf(axis)>.12 and (absf(actor.velocity.x)>=SPEED*.60 or Input.is_action_pressed("sprint"))
		flip_direction=face
		flip_progress=0.0
		descent_from_flip=flip_active;descent_progress=0.0
		if flip_active:flip_count+=1
	elif buffer>0 and not ground and not shield:expedition.apply_air_impulse()
	if not ground:
		var gravity=GRAV
		if absf(actor.velocity.y)<55 and Input.is_action_pressed("jump"):gravity*=.73
		if actor.velocity.y>0:gravity*=1.19
		if actor.velocity.y< -108 and not Input.is_action_pressed("jump"):actor.velocity.y=-108
		actor.velocity.y=minf(510,actor.velocity.y+gravity*dt)
		air_time+=dt;jump_anim+=dt
		if actor.velocity.y>-75:
			descent_progress=maxf(descent_progress,clampf((actor.velocity.y+75)/380.0,0,1))

		if flip_active:
			# Accelerate a short-hop roll when jump is released, but never change the trajectory.
			var duration=.44 if Input.is_action_pressed("jump") else .20
			flip_progress=minf(1.0,flip_progress+dt/duration)
			if shield or Input.is_action_pressed("fire"):flip_active=false
	elif actor.velocity.y>=0:actor.velocity.y=4
	if expedition.field and expedition.field_ready and not ground and Input.is_action_just_pressed("drift") and shield_charge>=12 and not shield:
		expedition.field_ready=false;expedition.dash_time=.19;expedition.dash_count+=1;shield_charge-=12
		sfx("charge_release",-10,1.55);_burst(actor.position+Vector2(0,-26),BLUE,28,100);flip_active=false
	if expedition.dash_time>0:
		expedition.dash_time=maxf(0,expedition.dash_time-dt);actor.velocity=Vector2(face*420,0)
		if Engine.get_physics_frames()%3==0:_burst(actor.position+Vector2(-face*14,-30),BLUE,3,42)
	last_vy=actor.velocity.y
	last_ground=ground
	var prev_x=actor.position.x
	actor.move_and_slide()
	ground=actor.is_on_floor()
	if ground:flip_active=false
	if ground and not last_ground and last_vy>80:
		land_total=.25 if last_vy<320 else .36
		land=land_total
		landing_moving=absf(actor.velocity.x)>55 and absf(axis)>.12
		if landing_moving:
			run_cycle=roundf(run_cycle*2.0)*.5
			gait_half=floori(run_cycle*2.0)
		shake=minf(3.0,last_vy/160)
		_burst(actor.position,Color("#91a6a8"),14 if last_vy>320 else 9,90)
		for k in range(7):rain_splashes.append({"p":actor.position+Vector2(rng.randf_range(-12,12),-1),"age":0.0,"life":.18+rng.randf()*.15})
		sfx("land_heavy" if last_vy>=320 else "land_soft",-8,rng.randf_range(.94,1.04))
	if actor.position.y>380:
		var oldx=actor.position.x
		actor.position=Vector2(clampf(oldx,20,expedition.width()-20),240);actor.velocity=Vector2.ZERO
		note="Returning to the surface.";note_time=2
	actor.position.x=clampf(actor.position.x,20,expedition.width()-20)
	if ground and absf(actor.velocity.x)>16:
		if not gait_moving:
			gait_moving=true
			gait_run=absf(actor.velocity.x)>120
			run_cycle=0
			gait_half=0
		run_cycle+=(actor.position.x-prev_x)*face/(GAIT_DISTANCE if gait_run else WALK_DISTANCE)
		var half=floori(run_cycle*2)
		if half!=gait_half:
			gait_half=half
			# Walk and run banks share contact positions; switch at plant rather than mid-swing.
			if not gait_run and absf(actor.velocity.x)>120:gait_run=true
			elif gait_run and absf(actor.velocity.x)<90:gait_run=false
			var contact=actor.position+Vector2(face*18,0)
			var support=_surface_at(contact.x,actor.position.y-9,actor.position.y+10)
			if support<400:contact.y=support
			sfx("step_stone" if shelter>.5 else "step",-15,rng.randf_range(.94,1.04));_burst(contact,Color("#718a98"),3,36)
			for k in range(3 if shelter<.7 else 0):rain_splashes.append({"p":contact+Vector2(rng.randf_range(-3,3),-1),"age":0.0,"life":.18+rng.randf()*.12})
	else:
		foot=0
		if ground:gait_moving=false
	idle_cycle+=dt*.42
	# Charge uses an independent binding, preserving the continuous ordinary cannon.
	var charging=expedition.memory and Input.is_action_pressed("charge") and not shield and shield_charge>=18
	if charging:
		if expedition.charge_time==0:sfx("charge_build",-10)
		expedition.charge_time=minf(.85,expedition.charge_time+dt)
		fire_pose=.12;fire_anim=.16
	elif expedition.charge_time>0:
		if expedition.charge_time>=.55 and not shield and shield_charge>=18:
			_fire_charged()
		expedition.charge_time=0
	if Input.is_action_pressed("fire") and fire_cd<=0 and not shield and not charging:
		fire_cd=.24;fire_pose=.31;fire_anim=0;recoil=1.1;shake=1.25
		var m=actor.position+_barrel_offset()-Vector2(0 if _is_gait(_animation_selection()[0]) else face*recoil,0)
		shots.append({"p":m,"v":aim*560,"life":1.1,"hostile":false,"age":0.0,"travel":0.0})
		energy_events["shot"]+=1
		muzzle_flash=MUZZLE_DURATION;muzzle_world=m;muzzle_aim=aim
		_burst(m,BLUE,7,112);sfx("shot",-5,rng.randf_range(.99,1.01))
	if not expedition.is_depth():
		_enemy_update(dt)
		_cache_update(dt)
		_boss_update(dt)
		_target(dt)
	expedition.update(dt)
	_update_effects(dt)
	expedition.audio(dt)
	if Input.is_action_just_pressed("interact") and dialogue_kind=="":expedition.interact()
	var look=clampf(actor.velocity.x*.48,-92,92)
	var dest=clampf(actor.position.x-285+look,0,expedition.width()-W)
	if expedition.room=="weighhouse" and expedition.weigh.active():dest=clampf((actor.position.x+830.0)*.5-W*.5,0,expedition.width()-W)
	camera_x=lerpf(camera_x,dest,1.0-exp(-7.2*dt))
	if not expedition.is_depth() and actor.position.x>DESTINATION and not finish:
		finish=true;note="The signal is beneath the stone. Keep moving.";note_time=5
func _fire_charged():
	shield_charge=maxf(0,shield_charge-18);fire_cd=.36;fire_pose=.34;fire_anim=0;recoil=2.1;shake=3
	var m=actor.position+_barrel_offset()
	shots.append({"p":m,"v":aim*710,"life":1.2,"hostile":false,"age":0.0,"travel":0.0,"charged":true})
	energy_events["shot"]+=1;muzzle_flash=MUZZLE_DURATION;muzzle_world=m;muzzle_aim=aim
	_burst(m,GOLD,26,125);sfx("charge_release",-3);expedition.charge_flash=.28
func _is_gait(state:String)->bool:
	return state in ["run","run_fire","walk","walk_fire"]
func _gait_contact(state:String,index:int)->Vector2:
	# Authored foot positions match the exact world distance covered by the gait.
	# No contact during the flight interval; do not pin the swing foot to the floor.
	var p=float(posmod(index,32))/32.0
	var walking=state.begins_with("walk")
	var stance=WALK_STANCE if walking else GAIT_STANCE
	var distance=WALK_DISTANCE if walking else GAIT_DISTANCE
	var q=fposmod(p,.5)
	if q<stance:
		return Vector2((203.0+distance*4.0*(stance*.5-q)+18.0-200.0)/4.0,.75)
	return Vector2(0,.75)
func _ground_visual_offset(state:String,index:int)->float:
	var sole:Vector2
	if _is_gait(state):sole=_gait_contact(state,index)
	elif foot_anchors.has(state):
		var feet:Array=foot_anchors[state]
		sole=feet[posmod(index,feet.size())]
	else:return 0.0
	var rec=0.0 if _is_gait(state) else recoil
	var support=_surface_at(actor.position.x+(sole.x-rec)*face,actor.position.y-9,actor.position.y+10)
	return sole.y+(clampf(support-actor.position.y,-6,6) if support<400 else 0.0)
func _barrel_offset()->Vector2:
	# Measure actual muzzle pixels in every new firing frame, using pose-specific support.
	var sel=_animation_selection()
	var state:String=sel[0]
	var index:int=sel[1]
	if muzzle_anchors.has(state):
		var muzzles:Array=muzzle_anchors[state]
		var v:Vector2=muzzles[index%muzzles.size()]
		if ground:v.y+=_ground_visual_offset(state,index)
		v.x*=face
		return v
	# Legacy angled ground-aim poses.
	if aim.y<-.9:return Vector2(face*11,-68)
	if aim.y<0:return Vector2(face*23,-59)
	if not ground:return Vector2(face*25.75,-48.5)
	if absf(actor.velocity.x)>24:
		var heights=[-39.0,-39.0,-39.0,-35.0,-38.0,-38.0]
		return Vector2(face*26,heights[posmod(int(floorf(run_cycle*6)),6)])
	return Vector2(face*21.75,-52.75)
func _enemy_pos()->Vector2:
	var y=_surface_at(enemy_x,250,310)
	return Vector2(enemy_x,y-30.0)
func _enemy_update(dt:float):
	if enemy_defeated:return
	enemy_flash=maxf(0,enemy_flash-dt)
	enemy_anim+=dt
	enemy_timer-=dt
	var distance=actor.position.x-enemy_x
	if enemy_state=="stagger":
		if enemy_timer<=0:enemy_state="patrol"
	elif enemy_state=="windup":
		if enemy_timer<=0:
			enemy_state="attack";enemy_timer=.34
			var from=_enemy_pos()+Vector2(enemy_face*30,-2)
			var dir=(actor.position+Vector2(0,-31)-from).normalized()
			shots.append({"p":from,"v":dir*210,"life":3.5,"hostile":true,"enemy":true,"age":0.0,"travel":0.0})
			_burst(from,GOLD,6,75);sfx("impact",-15,.78)
	elif enemy_state=="attack":
		enemy_x=clampf(enemy_x+enemy_face*72*dt,1790,2070)
		if enemy_timer<=0:enemy_state="recover";enemy_timer=.85
	elif enemy_state=="recover":
		if enemy_timer<=0:enemy_state="patrol"
	else:
		if absf(distance)<260 and absf(distance)>25:
			enemy_face=1 if distance>0 else -1
			enemy_state="windup";enemy_timer=.62
			note="Veilback — watch its warning glow.";note_time=1.7
		else:
			enemy_x+=enemy_face*32*dt
			if enemy_x<1810:enemy_x=1810;enemy_face=1
			if enemy_x>2030:enemy_x=2030;enemy_face=-1
	if absf(distance)<43 and absf(actor.position.y-(_enemy_pos().y+30))<27 and hurt_timer<=0 and not shield:
		_hurt(9)
func _hurt(amount:int):
	if hurt_timer>0:return
	player_hp=maxi(0,player_hp-amount);hurt_timer=.85;shake=3
	sfx("impact",-8,.85);_burst(actor.position+Vector2(0,-26),GOLD,9,65)
	if player_hp==0:
		call_deferred("_respawn")
func _hit_enemy(p:Vector2):
	enemy_hp-=1;enemy_hits+=1;enemy_flash=.16
	enemy_state="stagger";enemy_timer=.18
	_burst(p,GOLD,8,65)
	energy_impacts.append({"p":p,"age":0.0})
	if enemy_hp<=0:
		enemy_defeated=true
		note="The Veilback retreats into the ruins.";note_time=3.0
func _target(dt):
	if relay_quiet:return
	if absf(actor.position.x-TARGET_X)>430:return
	target_time-=dt
	if target_time<=0:
		var from=Vector2(TARGET_X,244)
		var direction=(actor.position+Vector2(0,-33)-from).normalized()
		shots.append({"p":from,"v":direction*180,"life":4.0,"hostile":true})
		target_time=1.65
func _burst(p:Vector2,c:Color,count:int,speed:float):
	for i in range(count):
		particles.append({"p":p,"v":Vector2(rng.randf_range(-1,1),rng.randf_range(-1,.3))*speed,"life":rng.randf_range(.12,.32),"c":c})
func _update_effects(dt):
	for i in range(shots.size()-1,-1,-1):
		var s=shots[i];var previous:Vector2=s.p;s.p+=s.v*dt;s.life-=dt
		s["age"]=s.get("age",0.0)+dt;s["travel"]=s.get("travel",0.0)+s.v.length()*dt
		var remove=s.life<=0 or s.p.x<0 or s.p.x>expedition.width() or s.p.y<0 or s.p.y>H
		if not remove and expedition.is_depth() and s.p.y>310:
			remove=true;_burst(Vector2(s.p.x,310),Color("#73929e"),5,48)
		if not remove and not expedition.is_depth():
			# Swept collision on the actual ground contour (not decorative pixels).
			# One-way ledges deliberately permit energy fire from either side.
			for poly in terrain:
				for k in range(poly.size()-3):
					var hit=Geometry2D.segment_intersects_segment(previous,s.p,poly[k],poly[k+1])
					if hit!=null:
						remove=true;_burst(hit,Color("#73929e"),5,48);break
		if not remove and s.hostile and s.p.distance_to(actor.position+Vector2(0,-32))<27:
			if shield and (s.p.x-actor.position.x)*face>=-5:
				shield_hit_angle=clampf(atan2(s.p.y-(actor.position.y-33),maxf(2.0,(s.p.x-actor.position.x)*face-14)), -1.15,1.15)
				var reflect_to=expedition.reflect_target(s) if expedition.is_depth() else (Vector2(BOSS_X,244) if s.get("boss",false) else (_enemy_pos() if s.get("enemy",false) and not enemy_defeated else Vector2(TARGET_X,244)))
				s.hostile=false;s["reflected"]=true;s.v=(reflect_to-s.p).normalized()*(560 if resonance else 460);s.life=2
				s.age=0.0;s.travel=0.0;energy_events["reflection"]+=1
				reflects+=1;shield_impact=.18;shield_charge=maxf(0,shield_charge-(2 if expedition.lattice else 4));shake=2.0;_burst(s.p,BLUE,11,85);sfx("shield_sfx",-7,1.17)
			else:
				remove=true;shake=2.2;_burst(s.p,GOLD,9,55);sfx("impact",-10);note="Face the incoming pulse and shield.";note_time=2
				if s.get("enemy",false) or s.get("boss",false) or s.has("depth_enemy") or s.get("weigh",false):_hurt(12)
		if not remove and not s.hostile and expedition.is_depth():
			remove=expedition.hit(s)
			if dialogue_kind!="":return
		if not remove and not expedition.is_depth() and not s.hostile and not enemy_defeated and (s.p-_enemy_pos()).length()<40:
			_hit_enemy(s.p)
			if s.get("charged",false) and not enemy_defeated:_hit_enemy(s.p)
			remove=true
		if not expedition.is_depth() and not remove and not s.hostile and chapter_entered and not boss_defeated and s.p.distance_to(Vector2(BOSS_X,242))<52:
			if s.get("boss",false) and boss_intro_seen and dialogue_kind=="":
				boss_reflected+=1;boss_hp=maxi(0,3-boss_reflected);boss_flash=.18
				_burst(s.p,GOLD,12,90)
				if boss_hp<=0:
					boss_defeated=true;boss_state="yield";_begin_dialogue("outro");return
				else:
					boss_state="exposed";boss_clock=0
					note="The Custodian lowers his guard.";note_time=2
			else:
				boss_blocked+=1;_burst(s.p,BLUE,5,35)
				if boss_blocked==1:
					note="The cannon cannot pierce his shell.";note_time=3
			remove=true
		if not expedition.is_depth() and not remove and not s.hostile and s.p.distance_to(Vector2(TARGET_X,244))<24:
			target_hp-=1;hits+=1;flash=.16;remove=true;_burst(s.p,GOLD,11,65)
			energy_events["target"]+=1
			energy_impacts.append({"p":s.p,"age":0.0})
			if energy_impacts.size()>24:energy_impacts.pop_front()
			if s.get("reflected",false) and not relay_quiet:
				relay_quiet=true;target_hp=0;player_hp=mini(max_integrity,player_hp+8)
				note="The relay falls silent. Its own signal was the key.";note_time=3.5
			elif target_hp<=0 and not relay_quiet:
				target_hp=4;note="The relay absorbs the blast.";note_time=2.5
		if remove:shots.remove_at(i)
	for i in range(energy_impacts.size()-1,-1,-1):
		energy_impacts[i].age+=dt
		if energy_impacts[i].age>=IMPACT_DURATION:energy_impacts.remove_at(i)
	for i in range(particles.size()-1,-1,-1):
		var p=particles[i];p.p+=p.v*dt;p.v.y+=130*dt;p.life-=dt
		if p.life<=0:particles.remove_at(i)
	if not expedition.is_depth():_update_rain(dt)
func _surface_at(x:float,y0:float,y1:float)->float:
	var result=999.0
	for poly in terrain:
		if x<poly[0].x or x>poly[poly.size()-2].x:continue
		for j in range(poly.size()-3):
			var a=poly[j];var b=poly[j+1]
			if x>=a.x and x<=b.x and b.x>a.x:
				var y=lerpf(a.y,b.y,(x-a.x)/(b.x-a.x))
				if y0<=y and y1>=y:result=minf(result,y)
	for r in ledges:
		if x>=r.position.x and x<=r.end.x and y0<=r.position.y and y1>=r.position.y:result=minf(result,r.position.y)
	return result
func _update_storm(dt:float):
	var target_shelter=1.0 if expedition.is_depth() else smoothstep(2790.0,3100.0,actor.position.x)
	shelter=lerpf(shelter,target_shelter,1.0-exp(-3.5*dt))
	if not expedition.is_depth():storm_clock-=dt
	else:thunder_delay=-1
	storm_light=move_toward(storm_light,0.0,dt*1.7)
	if storm_clock<=0:
		storm_clock=weather_rng.randf_range(13.0,24.0)
		storm_light=.85
		thunder_delay=weather_rng.randf_range(.7,1.55)
		storm_events+=1
	if thunder_delay>=0:
		thunder_delay-=dt
		if thunder_delay<=0:
			thunder_delay=-1
			sfx("storm_thunder",lerpf(-6.0,-22.0,shelter),weather_rng.randf_range(.93,1.05))
	current_gust=.5+.5*sin(time*.37+sin(time*.17)*2)
	if not testing:
		ambience.volume_db=lerpf(ambience.volume_db,-55.0 if expedition.is_depth() else lerpf(-12.0,-29.0,shelter)+current_gust*4.0*(1.0-shelter),dt*1.8)
		shield_hum.volume_db=lerpf(shield_hum.volume_db,-20.0 if shield else -55.0,dt*(8.0 if shield else 12.0))
		var in_boss=not expedition.is_depth() and chapter_entered and boss_intro_seen and dialogue_kind=="" and not boss_defeated and actor.position.x>BOSS_X-360
		music.volume_db=lerpf(music.volume_db,(-55.0 if expedition.is_depth() else (-48.0 if in_boss else -12.0))-(3.0 if fire_pose>0 or shield else 0.0),dt*2.8)
		if in_boss and not chapter_music.playing and not testing and chapter_music.stream:chapter_music.play()
		chapter_music.volume_db=lerpf(chapter_music.volume_db,-11.0 if in_boss else -55.0,dt*2.8)
	for i in range(puddle_ripples.size()-1,-1,-1):
		puddle_ripples[i].age+=dt
		if puddle_ripples[i].age>.50:puddle_ripples.remove_at(i)
func _update_rain(dt:float):
	rain_wind=0.15+0.40*current_gust+0.07*sin(time*2.1)
	var camera_delta=camera_x-weather_camera;weather_camera=camera_x

	for i in range(rain.size()):
		var r:Vector4=rain[i]
		var old_y=r.y
		r.x-=r.z*dt*rain_wind+camera_delta*(.12 if r.w==0 else (.68 if r.w==1 else 1.12));r.y+=r.z*dt
		var hit=999.0
		# The middle rain plane actually strikes the exposed armor and active shield.
		# Near foreground rain still passes in front, preserving visual depth.
		if r.w==1 and shelter<.85 and is_instance_valid(actor):
			var dx=r.x+camera_x-actor.position.x
			var head_y=actor.position.y-61.0
			var shield_y=actor.position.y-33.0
			if absf(dx)<7.0 and old_y<=head_y and r.y>=head_y:
				hit=head_y;rain_armor_hits+=1
				if armor_rain.size()<24:armor_rain.append({"p":Vector2(r.x+camera_x,hit),"age":0.0,"shield":false})
			elif shield and dx*face>16 and dx*face<39:
				var arc_y=shield_y-sqrt(maxf(0.0,1.0-pow((dx*face-14.0)/27.0,2.0)))*28.0
				if old_y<=arc_y and r.y>=arc_y:
					hit=arc_y;rain_armor_hits+=1
					if armor_rain.size()<24:armor_rain.append({"p":Vector2(r.x+camera_x,hit),"age":0.0,"shield":true})
		if hit==999 and shelter<.85 and (r.w==1 or r.w==2):
			hit=_surface_at(r.x+camera_x,old_y,r.y)
		if hit<999:
			rain_hits+=1
			if puddle_ripples.size()<70 and weather_rng.randf()<.25:
				for pool in puddles:
					if absf(pool.p.x-r.x-camera_x)<pool.width*.5 and absf(pool.p.y-hit)<2:
						puddle_ripples.append({"p":Vector2(r.x+camera_x,hit),"age":0.0});ripple_events+=1;break
			if rain_splashes.size()<170 and rng.randf()<.56:
				rain_splashes.append({"p":Vector2(r.x+camera_x,hit),"age":0.0,"life":rng.randf_range(.12,.25)})
			r.y=-rng.randf_range(5,45);r.x=rng.randf_range(0,W+25)
		elif r.y>H+15:r.y=-rng.randf_range(0,45)
		if r.x< -28:r.x=W+rng.randf_range(0,24)
		if r.x>W+28:r.x=-rng.randf_range(4,25)
		rain[i]=r
	for i in range(armor_rain.size()-1,-1,-1):
		armor_rain[i].age+=dt
		if armor_rain[i].age>.19:armor_rain.remove_at(i)
	for i in range(rain_splashes.size()-1,-1,-1):
		var q=rain_splashes[i];q.age+=dt
		if q.age>=q.life:rain_splashes.remove_at(i)
func _draw_rain(layer:int,cx:float):
	var exposure=1.0-shelter*(.75 if layer==0 else 1.0)
	if exposure<.015:return
	for r in rain:
		if int(r.w)!=layer:continue
		var x=floorf(r.x*DENSITY)/DENSITY;var y=floorf(r.y*DENSITY)/DENSITY
		var variation=fposmod(r.z,31.0)/31
		var gust_band=.48+.52*sin(x*.018+y*.009+time*.95)
		var wind=rain_wind+.08*sin(y*.025+time*.95)
		var length=(1.1 if layer==0 else (7.0 if layer==1 else 18.5))*(.65+variation*.8)
		var strength=(.11 if layer==0 else (.28 if layer==1 else .37))*(.55+.45*gust_band)*(.65+.35*variation)*exposure
		var c=Color(.55+storm_light*.24,.72+storm_light*.12,.89,strength)
		if layer==0:
			draw_rect(Rect2(x,y,.5,.5),c)
			if int(r.z)%3==0:draw_rect(Rect2(x+.5,y-1,.5,.5),Color(c,strength*.5))
		else:
			var bottom=Vector2(x,y)
			var mid=bottom+Vector2(length*wind*.37,-length*.37)
			var tail=bottom+Vector2(length*wind,-length)
			# Water streaks have a luminous head, irregular thinner tails and depth.
			draw_line(bottom,mid,Color(c,strength*1.28),.5 if layer==1 else 1.0,false)
			draw_line(mid,tail,Color(c,strength*.48),.5,false)
			if layer==2 and variation>.67:draw_rect(Rect2(bottom-Vector2(.5,.5),Vector2(1,1.5)),Color(c,strength*.75))
	if layer==1:
		for q in rain_splashes:
			var u=q.age/q.life;var p=q.p-Vector2(cx,0);var w=1.0+u*5
			var a=Color(.61,.79,.87,(1-u)*.63*exposure)
			draw_line(p+Vector2(-w,0),p+Vector2(-w*.6,-sin(u*PI)*3.5),a,.5,false)
			draw_line(p+Vector2(w,0),p+Vector2(w*.6,-sin(u*PI)*3.5),a,.5,false)
			if u<.55:draw_rect(Rect2(p-Vector2(0,2+sin(u*PI)),Vector2(.5,1)),a)
func _draw_armor_rain(cx:float):
	for q in armor_rain:
		var u:float=q.age/.19
		var p:Vector2=q.p-Vector2(cx,0)
		var c=Color(.70,.94,1.0,(1-u)*(.85 if q.shield else .52)*(1.0-shelter))
		var yy=-sin(u*PI)*3.8
		for i in [-1,1]:
			var d=Vector2(i*(1.0+u*7),yy)
			draw_line(p+d,p+d+Vector2(i*1.0,-.9),c,.5,false)
		if u<.28:draw_rect(Rect2(p-Vector2(.5,1.0),Vector2(1,1)),c)
func _mist(name:String,y:float,speed:float,cx:float,opacity:float):
	if not textures.has(name):return
	var t:Texture2D=textures[name]
	var w:float=t.get_width()/DENSITY
	var h:float=t.get_height()/DENSITY
	var x=-fposmod(cx*speed+time*(3.5+speed*9),w)
	while x<W:
		draw_texture_rect(t,Rect2(x,y,w,h),false,Color(1,1,1,opacity));x+=w
func _glow(p:Vector2,radius:float,opacity:float):
	if textures.has("energy_glow"):
		draw_texture_rect(textures["energy_glow"],Rect2(p-Vector2.ONE*radius,Vector2.ONE*radius*2),false,Color(1,1,1,opacity))

func _draw_puddles(cx:float):
	for pool in puddles:
		var p:Vector2=pool.p-Vector2(cx,0)
		if p.x<-40 or p.x>W+40:continue
		var w:float=pool.width
		draw_rect(Rect2(p.x-w*.5,p.y,w,1.33),Color(.12,.23,.29,.82))
		draw_line(p+Vector2(-w*.44,.67),p+Vector2(w*.37,.67),Color(.38,.56,.66,.45+storm_light*.26),.67,false)
		for i in range(3):
			var xx=p.x-w*.5+fposmod(float(i)*13.0+time*(3.0+i),w)
			draw_rect(Rect2(xx,p.y,2.0+i,.67),Color(.54,.73,.79,.23+storm_light*.2))
	for r in puddle_ripples:
		var p:Vector2=r.p-Vector2(cx,0)
		var u:float=r.age/.5
		var w:float=1+u*6.0
		var col=Color(.59,.77,.84,(1-u)*.64)
		draw_line(p+Vector2(-w,0),p+Vector2(-w*.4,-.67),col,.67,false)
		draw_line(p+Vector2(w*.4,-.67),p+Vector2(w,0),col,.67,false)
func _process(dt):
	if is_instance_valid(actor) and presentation!=null:presentation.tick(dt)
	queue_redraw()
func label(t:String,x:float,y:float,size:int=11,c:Color=PALE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func box(x:float,y:float,w:float,h:float,c:Color):
	draw_rect(Rect2(roundf(x),roundf(y),w,h),c)
func tex(n:String,p:Vector2):
	if textures.has(n):draw_texture(textures[n],p.round())
func _tile(n:String,offset:float):
	if not textures.has(n):return
	var t:Texture2D=textures[n];var w=t.get_width()
	var x=-fposmod(offset,w)
	while x<W:draw_texture(t,Vector2(roundf(x),0));x+=w
func _draw():
	if not is_instance_valid(actor):return
	var cx=roundf((camera_x+sin(time*90)*shake)*CANVAS_DENSITY)/CANVAS_DENSITY
	if expedition!=null and expedition.is_depth():
		expedition.draw(cx);return
	if textures.has("panorama"):
		var t:Texture2D=textures["panorama"]
		var progress=clampf(camera_x/(SHORE_END-W),0,1)
		var sh=minf(float(t.get_height()),float(t.get_width())*float(H)/W)*lerpf(.94,.86,progress)
		var sw=sh*float(W)/H
		var u=progress*(float(t.get_width())-sw)
		draw_texture_rect_region(t,Rect2(0,0,W,H),Rect2(u,(t.get_height()-sh)*.42,sw,sh))
	else:
		tex("sky",Vector2.ZERO);_tile("ridge",cx*.12);_tile("exterior",cx*.28);_tile("near_ridge",cx*.46)
	if textures.has("cathedral") and cx>2400:
		var t:Texture2D=textures["cathedral"]
		var u=clampf((cx-2400.0)/float(WORLD-W-2400),0,1)
		var sw=float(t.get_height())*W/H
		draw_texture_rect_region(t,Rect2(0,0,W,H),Rect2(u*maxf(0,t.get_width()-sw),0,sw,t.get_height()),Color(1,1,1,clampf((cx-2400)/300.0,0,1)))
	if storm_light>0 and shelter<.98:
		draw_rect(Rect2(0,0,W,H),Color(.38,.57,.75,storm_light*.14*(1.0-shelter)))
	_mist("mist_distant",170,.29,cx,.72)
	_mist("mist_distant",225,.43,cx,.65)
	_draw_rain(0,cx)
	# Low foreground haze and broken rock. Terrain polygons match collision.
	for poly in terrain:
		var p=PackedVector2Array()
		for v in poly:p.append(v-Vector2(cx,0))
		pass
		for i in range(poly.size()-3):
			var a=poly[i]-Vector2(cx,0);var b=poly[i+1]-Vector2(cx,0)
			if b.x<0 or a.x>W:continue
			# Map each site-specific, opaque terrain strip in world coordinates.
			var wa=poly[i].x
			var wb=poly[i+1].x
			var cursor=wa
			while cursor<wb-.001:
				var zone=clampi(int(cursor/960.0),0,2)
				var z_end=minf(wb,float((int(cursor/960.0)+1)*960))
				var ta=(cursor-wa)/(wb-wa)
				var tb=(z_end-wa)/(wb-wa)
				var pa=a.lerp(b,ta)
				var pb=a.lerp(b,tb)
				var name=["ground_wreck","ground_shore","ground_ruins"][zone]
				var t:Texture2D=textures.get(name,textures["terrain_tile"])
				var u0=fposmod(cursor,960.0)/960.0
				var u1=u0+(z_end-cursor)/960.0
				var points=PackedVector2Array()
				var uv=PackedVector2Array()
				var pieces=maxi(1,ceili((pb.x-pa.x)/8.0))
				for j in range(pieces+1):
					var q=float(j)/pieces
					var v=pa.lerp(pb,q)
					var wx=v.x+cx
					v.y+=1.5*sin(wx*.47)+1.1*sin(wx*1.29)-.7
					points.append(v);uv.append(Vector2(lerpf(u0,u1,q),0))
				points.append(Vector2(pb.x,H));points.append(Vector2(pa.x,H))
				uv.append(Vector2(u1,1));uv.append(Vector2(u0,1))
				draw_polygon(points,PackedColorArray([Color.WHITE]),uv,t)
				# A thin pixel-dark edge and small stone glints mark the genuine collision surface.
				pass
				cursor=z_end
		for i in range(int(poly[0].x)+30,int(poly[poly.size()-2].x)-20,55):
			var sy=284.0
			for j in range(poly.size()-3):
				var a=poly[j];var b=poly[j+1]
				if i>=a.x and i<=b.x and b.x>a.x:sy=lerpf(a.y,b.y,(i-a.x)/(b.x-a.x));break
			if i-cx< -25 or i-cx>W+25:continue
			if textures.has("debris_tile") and i%3==0:
				var t:Texture2D=textures["debris_tile"]
				var sw=100.0
				var ox=float((i*7)%maxi(1,t.get_width()-100))
				draw_texture_rect_region(t,Rect2(i-cx,sy-14,35,14),Rect2(ox,0,sw,t.get_height()))
			else:
				for k in range(3):draw_line(Vector2(i-cx+k*3,sy),Vector2(i-cx+k*3-2,sy-4-(i+k*3)%7),Color("#607d78"),1)
	for r in ledges:
		if r.end.x-cx<0 or r.position.x-cx>W:continue
		var p=r.position-Vector2(cx,0)
		var zone=clampi(int(r.position.x/960.0),0,2)
		var name=["ground_wreck","ground_shore","ground_ruins"][zone]
		var t:Texture2D=textures.get(name,textures["terrain_tile"])
		var src_w=float(t.get_width())*.19
		var ox=fposmod(r.position.x*2.17,float(t.get_width())-src_w)
		# Invisible rectangular supports; visible silhouettes are overlapping irregular rocks.
		if not rock_variants.is_empty():
			var base:Texture2D=rock_variants[int(r.position.x)%rock_variants.size()]
			draw_texture_rect(base,Rect2(p.x-4,p.y-4,r.size.x+8,29),false,Color(.78,.87,.95))
			var count=ceili(r.size.x/29.0)
			for k in range(count):
				var rock:Texture2D=rock_variants[(k+int(r.position.x))%rock_variants.size()]
				var rw=27.0+float((k*7+int(r.position.x))%11)
				var xx=p.x+k*r.size.x/count-4
				var yy=p.y-3.0-float(k%3)*1.25
				draw_texture_rect(rock,Rect2(xx,yy,rw,18+float(k%4)*3),false,Color(.82,.91,.98))

	# Irregular rock outcrops at gap edges hide the former hard cuts.
	if not rock_variants.is_empty():
		for k in range(30):
			var xx=80+k*150+(k*29)%43
			if xx-cx < -70 or xx-cx>W+70:continue
			var sy=_surface_at(float(xx),250,310)
			if sy>360:continue
			var rock:Texture2D=rock_variants[k%rock_variants.size()]
			var rw=28+(k*31)%39
			draw_texture_rect(rock,Rect2(xx-cx-rw*.5,sy-10-(k%3)*3,rw,24+(k%4)*3),false,Color(.75,.85,.94))
	# Small foreground fragments and wet luminous veins, fixed to the ground.
	for k in range(115):
		var xx=18+k*39+(k*17)%19
		if xx-cx< -18 or xx-cx>W+18:continue
		var sy=_surface_at(float(xx),250,310)
		if sy>360:continue
		var x=xx-cx
		var h=2+(k*11)%8
		draw_colored_polygon(PackedVector2Array([Vector2(x-4,sy),Vector2(x-2,sy-h),Vector2(x+2,sy-h+1),Vector2(x+5,sy)]),Color("#253945"))
		draw_line(Vector2(x-2,sy-h),Vector2(x+2,sy-h+1),Color("#607e88"),.5)
		if k%5==0:box(x+3,sy-1,2,.5,Color(.35,.62,.65,.58))
	# Wet highlights and runoff are broken, never a continuous straight line.
	for r in ledges:
		if r.end.x-cx<0 or r.position.x-cx>W:continue
		for i in range(4):
			var x=r.position.x+3+i*18-cx
			draw_rect(Rect2(x,r.position.y+.67,2+(i%3),.67),Color(.43,.67,.73,.5))
		for k in range(3):
			var drip=fposmod(time*(42.0+k*13)+r.position.x+k*11.0,43.0)
			var xx=r.end.x-cx-(2.0+k*3.5)
			var alpha=.44*(1-drip/48.0)
			draw_rect(Rect2(xx,r.position.y+9+drip,.5,2.5+k),Color(.54,.76,.86,alpha*(1.0-shelter)))
			if k==0:draw_rect(Rect2(xx-.5,r.position.y+9+drip,1,.5),Color(.7,.87,.91,alpha*.8*(1.0-shelter)))
	_draw_puddles(cx)
	_mist("mist_near",255,.78,cx,.55)
	_draw_rain(1,cx)
	# Small amber locator lights; practice beacon rather than an enemy.
	for xx in [55,710,1085,1580,1995,2355,2770]:
		box(xx-cx-3,265,6,19,Color("#344957"));box(xx-cx-1,266,2,4,GOLD)
	if not enemy_defeated:
		_draw_enemy(cx)
	_draw_boss(cx)
	_draw_cache(cx)
	var target=Vector2(TARGET_X-cx,244)
	_draw_relay(target)
	for s in shots:
		var p=s.p-Vector2(cx,0)
		var frame=int(s.get("age",0.0)*36.0)%12
		# The wake grows behind the shot only after it leaves the cannon.
		var clip=maxi(0,172-roundi(float(s.get("travel",0.0))*FX_DENSITY)-8)
		if not s.hostile:_glow(p,34 if s.get("charged",false) else 24,.62)
		_draw_energy("hostile" if s.hostile else "bolt",frame,p,s.v.angle(),1,clip,Color(1.0,1.0,.6) if s.get("charged",false) else Color.WHITE)
	for effect in energy_impacts:
		_draw_energy("impact",_fx_frame(effect.age/IMPACT_DURATION,12),effect.p-Vector2(cx,0))
	for p in particles:
		box(p.p.x-cx,p.p.y,2,2,Color(p.c,maxf(0,p.life*3)))
	expedition.draw_shore(cx)
	_draw_actor(cx)
	_draw_armor_rain(cx)
	_draw_rain(2,cx)
	if hurt_timer>.68:draw_rect(Rect2(0,0,W,H),Color(.49,.22,.12,(hurt_timer-.68)*.22))
	if storm_light>0:draw_rect(Rect2(0,0,W,H),Color(.32,.47,.58,storm_light*.055*(1.0-shelter)))
	_draw_hud()
	if expedition.map_open:expedition.draw_map()
	if dialogue_kind!="":_draw_dialogue()
	if not presentation.acquisition.is_empty():presentation.draw_acquisition()
	if title_screen:_draw_title()
func _draw_relay(p:Vector2):
	if p.x< -60 or p.x>W+60:return
	var base=PackedVector2Array([p+Vector2(-16,35),p+Vector2(-10,19),p+Vector2(-7,9),p+Vector2(7,9),p+Vector2(11,19),p+Vector2(17,35)])
	draw_colored_polygon(base,Color("#24313e"))
	draw_line(p+Vector2(-10,19),p+Vector2(-16,35),Color("#758789"),1.0,false)
	draw_line(p+Vector2(9,19),p+Vector2(15,35),Color("#111c28"),2.0,false)
	for j in range(3):
		box(p.x-12+j*8,p.y+28,5,3,Color("#4f6268"))
	var ring=PackedVector2Array()
	for j in range(9):ring.append(p+Vector2.from_angle(j*TAU/8.0+PI/8)*19)
	draw_colored_polygon(ring,Color("#182a36"))
	draw_polyline(ring,Color("#7d8b8a"),1.5,false)
	draw_circle(p,12,Color("#38535c"))
	_glow(p,26,.12 if relay_quiet else (.7 if flash>0 else .30+.12*sin(time*3)))
	draw_circle(p,7,Color("#40545b") if relay_quiet else (Color("#e2cc96") if flash>0 else Color("#599aaa")))
	draw_circle(p,3,Color("#d7f6fa"))
	# Visual charge telegraph before the pulse.
	if target_time<.35 and not relay_quiet:
		draw_arc(p,10.0+target_time*20,0,TAU,24,Color(.7,.9,1,.8),.65,false)
	for j in range(4):box(p.x-13+j*7,p.y+17,4,2,GOLD if j<target_hp else Color("#293845"))
func _draw_enemy(cx:float):
	var p=_enemy_pos()-Vector2(cx,0)
	if p.x< -100 or p.x>W+100:return
	var i=int(enemy_anim*7)%4
	if enemy_state=="windup":i=5
	elif enemy_state=="attack":i=6
	elif enemy_state=="stagger":i=7
	elif enemy_state=="recover":i=4
	if enemy_frames.size()==8:
		var t:Texture2D=enemy_frames[i]
		var size=t.get_size()/4.0
		draw_set_transform(p+Vector2(0,30),0,Vector2(-enemy_face,1))
		draw_texture_rect(t,Rect2(Vector2(-size.x*.5,-size.y),size),false,Color(1.0,1.0,1.0) if enemy_flash<=0 else Color(1.6,1.4,1.0))
		draw_set_transform(Vector2.ZERO)
	else:
		draw_circle(p,19,Color("#526874"),true,-1,false)
	if enemy_state=="windup":
		var pulse=1.0-enemy_timer/.62
		_glow(p+Vector2(enemy_face*30,-2),16,.30+pulse*.32)
		draw_circle(p+Vector2(enemy_face*30,-2),2.2+2.0*pulse,GOLD)
	if absf(actor.position.x-enemy_x)<280:
		box(p.x-19,p.y-35,38,2,Color("#14212c"));box(p.x-19,p.y-35,38*enemy_hp/5.0,2,GOLD)
func _animation_selection()->Array:
	var state="idle";var index=0
	var moving=absf(actor.velocity.x)>16
	if ground and land>land_total-.08 and fire_pose<=0 and not Input.is_action_pressed("fire"):
		state="land_run" if landing_moving else "land_seq";index=mini(10,int((1-land/land_total)*11))
	elif shield:
		if shield_time<.22:state="shield_deploy";index=mini(10,int(shield_time/.22*11))
		elif moving and ground:state="shield_walk";index=posmod(int(floorf(run_cycle*12)),12)
		else:state="shield_deploy";index=10
	elif shield_release>0:
		state="shield_retract";index=clampi(int((1-shield_release/.24)*11),0,10)
	elif fire_pose>0 or (Input.is_action_pressed("fire") and not shield):
		if not ground and frames.has("air_fire"):
			state="air_up" if aim.y<-.9 and frames.has("air_up") else ("air_diag" if aim.y<0 and frames.has("air_diag") else "air_fire")
			index=0 if actor.velocity.y<-115 else (1 if actor.velocity.y<-20 else (2 if actor.velocity.y<95 else 3))
		elif aim.y<-.9:state="up"
		elif aim.y<0:state="aim_fire";index=clampi(2+int(minf(fire_anim,.18)/.18*6),2,8)
		elif moving and ground:state="run_fire" if gait_run else "walk_fire";index=posmod(int(floorf(run_cycle*frames[state].size())),frames[state].size())
		elif frames.has("aim_hold"):
			state="aim_hold";index=1 if fire_anim<.055 else (2 if fire_anim<.13 else 3)
		else:state="fire_seq";index=2
	elif not ground:
		if flip_active and flip_progress<1.0:state="forward_flip";index=mini(FLIP_FRAME_COUNT-1,int(flip_progress*FLIP_FRAME_COUNT))
		elif actor.velocity.y< -75:state="jump_seq";index=clampi(int(jump_anim/.28*11),0,10)
		else:
			state="air_descend"
			index=clampi(int(6+descent_progress*5),6,10) if descent_from_flip else clampi(int(descent_progress*11),0,10)
	elif land>0 and not landing_moving:state="land_seq";index=clampi(int((1-land/land_total)*11),0,10)
	elif Input.is_action_pressed("down"):state="crouch"
	elif motion_pose>0 and absf(actor.velocity.x)<=16:state="idle"
	elif moving:state="run" if gait_run else "walk";index=posmod(int(floorf(run_cycle*frames[state].size())),frames[state].size())
	else:index=int(idle_cycle*12)%12
	return [state,index]
func _draw_actor(cx:float):
	var selection=_animation_selection()
	var state:String=selection[0];var index:int=selection[1]
	var t:Texture2D
	if frames.has(state):
		var arr=frames[state];t=arr[index%arr.size()]
	else:
		var legacy={"air_descend":"fall","land_run":"land","forward_flip":"rise","jump_seq":"rise","land_seq":"land","shield_deploy":"shield","shield_walk":"shield","shield_retract":"idle","fire_seq":"fire","run_fire":"fire","aim_fire":"updiag"}
		var key=legacy.get(state,"idle")
		t=frames.get(key,[textures["idle"]])[0]
	last_frame=state+":"+str(index)
	var pos=actor.position-Vector2(cx+(0 if _is_gait(state) else face*recoil),0)
	if t:
		var scale=4.0 if t.get_width()==400 else DENSITY
		var size=t.get_size()/scale
		if ground:pos.y=actor.position.y+_ground_visual_offset(state,index)
		draw_set_transform(pos,0,Vector2(flip_direction if state=="forward_flip" else face,1))
		draw_texture_rect(t,Rect2(Vector2(-size.x/2,-size.y),size),false)
		draw_set_transform(Vector2.ZERO)
	if shield or shield_release>0:
		var effect=_shield_fx_state()
		var p=pos+Vector2(face*14,-33)
		var power=clampf(shield_charge/30.0,.58,1)
		_glow(p+Vector2(face*13,0),39,.52*power)
		_draw_energy(effect[0],effect[1],p,0.0,face,0,Color(1,1,1,power))
		# A successful reflect creates an expanding ripple localized on the rim,
		# following the moving actor rather than remaining fixed on screen.
		if shield_impact>0:
			var hit=p+Vector2(face*cos(shield_hit_angle)*19.3,sin(shield_hit_angle)*31.3)
			_draw_energy("impact",_fx_frame(1-shield_impact/.18,12),hit)
	if expedition.charge_time>0:
		var tip=actor.position+_barrel_offset()-Vector2(cx,0)
		var charge=clampf(expedition.charge_time/.55,0,1)
		_glow(tip,12+charge*20,.25+.5*charge)
		draw_arc(tip,6+charge*8,time*8,time*8+PI*1.6,24,Color(GOLD,.4+.5*charge),1.4,false)
	if muzzle_flash>0:
		_glow(muzzle_world-Vector2(cx,0),36,muzzle_flash/MUZZLE_DURATION)
		_draw_energy("muzzle",_fx_frame(1-muzzle_flash/MUZZLE_DURATION,12),muzzle_world-Vector2(cx,0),muzzle_aim.angle())
func _fx_frame(progress:float,count:int)->int:
	return clampi(int(progress*count),0,count-1)
func _shield_fx_state()->Array:
	if shield:
		if shield_time<.22:return ["shield_open",_fx_frame(shield_time/.22,12)]
		return ["shield_live",int((shield_time-.22)*30.0)%24]
	if shield_release_from<.98:
		# A quick tap reverses the exact partially deployed field with no pop.
		return ["shield_open",_fx_frame(shield_release_from*shield_release/.24,12)]
	return ["shield_close",_fx_frame(1-shield_release/.24,12)]
func _draw_energy(name:String,frame:int,where:Vector2,angle:float=0.0,flip:int=1,clip_left:int=0,tint:Color=Color.WHITE):
	var spec=FX_SPEC[name]
	var size:Vector2i=spec[0]
	var anchor:Vector2=spec[1]
	var i=clampi(frame,0,int(spec[2])-1)
	var col=i%6
	var row=int(i/6)
	var region=Rect2(Vector2(col*size.x+clip_left,row*size.y),Vector2(size.x-clip_left,size.y))
	var destination=Rect2((Vector2(clip_left,0)-anchor)/FX_DENSITY,region.size/FX_DENSITY)
	# Native nearest-neighbor pixel atlas, no blurry texture rescaling.
	draw_set_transform(where.round(),angle,Vector2(flip,1))
	draw_texture_rect_region(energy_atlases[name],destination,region,tint)
	draw_set_transform(Vector2.ZERO)
func _draw_hud():
	presentation.hud()
	if time<10:label("A/D MOVE   SPACE JUMP   X FIRE   C SHIELD   E INTERACT   TAB MAP",100,349,10,Color(PALE,clampf((10-time)/2,0,1)))
	if debug:
		box(8,45,236,57,Color(.02,.035,.05,.88))
		label("vx %.1f  vy %.1f  %s"%[actor.velocity.x,actor.velocity.y,last_frame],15,62,11,PALE)
		label("ground %s   coyote %.3f  buffer %.3f"%[ground,coyote,buffer],15,78,10,PALE)
		label("x %.1f  y %.1f  atlas %s"%[actor.position.x,actor.position.y,use_atlas],15,94,10,PALE)
	if paused:presentation.pause_panel()
func _test():
	await get_tree().physics_frame
	for i in range(5):await get_tree().physics_frame
	assert(actor.is_on_floor(),"spawn floor")
	Input.action_press("right")
	for i in range(24):await get_tree().physics_frame
	assert(actor.velocity.x>160 and actor.position.x>135,"acceleration")
	print("PASS acceleration")
	Input.action_release("right")
	for i in range(20):await get_tree().physics_frame
	assert(absf(actor.velocity.x)<1,"brake")
	print("PASS brake")
	var y=actor.position.y
	Input.action_press("jump")
	for i in range(43):await get_tree().physics_frame
	var height=y-actor.position.y
	Input.action_release("jump")
	assert(height>55,"full jump")
	for i in range(100):await get_tree().physics_frame
	assert(actor.is_on_floor(),"land")
	print("PASS full jump height ",height)
	y=actor.position.y
	Input.action_press("jump")
	for i in range(8):await get_tree().physics_frame
	Input.action_release("jump")
	var high=y
	for i in range(80):
		await get_tree().physics_frame
		high=minf(high,actor.position.y)
	assert(y-high<height-10,"variable jump")
	print("PASS short jump height ",y-high)
	# Verify a press just after falling off an edge can still launch.
	actor.position=Vector2(366,225);actor.velocity=Vector2.ZERO
	for i in range(4):await get_tree().physics_frame
	Input.action_press("right");Input.action_press("sprint")
	for i in range(55):
		await get_tree().physics_frame
		if not actor.is_on_floor():break
	assert(not actor.is_on_floor() and coyote>0,"edge coyote window")
	Input.action_press("jump")
	for i in range(5):await get_tree().physics_frame
	assert(actor.velocity.y< -180,"coyote jump")
	Input.action_release("jump");Input.action_release("right");Input.action_release("sprint")
	print("PASS coyote jump")
	# Press jump shortly before landing; the buffer triggers a new jump.
	actor.position=Vector2(140,264);actor.velocity=Vector2(0,220);coyote=0;buffer=0
	for i in range(3):await get_tree().physics_frame
	Input.action_press("jump")
	var bubbled=false
	for i in range(28):
		await get_tree().physics_frame
		if actor.velocity.y< -100:bubbled=true;break
	Input.action_release("jump")
	assert(bubbled,"landing buffer")
	print("PASS buffered landing jump")

	Input.action_press("fire")
	for i in range(5):await get_tree().physics_frame
	Input.action_release("fire")
	assert(shots.size()>0,"fire")
	print("PASS fire")
	actor.position=Vector2(TARGET_X-120,284);actor.velocity=Vector2.ZERO
	face=1;Input.action_press("shield")
	shots.append({"p":actor.position+Vector2(22,-32),"v":Vector2(-160,0),"life":2.0,"hostile":true})
	for i in range(10):await get_tree().physics_frame
	Input.action_release("shield")
	assert(reflects>0 and shield_impact>0,"reflection and rim ripple trigger")
	print("PASS shield reflection")
	await _wait_frames(60)
	assert(relay_quiet,"reflected pulse quiets shore relay")
	print("PASS shore relay teaches reflection and stays quiet")
	_reset()
	actor.position=Vector2(635,284)
	Input.action_press("right");Input.action_press("sprint")
	for i in range(15):await get_tree().physics_frame
	Input.action_press("jump")
	for i in range(95):await get_tree().physics_frame
	Input.action_release("jump");Input.action_release("sprint");Input.action_release("right")
	assert(actor.position.x>805 and actor.position.y<300,"jump over shallow former gap")
	print("PASS running jump along continuous shore x=",actor.position.x)
	assert(use_atlas and frames.get("idle",[]).size()==12 and frames.get("run",[]).size()==32,"atlas incomplete")
	var total=0
	for key in frames:total+=frames[key].size()
	print("PASS atlas frame count ",total)
	assert(total>=150,"expanded animation library")
	assert(rain_hits>0,"rain collides with terrain")
	assert(audio_events.get("jump_foley",0)>0 and audio_events.get("land_heavy",0)+audio_events.get("land_soft",0)>0,"jump landing events")
	print("PASS rain surface contacts ",rain_hits," jump and landing audio triggers ",audio_events)
	_reset()
	for i in range(30):await get_tree().physics_frame
	var names={}
	Input.action_press("fire")
	for i in range(29):
		await get_tree().physics_frame
		var selection=_animation_selection();names[selection[0]+":"+str(selection[1])]=true
	Input.action_release("fire")
	assert(names.size()>=3 and names.has("aim_hold:1") and names.has("aim_hold:3"),"raised cannon recoil and recovery")
	print("PASS firing transitions ",names)
	for i in range(35):await get_tree().physics_frame
	Input.action_press("shield")
	var deploy={}
	for i in range(30):
		await get_tree().physics_frame
		var selection=_animation_selection();deploy[selection[0]+":"+str(selection[1])]=true
	assert(deploy.size()>=10,"shield deploy frames")
	Input.action_press("right")
	for i in range(20):await get_tree().physics_frame
	assert(_animation_selection()[0]=="shield_walk","shield movement")
	Input.action_release("right");Input.action_release("shield")
	var retract={}
	for i in range(28):
		await get_tree().physics_frame
		var selection=_animation_selection();retract[selection[0]+":"+str(selection[1])]=true
	assert(retract.size()>=10,"shield retract frames")
	assert(audio_events.get("shield_close",0)>0,"shield close event")
	print("PASS shield deploy, walk, retract ",deploy.size()," / ",retract.size()," frame states")
	Input.action_press("jump")
	var landing={}
	for i in range(190):
		await get_tree().physics_frame
		var selection=_animation_selection()
		if selection[0]=="land_seq":landing[selection[1]]=true
		if i==70:Input.action_release("jump")
	assert(landing.size()>=10,"landing frame progression")
	print("PASS weighted landing animation ",landing.size()," frames")
	for name in FX_SPEC:
		var spec=FX_SPEC[name];var tex:Texture2D=energy_atlases[name]
		assert(tex.get_width()==spec[0].x*6 and tex.get_height()>=spec[0].y*ceili(float(spec[2])/6),"effect atlas dimensions")
	_reset()
	for i in range(12):await get_tree().physics_frame
	Input.action_press("fire")
	var muzzle_frames={}
	var bolt_frames={}
	for i in range(23):
		await get_tree().physics_frame
		if muzzle_flash>0:muzzle_frames[_fx_frame(1-muzzle_flash/MUZZLE_DURATION,12)]=true
		for shot in shots:
			if not shot.hostile:bolt_frames[int(shot.age*36.0)%12]=true
	Input.action_release("fire")
	for i in range(22):
		await get_tree().physics_frame
		for shot in shots:
			if not shot.hostile:bolt_frames[int(shot.age*36.0)%12]=true
	assert(muzzle_frames.size()==12 and bolt_frames.size()==12,"animated muzzle and moving bolt")
	print("PASS energy muzzle/bolt progression ",muzzle_frames.size()," / ",bolt_frames.size()," distinct states")
	for i in range(20):await get_tree().physics_frame
	Input.action_press("shield")
	var open_frames={}
	var live_frames={}
	for i in range(140):
		await get_tree().physics_frame
		var state=_shield_fx_state()
		if state[0]=="shield_open":open_frames[state[1]]=true
		elif state[0]=="shield_live":live_frames[state[1]]=true
	assert(open_frames.size()==12 and live_frames.size()==24,"animated shield deploy and sustained loop")
	Input.action_release("shield")
	var close_frames={}
	for i in range(29):
		await get_tree().physics_frame
		var state=_shield_fx_state()
		if shield_release>0:close_frames[state[1]]=true
	assert(close_frames.size()==12,"animated shield collapse")
	print("PASS energized shield open/live/close ",open_frames.size()," / ",live_frames.size()," / ",close_frames.size())
	Input.action_press("shield")
	for i in range(9):await get_tree().physics_frame
	Input.action_release("shield")
	for i in range(3):await get_tree().physics_frame
	assert(_shield_fx_state()[0]=="shield_open" and _shield_fx_state()[1]<6,"partial deployment reverses")
	assert(energy_events["reflection"]>0,"reflection ripple event")
	print("PASS quick shield reversal and reflection reaction")
	shots.append({"p":Vector2(TARGET_X-10,244),"v":Vector2(560,0),"life":1.0,"hostile":false,"age":0.0,"travel":50.0})
	for i in range(3):await get_tree().physics_frame
	assert(energy_impacts.size()>0 and energy_events["target"]>0,"target impact created")
	for i in range(35):await get_tree().physics_frame
	assert(energy_impacts.is_empty(),"impact fades and is removed")
	print("PASS target impact expands, expires and is removed")
	_reset()
	for i in range(20):await get_tree().physics_frame
	var before=flip_count
	actor.position=Vector2(25,284)
	Input.action_press("jump")
	for i in range(20):await get_tree().physics_frame
	assert(not flip_active and flip_count==before,"stationary jump not a somersault")
	Input.action_release("jump")
	for i in range(80):await get_tree().physics_frame
	Input.action_press("right");Input.action_press("sprint")
	for i in range(23):await get_tree().physics_frame
	Input.action_press("jump")
	var roll_frames={}
	var desc_frames={}
	var running_lands={}
	for i in range(125):
		await get_tree().physics_frame
		var state=_animation_selection()
		if state[0]=="forward_flip":roll_frames[state[1]]=true
		if state[0]=="air_descend":desc_frames[state[1]]=true
		if state[0]=="land_run":running_lands[state[1]]=true
	Input.action_release("jump");Input.action_release("right");Input.action_release("sprint")
	assert(flip_count==before+1 and roll_frames.size()==FLIP_FRAME_COUNT,"sprinting jump displays every somersault pose")
	assert(desc_frames.size()>=2 and running_lands.size()>=3,"unfolds into descent and moving landing")
	print("PASS athletic descent ",desc_frames.size()," moving landing ",running_lands.size()," poses")
	for i in range(70):await get_tree().physics_frame
	assert(actor.is_on_floor() and not flip_active,"somersault restores landing")
	assert(frames.get("forward_flip",[]).size()==FLIP_FRAME_COUNT,"somersault atlas loaded")
	print("PASS running forward somersault ",roll_frames.size()," frames; stationary jump and landing preserved")
	assert(rain.size()==1180 and puddles.size()==11 and ripple_events>0 and rain_armor_hits>0,"storm and simulated puddle/armor contacts")
	assert(music.stream is AudioStreamWAV and music.stream.get_length()>111,"full original score loaded")
	assert(music.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD,"score loop")
	assert(shield_hum.stream is AudioStreamWAV and shield_hum.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD,"shield field loop")
	assert(ProjectSettings.get_setting("display/window/size/viewport_width")==2880 and ProjectSettings.get_setting("display/window/size/viewport_height")==1620,"native pixel density")
	assert(frames["run"][0].get_size()==Vector2(400,320),"native sprite detail")
	var before_storm=storm_events
	storm_clock=.01
	for i in range(6):await get_tree().physics_frame
	assert(storm_events==before_storm+1 and storm_light>0 and thunder_delay>0,"storm light schedules thunder")
	for i in range(220):await get_tree().physics_frame
	assert(audio_events.get("storm_thunder",0)>0,"thunder sound event")
	print("PASS 1180 rain particles, eleven pools, ",rain_armor_hits," armor/field rain contacts, 112s loop, light and delayed thunder")
	_reset()
	for i in range(10):await get_tree().physics_frame
	Input.action_press("fire")
	var held={}
	for i in range(95):
		await get_tree().physics_frame
		var selection=_animation_selection()
		held[selection[0]]=true
	assert(held.size()==1 and held.has("aim_hold"),"sustained fire never lowers cannon")
	Input.action_press("jump")
	var aerial=0
	for i in range(43):
		await get_tree().physics_frame
		if not ground and _animation_selection()[0]=="air_fire":aerial+=1
	Input.action_release("jump");Input.action_release("fire")
	assert(aerial>=30,"dedicated airborne firing")
	print("PASS sustained cannon aim and bent-leg aerial fire ",aerial," frames")
	assert(frames["air_diag"].size()==4 and frames["air_up"].size()==4,"angled airborne assets")
	assert(muzzle_anchors["air_up"].size()==4 and muzzle_anchors["run_fire"].size()==32,"per-pose muzzle mapping")
	assert(frames["run_fire"].size()==32 and frames["idle"].size()==12,"native combat/motion upgrade")
	assert(textures["ground_wreck"].get_width()==2172 and textures.has("ground_shore") and textures.has("ground_ruins"),"distinct terrain art")
	print("PASS high-detail terrain, motion and measured muzzle anchors")
	# Test support continuity independently across the full floor; then air aim inputs.
	for x in range(20,WORLD-20,8):
		assert(_surface_at(float(x),250,310)<310,"unbroken ground support")
	_reset()
	for i in range(12):await get_tree().physics_frame
	Input.action_press("jump");Input.action_press("up");Input.action_press("fire")
	for i in range(15):await get_tree().physics_frame
	assert(_animation_selection()[0]=="air_up","upward air fire pose")
	Input.action_press("right")
	for i in range(10):await get_tree().physics_frame
	assert(_animation_selection()[0]=="air_diag","diagonal air fire pose")
	Input.action_release("right");Input.action_release("up");Input.action_release("jump");Input.action_release("fire")
	print("PASS full-map ground support and distinct upward/diagonal air aim")
	_reset()
	assert(enemy_frames.size()==8,"enemy art loaded")
	actor.position=Vector2(enemy_x-140,284)
	for i in range(100):await get_tree().physics_frame
	assert(enemy_state in ["attack","recover","windup"],"enemy telegraph and attack")
	# Actual horizontal cannon fire, not injected hits, must reach the creature.
	face=1
	Input.action_press("fire")
	for i in range(240):
		await get_tree().physics_frame
		if enemy_defeated:break
	Input.action_release("fire")
	print("Enemy test: hp=",enemy_hp," hits=",enemy_hits," player=",actor.position," enemy=",_enemy_pos())
	assert(enemy_defeated and enemy_hits>=5,"enemy defeat by actual player cannon")
	print("PASS Veilback encounter, telegraph, projectile, actual cannon defeat")
	get_tree().quit(0)

func _route():
	for i in range(5):await get_tree().physics_frame
	Input.action_press("right");Input.action_press("sprint")
	var max_y=0.0
	for i in range(3500):
		await get_tree().physics_frame
		var x=actor.position.x
		max_y=maxf(max_y,actor.position.y)
		if x>TARGET_X-350:Input.action_press("fire")
		if x>DESTINATION:
			Input.action_release("right");Input.action_release("sprint");Input.action_release("fire")
			assert(max_y<300,"continuous walkable shore")
			assert(camera_x>SHORE_END-W-180,"panorama scrolls to cathedral")
			print("ROUTE PASS no jumps, x=",x," t=",time," max y=",max_y," camera=",camera_x," hits=",hits)
			get_tree().quit(0)
			return
	print("ROUTE FAIL x=",actor.position.x," y=",actor.position.y);get_tree().quit(1)

func _cache_update(dt:float):
	if shore_cache:return
	var near=actor.position.distance_to(CACHE_POS)<32
	if near and not cache_seen:
		cache_seen=true;note="A sealed instrument. Its core answers nothing.";note_time=3
	if near and resonance and shield and shield_time>.22:
		cache_charge=minf(1.0,cache_charge+dt*1.6)
		if cache_charge>=1.0:
			shore_cache=true;shield_charge=100;note="Field harmonics restored. Shield endurance increased.";note_time=5
			_burst(CACHE_POS-Vector2(0,16),BLUE,22,65);sfx("shield_sfx",-9,.75)
	else:cache_charge=maxf(0,cache_charge-dt*2)
func _draw_cache(cx:float):
	var p=CACHE_POS-Vector2(cx,0)
	if p.x< -40 or p.x>W+40:return
	# An old instrument embedded in the shore masonry; no floating icon.
	var silhouette=PackedVector2Array([Vector2(-18,2),Vector2(-15,-11),Vector2(-13,-26),Vector2(-5,-34),Vector2(7,-35),Vector2(14,-26),Vector2(13,-12),Vector2(19,1)])
	for i in range(silhouette.size()):silhouette[i]+=p
	draw_colored_polygon(silhouette,Color("#202c38"))
	draw_polyline(silhouette,Color("#576d78"),.7)
	for i in range(6):
		box(p.x-11+i*3,p.y-10-(i%3)*2,1,5,Color("#3d525c"))
	var c=Color("#506776") if not resonance else Color("#75c6d6")
	if shore_cache:c=Color("#607b72")
	var center=p+Vector2(0,-22)
	if resonance and not shore_cache:_glow(center,12+cache_charge*23,.37+.25*sin(time*4))
	draw_colored_polygon(PackedVector2Array([center+Vector2(0,-8),center+Vector2(6,-2),center+Vector2(4,7),center+Vector2(-5,5),center+Vector2(-6,-3)]),c)
	draw_arc(center,10,-PI*.5,-PI*.5+TAU*cache_charge,24,BLUE,1,false)
	if resonance and not shore_cache and actor.position.distance_to(CACHE_POS)<58:label("HOLD SHIELD",p.x-30,p.y-48,8,PALE)
func _boss_update(dt:float):
	if actor.position.x>2940 and not chapter_entered:
		chapter_entered=true;note="A silent nave. Something here still breathes.";note_time=5
	if not relic_taken and actor.position.distance_to(Vector2(3290,215))<32:
		relic_taken=true;player_hp=max_integrity;note="A broken sanctuary cell. Suit restored.";note_time=4
		sfx("shield_sfx",-10,.62)
	if not chapter_entered:return
	if boss_defeated:
		boss_withdraw=minf(1.0,boss_withdraw+dt*.32)
		if actor.position.x>4350 and not chapter_complete:
			chapter_complete=true;note="The nave opens. A passage descends beneath the stone.";note_time=30
		return
	if actor.position.x<BOSS_X-360:return
	if not boss_intro_seen:
		_begin_dialogue("intro")
		return
	actor.position.x=minf(actor.position.x,4000)
	boss_clock+=dt;boss_flash=maxf(0,boss_flash-dt)
	if boss_state=="guard" and boss_clock>1.0:
		boss_state="warning";boss_clock=0
		sfx("custodian_charge",-9)
		if boss_attacks==0:note="He draws breath. Wait for the light.";note_time=2
	elif boss_state=="warning" and boss_clock>.85:
		boss_state="attack";boss_clock=0;boss_attacks+=1
		var direction=(actor.position+Vector2(0,-32)-Vector2(BOSS_X-44,244)).normalized()
		for i in range(3):
			var v=direction.rotated((i-1)*(.20 if boss_hp>1 else .32))*240
			shots.append({"p":Vector2(BOSS_X-44,244),"v":v,"life":3.0,"hostile":true,"boss":true,"age":0.0,"travel":0.0})
		sfx("shot",-12,.66);shake=3
	elif boss_state=="attack" and boss_clock>.55:
		boss_state="exposed";boss_clock=0
		if boss_reflected==0:note="Receive the pulse. Return it.";note_time=1.4
	elif boss_state=="exposed" and boss_clock>1.8:
		boss_state="guard";boss_clock=0
func _draw_boss(cx:float):
	if not chapter_entered:return
	if not relic_taken:
		var p=Vector2(3290-cx,190)
		_glow(p,22,.7);draw_circle(p,5,GOLD)
	if boss_frames.is_empty():return
	var p=Vector2(BOSS_X-cx+boss_withdraw*260,284)
	var ix=7 if boss_defeated else (4 if boss_flash>0 else (5 if boss_state=="exposed" else (2 if boss_state=="warning" else (3 if boss_state=="attack" else 0))))
	var t:Texture2D=boss_frames[ix]
	draw_texture_rect(t,Rect2(p-Vector2(105,130),Vector2(210,130)),false,Color(1,1,1,1-boss_withdraw))
	if not boss_defeated and boss_intro_seen and dialogue_kind=="" and actor.position.x>BOSS_X-360:
		for i in range(3):
			draw_circle(Vector2(300+i*20,45),4,GOLD if i<boss_hp else Color("#293b48"))
		label("T H E   C U S T O D I A N",242,58,11,GOLD)
		if boss_state=="warning":
			var u=clampf(boss_clock/.85,0,1)
			_glow(p-Vector2(44,40),18+u*42,.35+.5*u)
			draw_arc(p-Vector2(44,40),22.0*(1-u)+7,0,TAU,32,Color(.73,.88,1,.3+.5*u),.65,false)
		elif boss_state=="exposed":_glow(p-Vector2(15,43),42,.32+.18*sin(time*18))
func _center_text(t:String,y:float,size:int,c:Color):
	var w=ThemeDB.fallback_font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(ThemeDB.fallback_font,Vector2((W-w)*.5+1,y+1),t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(0,0,0,.75))
	label(t,(W-w)*.5,y,size,c)
func _draw_title():
	if textures.has("title_art"):
		draw_texture_rect(textures["title_art"],Rect2(0,0,W,H),false)
		_draw_rain(0,0);_draw_rain(1,0)
	draw_rect(Rect2(0,0,W,H),Color(.015,.025,.04,.30))
	_center_text("E C H O E S   O F",117,25,PALE)
	_center_text("S I L E N C E",165,46,GOLD)
	_center_text("A signal beneath the storm.",211,12,PALE)
	_center_text("ENTER / START  —  CONTINUE" if expedition.save_present else "ENTER / START  —  BEGIN",275,13,Color(GOLD,.65+.32*sin(time*2)))
	if expedition.save_present:_center_text("N / LB   NEW EXPEDITION",297,10,PALE)
	_center_text("CHAPTER I   /   THE FALLEN SHORE",320,10,PALE)
func _chapter_test():
	for i in range(8):await get_tree().physics_frame
	actor.position=Vector2(2970,284)
	for i in range(8):await get_tree().physics_frame
	assert(chapter_entered,"enter cathedral")
	actor.position=Vector2(3500,284);player_hp=1;hurt_timer=0
	_hurt(12)
	for i in range(8):await get_tree().physics_frame
	assert(actor.position.x<3100 and actor.position.x>2950 and player_hp==100,"cathedral checkpoint")
	print("PASS cathedral checkpoint")
	actor.position=Vector2(3900,284)
	Input.action_press("fire")
	for i in range(2400):
		if boss_state in ["warning","attack"] or (boss_state=="exposed" and boss_clock<1.1):
			Input.action_release("fire");Input.action_press("shield")
		else:
			Input.action_release("shield");Input.action_press("fire")
		await get_tree().physics_frame
		if boss_defeated and dialogue_kind=="":break
	Input.action_release("fire");Input.action_release("shield")
	print("CHAPTER boss hp=",boss_hp," attacks=",boss_attacks," defeated=",boss_defeated," suit=",player_hp)
	assert(boss_defeated and boss_attacks>0 and boss_reflected>=3 and boss_intro_seen and boss_blocked>0 and resonance,"custodian yielded after reflections")
	actor.position=Vector2(4380,284)
	for i in range(8):await get_tree().physics_frame
	assert(chapter_complete,"chapter completion")
	print("CHAPTER PASS")
	get_tree().quit(0)

func _campaign_test():
	for i in range(8):await get_tree().physics_frame
	Input.action_press("right");Input.action_press("sprint");Input.action_press("fire")
	var crossed=false
	for i in range(5000):
		await get_tree().physics_frame
		if actor.position.x>=3895:
			crossed=true;break
	Input.action_release("right");Input.action_release("sprint")
	assert(crossed and chapter_entered,"continuous shore to nave route")
	for i in range(2400):
		if boss_state in ["warning","attack"] or (boss_state=="exposed" and boss_clock<1.1):
			Input.action_release("fire");Input.action_press("shield")
		else:
			Input.action_release("shield");Input.action_press("fire")
		await get_tree().physics_frame
		if boss_defeated and dialogue_kind=="":break
	Input.action_release("fire");Input.action_release("shield")
	assert(boss_defeated and resonance,"natural encounter and upgrade")
	Input.action_press("right");Input.action_press("sprint")
	for i in range(600):
		await get_tree().physics_frame
		if chapter_complete:break
	Input.action_release("right");Input.action_release("sprint")
	assert(chapter_complete,"continuous campaign completion")
	print("CAMPAIGN PASS x=",actor.position.x," time=",time," boss attacks=",boss_attacks," suit=",player_hp)
	# Return via the same continuous world, then jump onto the optional cache ledge.
	Input.action_press("left");Input.action_press("sprint")
	for i in range(5000):
		await get_tree().physics_frame
		if actor.position.x<940:break
	Input.action_release("left");Input.action_release("sprint")
	for i in range(24):await get_tree().physics_frame
	assert(actor.position.x>875 and actor.position.x<960,"returned to shore cache")
	Input.action_press("jump")
	for i in range(58):await get_tree().physics_frame
	Input.action_release("jump")
	for i in range(110):await get_tree().physics_frame
	assert(absf(actor.position.y-CACHE_POS.y)<4,"jump onto cache ledge")
	Input.action_press("shield")
	for i in range(150):await get_tree().physics_frame
	Input.action_release("shield")
	assert(shore_cache and resonance and shelter<.05,"continuous return unlocks cache and restores storm")
	print("CAMPAIGN PASS return to shore, actual jump and shield activation at ",actor.position)
	get_tree().quit(0)

func _respawn():
	if expedition.is_depth() or not expedition.checkpoint_data.is_empty():
		expedition.respawn();return
	if not chapter_entered:
		_reset();note="Suit protection failed. Returned to the wreck.";note_time=4
		return
	actor.position=Vector2(3015,283);actor.velocity=Vector2.ZERO
	player_hp=max_integrity;shield_charge=100;hurt_timer=1.2;shots.clear();particles.clear()
	if not resonance:
		boss_hp=3;boss_state="guard";boss_clock=0;boss_flash=0;boss_defeated=false;boss_attacks=0;boss_reflected=0;boss_blocked=0;dialogue_kind="";boss_withdraw=0
	fire_pose=0;recoil=0;land=0;camera_x=2730
	note="A second breath. Returned to the nave.";note_time=4
func _exit_tree():
	for p in [music,ambience,shield_hum,chapter_music,expedition.area_stream,expedition.pressure_stream,expedition.restore_stream]+audio_players:
		if is_instance_valid(p):
			p.stop();p.stream=null

func _begin_dialogue(kind:String):
	dialogue_kind=kind;dialogue_index=0;dialogue_clock=0;presentation.reset_text()
	actor.velocity=Vector2.ZERO;shots.clear();particles.clear()
	fire_pose=0;recoil=0;shield=false;shield_release=0;note_time=0
func _dialogue_tick(dt:float):
	dialogue_clock+=dt;time+=dt
	_update_rain(dt)
	if not expedition.is_depth():camera_x=lerpf(camera_x,clampf(BOSS_X-400,0,WORLD-W),1-exp(-3.5*dt))
	elif expedition.room=="weighhouse":camera_x=lerpf(camera_x,clampf((actor.position.x+830.0)*.5-W*.5,0,expedition.width()-W),1-exp(-3.5*dt))
	if is_instance_valid(chapter_music):chapter_music.volume_db=lerpf(chapter_music.volume_db,-55.0,dt*4)
	if is_instance_valid(music):music.volume_db=lerpf(music.volume_db,-55.0 if expedition.is_depth() else -21.0,dt*4)
	if expedition.is_depth():expedition.audio(dt)
	var lines=_dialogue_lines()
	var sentence:String=lines[dialogue_index][1]
	presentation.reveal(sentence,dt)
	if not testing and Input.is_action_just_pressed("begin") and presentation.text_count<sentence.length():
		presentation.text_count=sentence.length()
		return
	if (testing and dialogue_clock>.10) or (dialogue_clock>.2 and Input.is_action_just_pressed("begin")):
		dialogue_index+=1;dialogue_clock=0;presentation.reset_text()
		if dialogue_index>=lines.size():
			if dialogue_kind=="intro":
				boss_intro_seen=true;boss_state="guard";boss_clock=0
			elif dialogue_kind=="outro":
				resonance=true;shield_charge=100
				note="Resonance received. The passage is open.";note_time=6
				presentation.acquire("RESONANCE","A returned impulse now carries the full strength of the field.","C / B  •  face the incoming pulse","shield")
			if dialogue_kind=="lower_signal":
				expedition.signal_found=true;note="THE VALLEY REMEMBERS  /  A new signal lies beyond this chapter.";note_time=9
			dialogue_kind="";dialogue_index=0
func _dialogue_lines()->Array:
	match dialogue_kind:
		"intro":return INTRO
		"outro":return OUTRO
		"weigh_intro":return WEIGH_INTRO
		"lower_signal":return LOWER_SIGNAL
		_:return WEIGH_OUTRO
func _draw_dialogue():
	var lines=_dialogue_lines()
	var line=lines[mini(dialogue_index,lines.size()-1)]
	presentation.dialogue(line[0],line[1],dialogue_index,lines.size())

func _polish_test():
	await get_tree().physics_frame
	for i in range(10):await get_tree().physics_frame
	var f=FileAccess.open("user://motion_trace_v16.csv",FileAccess.WRITE)
	f.store_line("frame,x,y,camera,velocity,face,state,pose,offset,period,phase,muzzle_x,muzzle_y")
	var seen={}
	var pre_sfx=audio_events.get("shield_sfx",0)
	var last_x=actor.position.x
	var last_world=0.0
	var last_index=-1
	var max_slip=0.0
	var plants=0
	var last_state=""
	var last_phase=0.0
	for i in range(610):
		match i:
			0:Input.action_press("right",.40)
			90:Input.action_press("right",1.0)
			240:Input.action_press("fire")
			335:Input.action_release("fire")
			360:Input.action_press("sprint")
			420:Input.action_release("sprint");Input.action_release("right");Input.action_press("left")
			535:Input.action_release("left")
		await get_tree().physics_frame
		var sel=_animation_selection()
		var state:String=sel[0]
		var pose:int=sel[1]
		var offset=_ground_visual_offset(state,pose) if ground else 0.0
		var m=_barrel_offset()
		var period=GAIT_DISTANCE if gait_run else WALK_DISTANCE
		f.store_csv_line(PackedStringArray([str(i),str(actor.position.x),str(actor.position.y),str(camera_x),str(actor.velocity.x),str(face),state,str(pose),str(offset),str(period),str(run_cycle),str(m.x),str(m.y)]))
		seen[state]=int(seen.get(state,0))+1
		if ground and _is_gait(state):
			var stance=GAIT_STANCE if state.begins_with("run") else WALK_STANCE
			var ph=fposmod(run_cycle,.5)
			# Analytic planted-ankle position, before the finite 32-frame sampling.
			var world=actor.position.x+face*(period*(stance*.5-ph)+5.25)
			if last_state==state and ph>=last_phase and ph<minf(stance,.5) and last_phase<minf(stance,.5) and signf(actor.velocity.x)==face:
				max_slip=maxf(max_slip,absf(world-last_world))
				plants+=1
			if signf(actor.velocity.x)==face:
				last_world=world;last_phase=ph;last_state=state
			else:last_state=""
		else:last_state=""
	f.close()
	assert(seen.has("walk") and seen.has("run") and seen.has("run_fire"),"analog walk, full run and sustained run fire")
	assert(plants>50 and max_slip<.06,"planted ankle remains static in world space")
	assert(audio_events.get("shield_sfx",0)==pre_sfx,"no per-tick shield sound flooding")
	assert(absf(actor.velocity.x)<1,"full braking")
	print("POLISH PASS observed poses ",seen," planted intervals ",plants," maximum analytic world slip ",max_slip)
	# The outdoor storm must return after leaving the nave.
	actor.position=Vector2(3200,284);actor.velocity=Vector2.ZERO
	for i in range(150):await get_tree().physics_frame
	assert(shelter>.95,"shelter fades rain")
	actor.position=Vector2(2800,284)
	for i in range(170):await get_tree().physics_frame
	assert(shelter<.04,"backtracking restores storm")
	assert(sound.has("step_stone") and sound.has("custodian_charge"),"new audio loaded")
	assert(frames["walk"].size()==32 and frames["walk_fire"].size()==32 and muzzle_anchors["walk_fire"].size()==32,"walk bank and measured muzzle")
	print("POLISH PASS shelter reversible, new audio loaded, 4 gait banks")
	# The shore cache cannot be opened by raw fire or an unupgraded shield.
	actor.position=CACHE_POS;actor.velocity=Vector2.ZERO
	Input.action_press("shield")
	for i in range(120):await get_tree().physics_frame
	assert(not shore_cache,"dormant cache cannot open before Resonance")
	resonance=true;shield_charge=100
	for i in range(120):await get_tree().physics_frame
	assert(shore_cache,"Resonance opens revisited shore cache")
	Input.action_release("shield")
	assert(audio_events.get("shield_sfx",0)==pre_sfx+1,"one cache acquisition sound")
	print("POLISH PASS optional upgrade gated by Resonance, acquired on return")
	get_tree().quit()


func _wait_frames(n:int):
	for i in range(n):await get_tree().physics_frame

func _drive_to(x:float, max_frames:int=2200):
	# Direction input only; stop and settle. No teleports within traversal.
	for i in range(max_frames):
		var diff=x-actor.position.x
		if absf(diff)<9:
			Input.action_release("left");Input.action_release("right");Input.action_release("sprint")
			await _wait_frames(14)
			if absf(x-actor.position.x)<24:return
		else:
			Input.action_release("left" if diff>0 else "right")
			Input.action_press("right" if diff>0 else "left",1.0 if absf(diff)>55 else .4)
			if absf(diff)>120:Input.action_press("sprint")
			else:Input.action_release("sprint")
		await get_tree().physics_frame
	Input.action_release("left");Input.action_release("right");Input.action_release("sprint")
	assert(false,"drive timeout at %s to %s"%[actor.position,x])

func _interact_test():
	# A parsed physical input event triggers the same just-pressed path as gameplay.
	var e=InputEventAction.new();e.action="interact";e.pressed=true
	Input.parse_input_event(e)
	await _wait_frames(3)
	e=InputEventAction.new();e.action="interact";e.pressed=false;Input.parse_input_event(e)
	await _wait_frames(70)

func _jump_test(air:bool=false):
	Input.action_press("jump")
	await _wait_frames(43)
	Input.action_release("jump")
	await _wait_frames(3)
	if air:
		Input.action_press("jump")
		await _wait_frames(43)
		Input.action_release("jump")
	await _wait_frames(100)

func _expedition_test():
	await _wait_frames(12)
	if expedition.room=="shore":
		# Isolated regression starts at the nave. The full expedition does not.
		assert(not expedition.unlocked(expedition.doors()[0]),"nave gate locked")
		resonance=true;boss_defeated=true;boss_intro_seen=true;boss_hp=0;chapter_entered=true;dialogue_kind="";boss_withdraw=1
		actor.position=Vector2(4430,284);actor.velocity=Vector2.ZERO
		await _wait_frames(15)
		await _interact_test()
	assert(expedition.room=="cistern" and ground,"door transitions into cistern collision")
	print("PASS nave to cistern using interact input")
	# Mark and save anchor; then traverse upper staircase.
	expedition.test_path=Expedition.TEST_SAVE
	await _drive_to(140)
	await _interact_test()
	assert(expedition.last_interaction=="save" and expedition.save_present,"save anchor")
	await _drive_to(280)
	await _jump_test()
	assert(absf(actor.position.y-258)<4,"first cistern ledge")
	await _drive_to(388)
	await _jump_test()
	assert(absf(actor.position.y-205)<4,"second cistern ledge")
	await _drive_to(550)
	await _jump_test()
	assert(absf(actor.position.y-205)<4 and not expedition.impulse,"upper terrace inaccessible without upgrade")
	print("PASS upper route physically unreachable with baseline jump")
	# Walk off the stairs east and through gallery door.
	await _drive_to(680)
	await _wait_frames(50)
	await _interact_test()
	assert(expedition.lore.has("cistern") and expedition.lore_text!="","optional record recovered")
	await _interact_test()
	assert(expedition.lore_text=="","record dismissed")
	var chart=InputEventAction.new();chart.action="map";chart.pressed=true;Input.parse_input_event(chart)
	await _wait_frames(3)
	chart=InputEventAction.new();chart.action="map";chart.pressed=false;Input.parse_input_event(chart)
	assert(expedition.map_open,"map opens through actual input")
	var before=actor.position
	Input.action_press("right");await _wait_frames(20);Input.action_release("right")
	assert(actor.position==before,"map pauses motion")
	chart=InputEventAction.new();chart.action="map";chart.pressed=true;Input.parse_input_event(chart)
	await _wait_frames(3)
	chart=InputEventAction.new();chart.action="map";chart.pressed=false;Input.parse_input_event(chart)
	assert(not expedition.map_open,"map closes")
	print("PASS discovered record and pausable chart")
	await _drive_to(905)
	await _interact_test()
	assert(expedition.room=="gallery" and ground,"gallery exit")
	assert(not expedition.unlocked(expedition.doors()[1]),"shortcut locked before memory")
	print("PASS gallery reached; archive shortcut remains sealed")
	# Use normal aim/cannon and shield input close to both hovering creatures.
	# Keep the route moving through the gallery and allow time for telegraphed volleys.
	await _drive_to(400)
	Input.action_press("fire")
	for i in range(1100):
		if expedition.defeated.get("g1",false):break
		var e=expedition.enemies[0]
		var diff=e.p.x-actor.position.x
		if absf(diff)<30:
			Input.action_press("left" if diff>0 else "right",.4)
		else:
			Input.action_release("right");Input.action_release("left")
			face=1 if diff>0 else -1
		await get_tree().physics_frame
	Input.action_release("left");Input.action_release("right");Input.action_release("fire")
	print("Gallery drifter 1: ",expedition.defeated.get("g1",false)," integrity ",player_hp)
	# Move up to guardian at east end, aim from floor, fire continuously; use shield during volleys.
	await _drive_to(970)
	for i in range(1900):
		if expedition.defeated.get("g2",false):break
		var e=expedition.enemies.back()
		var diff=e.p.x-actor.position.x
		face=1 if diff>0 else -1
		if e.mode=="warn" or (e.mode=="recover" and e.clock<.8):
			Input.action_release("fire");Input.action_press("shield")
		else:Input.action_release("shield");Input.action_press("fire")
		await get_tree().physics_frame
	Input.action_release("shield");Input.action_release("fire")
	assert(expedition.defeated.get("g2",false),"east guardian defeated via combat")
	await _drive_to(1140)
	await _wait_frames(20)
	assert(expedition.impulse,"impulse claimed after guardian")
	print("PASS gallery guardian and Impulse acquisition; hostile pulses ",expedition.pulses)
	# Return along connected route. The upper terrace should now be reached with two presses.
	await _drive_to(55)
	await _interact_test()
	assert(expedition.room=="cistern","return to cistern")
	await _drive_to(600) # walk along floor under upper terrace
	await _drive_to(280)
	await _jump_test()
	await _drive_to(390);await _jump_test()
	await _drive_to(550);await _jump_test(true)
	assert(absf(actor.position.y-105)<5 and expedition.impulse_count>=1,"second jump reaches upper terrace")
	await _interact_test()
	assert(expedition.room=="archive","upper passage reached")
	print("PASS acquired ability opens previously unreachable terrace via inputs")
	# Archive checkpoint and guardian. Use normal input for traversal; aim from platform.
	await _drive_to(145);await _interact_test()
	assert(expedition.checkpoint.room=="archive","archive anchor saved")
	await _drive_to(260);await _jump_test()
	await _drive_to(370);await _jump_test()
	# Descend to platform under the airborne archive guardian, then fire upward/diagonal.
	await _drive_to(720)
	for i in range(1600):
		if expedition.defeated.get("a1",false):break
		var e=expedition.enemies[0]
		var diff=e.p.x-actor.position.x
		face=1 if diff>0 else -1
		if e.mode=="warn" or (e.mode=="recover" and e.clock<.75):
			Input.action_release("fire");Input.action_press("shield")
		else:Input.action_release("shield");Input.action_press("fire")
		await get_tree().physics_frame
	Input.action_release("shield");Input.action_release("fire")
	assert(expedition.defeated.get("a1",false),"archive guardian defeated")
	# Use second jump to reach memory receptor ledge from floor.
	await _drive_to(920)
	await _jump_test(true)
	assert(absf(actor.position.y-205)<6,"memory ledge reached")
	Input.action_press("shield");await _wait_frames(170);Input.action_release("shield")
	assert(expedition.memory and expedition.shortcut and max_integrity==120,"memory restored and shortcut opens")
	print("PASS archive memory and integrity expansion")
	await _drive_to(1115);await _interact_test()
	assert(expedition.room=="gallery","shortened path to gallery")
	print("PASS actual shortcut transition")
	# Optional backtrack: physical air traversal then ordinary cannon fails, charged cannon works.
	await _drive_to(888);await _jump_test()
	assert(absf(actor.position.y-252)<5,"gallery lower ledge")
	await _jump_test(true)
	assert(absf(actor.position.y-151)<6,"gallery upper alcove reachable with impulse")
	await _drive_to(900)
	face=1
	Input.action_press("fire");await _wait_frames(140);Input.action_release("fire")
	assert(not expedition.lattice_open,"normal cannon cannot fracture lattice")
	var old_shield=shield_charge
	Input.action_press("charge");await _wait_frames(90);Input.action_release("charge")
	await _wait_frames(20)
	assert(expedition.lattice_open and shield_charge<old_shield,"charged discharge fractures seal and consumes energy")
	await _drive_to(976);await _wait_frames(15)
	assert(expedition.lattice,"optional lattice recovered")
	print("PASS optional alcove, ordinary cannon blocked, charged blast unlocks reward")
	await _drive_to(55);await _interact_test()
	assert(expedition.room=="cistern","loop closure")
	await _drive_to(140);await _interact_test()
	assert(expedition.last_interaction=="save","anchor permanent upgrades")
	expedition.impulse=false;expedition.shortcut=false;expedition.memory=false;expedition.lattice=false;expedition.lore={};max_integrity=100
	assert(expedition.load_slot(),"read persistent anchor")
	await _wait_frames(70)
	assert(expedition.impulse and expedition.memory and expedition.shortcut and expedition.lattice and expedition.lore.has("cistern") and max_integrity==120 and expedition.room=="cistern","restore saved progression")
	assert(expedition.defeated.get("g2",false) and expedition.defeated.get("a1",false),"encounters remain resolved")
	player_hp=1;hurt_timer=0;_hurt(20)
	await _wait_frames(70)
	assert(player_hp==120 and expedition.room=="cistern","death returns to saved anchor with abilities")
	# Reject invalid/corrupted save payload without changing the current world.
	var bad=FileAccess.open(Expedition.TEST_SAVE+".invalid",FileAccess.WRITE)
	bad.store_string("{broken");bad.close()
	expedition.test_path=Expedition.TEST_SAVE+".invalid"
	assert(not expedition.load_slot() and expedition.room=="cistern","corrupted save rejected")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(expedition.test_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Expedition.TEST_SAVE))
	print("EXPEDITION PASS complete loop, disk save/load, death recovery, visited rooms ",expedition.discovered," draw callbacks=",expedition.draw_count," simulation time=",time)
	if "--full-deep" in OS.get_cmdline_user_args():
		await _deep_test(false)
	else:get_tree().quit(0)

func _full_expedition_test():
	await _wait_frames(12)
	assert(not expedition.unlocked(expedition.doors()[0]),"initial gate locked")
	Input.action_press("right");Input.action_press("sprint");Input.action_press("fire")
	for i in range(5500):
		await get_tree().physics_frame
		if actor.position.x>=3895:break
	Input.action_release("right");Input.action_release("sprint")
	assert(chapter_entered and actor.position.x>=3895,"continuous shoreline to Custodian")
	for i in range(2600):
		if boss_state in ["warning","attack"] or (boss_state=="exposed" and boss_clock<1.1):
			Input.action_release("fire");Input.action_press("shield")
		else:Input.action_release("shield");Input.action_press("fire")
		await get_tree().physics_frame
		if boss_defeated and dialogue_kind=="":break
	Input.action_release("fire");Input.action_release("shield")
	assert(boss_defeated and resonance and boss_reflected>=3,"earned Resonance in actual encounter")
	print("FULL EXPEDITION PASS crash to Custodian, three reflections, no warp")
	await _drive_to(4430);await _interact_test()
	assert(expedition.room=="cistern","continuous campaign entered depths")
	await _expedition_test()


func _deep_test(isolated:bool=true):
	await _wait_frames(12)
	expedition.test_path="user://echoes_deep_018_test.json"
	if isolated:
		resonance=true;boss_defeated=true;boss_intro_seen=true;boss_hp=0;chapter_entered=true
		expedition.impulse=true;expedition.memory=true;expedition.shortcut=true;expedition.lattice=true;max_integrity=120;player_hp=120
		expedition.enter("archive",Vector2(145,310));await _wait_frames(70)
	else:
		await _drive_to(280);await _jump_test()
		await _drive_to(388);await _jump_test()
		await _drive_to(550);await _jump_test(true);await _interact_test()
		assert(expedition.room=="archive","physical return to archive")
	await _drive_to(620);await _interact_test()
	assert(expedition.room=="conduit","memory opens conduit")
	print("DEEP PASS conduit entered through actual door")
	await _drive_to(300)
	# Combat from the floor; the first guardian has a distinct trajectory.
	for i in range(1500):
		if expedition.defeated.get("c1",false):break
		var e=expedition.enemies[0]
		face=1 if e.p.x>actor.position.x else -1
		if e.mode=="warn" or (e.mode=="recover" and e.clock<.8):
			Input.action_release("fire");Input.action_press("shield")
		else:Input.action_release("shield");Input.action_press("fire")
		await get_tree().physics_frame
	Input.action_release("shield");Input.action_release("fire")
	assert(expedition.defeated.get("c1",false),"conduit guardian defeated through combat")
	await _drive_to(430);await _jump_test(true)
	assert(absf(actor.position.y-202)<5,"conduit lower terrace")
	await _drive_to(545);await _jump_test()
	assert(absf(actor.position.y-154)<5,"conduit upper terrace")
	await _drive_to(660)
	face=1
	Input.action_press("fire");await _wait_frames(130);Input.action_release("fire")
	assert(not expedition.vessel_open,"reserve seal rejects normal fire")
	Input.action_press("charge");await _wait_frames(90);Input.action_release("charge");await _wait_frames(25)
	assert(expedition.vessel_open,"reserve seal is broken by charge")
	await _drive_to(685);await _interact_test()
	assert(expedition.lore.has("conduit"),"optional record recovered")
	await _interact_test()
	await _drive_to(746);await _wait_frames(25)
	assert(expedition.vessel and max_integrity==140,"vessel expands actual integrity")
	print("DEEP PASS optional Vessel and Pressure record")
	await _drive_to(980)
	for i in range(1700):
		if expedition.defeated.get("c2",false):break
		var e=expedition.enemies.back()
		face=1 if e.p.x>actor.position.x else -1
		if e.mode=="warn" or (e.mode=="recover" and e.clock<.9):
			Input.action_release("fire");Input.action_press("shield")
		else:Input.action_release("shield");Input.action_press("fire")
		await get_tree().physics_frame
	Input.action_release("shield");Input.action_release("fire")
	assert(expedition.defeated.get("c2",false),"armored conduit guardian defeated")
	await _drive_to(1140)
	print("DEEP PASS guardians, salvage collected: ",expedition.salvage_collected)
	await _drive_to(1380);await _interact_test()
	assert(expedition.room=="weighhouse")
	await _drive_to(145);await _interact_test()
	assert(expedition.checkpoint.room=="weighhouse")
	await _drive_to(455)
	face=1
	await _wait_frames(120)
	assert(expedition.weigh.seen_intro and dialogue_kind=="","boss intro finished")
	# Blind fire must hit and fail to injure the shell.
	Input.action_press("fire");await _wait_frames(95);Input.action_release("fire")
	assert(expedition.weigh.blocked>0 and expedition.weigh.hp==18,"boss shell rejects blind fire")
	var w=expedition.weigh
	var jump_frames=0
	var charge_frames=0
	var prev_open=0
	for i in range(5500):
		if expedition.weigh_defeated and dialogue_kind=="":break
		if w.state!="exposed" and charge_frames>0:
			Input.action_release("charge");charge_frames=0
		if w.state=="warning" or w.state=="pulse":
			Input.action_release("fire");Input.action_press("shield")
		elif w.state=="exposed":
			Input.action_release("shield")
			if prev_open!=w.opening_count:
				prev_open=w.opening_count;charge_frames=1;Input.action_press("charge")
			elif charge_frames>0:
				charge_frames+=1
				if charge_frames>=74:Input.action_release("charge");charge_frames=0
			else:Input.action_press("fire")
		else:
			Input.action_release("shield");Input.action_release("fire")
		if w.state=="wave" and not w.waves.is_empty() and w.waves[0].x-actor.position.x<83 and w.waves[0].x-actor.position.x>0 and ground and jump_frames==0:
			Input.action_press("jump");jump_frames=1
		if jump_frames>0:
			jump_frames+=1
			if jump_frames>44:Input.action_release("jump");jump_frames=0
		await get_tree().physics_frame
	Input.action_release("shield");Input.action_release("fire");Input.action_release("charge");Input.action_release("jump")
	assert(expedition.weigh_defeated and w.returned>=2 and w.charged_hits>0 and w.wave_count>0,"boss defeated through actual reflections, charge and phase-two waves")
	print("DEEP PASS Weighmaster; returned ",w.returned," blocked ",w.blocked," attacks ",w.attack_count," charged hits ",w.charged_hits," waves ",w.wave_count," integrity ",player_hp)
	await _drive_to(1020);await _wait_frames(25)
	assert(expedition.field,"Drift picked up after victory")
	var from=actor.position
	Input.action_press("jump");await _wait_frames(28)
	Input.action_press("drift");await _wait_frames(20)
	Input.action_release("drift");Input.action_release("jump");await _wait_frames(100)
	assert(expedition.dash_count>=1 and absf(actor.position.x-from.x)>45,"drift actual displacement")
	await _drive_to(145);await _interact_test()
	assert(expedition.checkpoint.room=="weighhouse")
	await _drive_to(50);await _interact_test()
	assert(expedition.room=="conduit")
	assert(not expedition.bypass_open,"bypass initially locked")
	await _drive_to(1030)
	face=1
	Input.action_press("jump");await _wait_frames(38)
	Input.action_press("drift");await _wait_frames(22)
	Input.action_release("drift");Input.action_release("jump");await _wait_frames(95)
	assert(expedition.bypass_open,"actual drift aligns pressure vane")
	await _drive_to(1170);await _jump_test(true)
	assert(absf(actor.position.y-201)<6,"bypass ledge reached")
	await _interact_test()
	assert(expedition.room=="cistern","bypass return route")
	await _drive_to(140);await _interact_test()
	assert(expedition.checkpoint.room=="cistern" and expedition.field and expedition.weigh_defeated,"persistent new progression")
	await _drive_to(790);await _interact_test()
	assert(expedition.room=="houses","restored passage opens")
	await _drive_to(145);await _interact_test()
	await _drive_to(988);await _jump_test(true)
	assert(absf(actor.position.y-205)<5,"signal terrace reached")
	await _interact_test();await _wait_frames(100)
	assert(expedition.signal_found and dialogue_kind=="","distant signal discovered")
	await _drive_to(1110);await _wait_frames(100);await _drive_to(1060);await _interact_test()
	assert(expedition.checkpoint.room=="houses","recovered settlement anchor")
	expedition.field=false;expedition.vessel=false;expedition.weigh_defeated=false;expedition.signal_found=false
	assert(expedition.load_slot(),"load expanded campaign")
	await _wait_frames(70)
	assert(expedition.field and expedition.vessel and expedition.signal_found and expedition.weigh_defeated and max_integrity==140 and expedition.room=="houses","new progress restored")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(expedition.test_path))
	print("DEEP CAMPAIGN PASS drift, bypass, restored houses, distant signal, persistent expanded equipment. Rooms ",expedition.discovered," draw callbacks ",expedition.draw_count," HUD draws ",presentation.draws)
	get_tree().quit(0)

func _presentation_test():
	await _wait_frames(10)
	testing=false
	_begin_dialogue("intro")
	await _wait_frames(56)
	assert(presentation.text_count>0 and presentation.text_count<INTRO[0][1].length(),"progressive typewriter")
	await _press_test("begin")
	assert(presentation.text_count==INTRO[0][1].length() and dialogue_index==0,"first press reveals entire sentence")
	await _press_test("begin")
	assert(dialogue_index==1,"second press advances")
	dialogue_kind="";dialogue_index=0
	presentation.acquire("MEMORY CORE","An expanded integrity reserve and charged cannon.","Q / LB","memory")
	await _wait_frames(55)
	assert(not presentation.acquisition.is_empty(),"acquisition modal")
	var x=actor.position.x
	Input.action_press("right");await _wait_frames(30);Input.action_release("right")
	assert(absf(actor.position.x-x)<.01,"modal input freeze")
	await _press_test("begin")
	assert(presentation.acquisition.is_empty(),"modal dismiss")
	await _press_test("pause")
	assert(paused,"pause menu")
	await _wait_frames(30)
	await _press_test("pause")
	assert(not paused,"pause resume")
	player_hp=65
	await _wait_frames(24)
	assert(presentation.health_trail>65 and presentation.health_trail<100,"delayed damage fill")
	print("PRESENTATION PASS progressive text, reveal/advance, acquisition modal freezes input, pause status and damage feedback. HUD draws ",presentation.draws)
	for p in audio_players:p.stop()
	await _wait_frames(120)
	get_tree().quit(0)
func _press_test(action:String):
	var e=InputEventAction.new();e.action=action;e.pressed=true;Input.parse_input_event(e)
	await _wait_frames(3)
	e=InputEventAction.new();e.action=action;e.pressed=false;Input.parse_input_event(e)
	await _wait_frames(8)
