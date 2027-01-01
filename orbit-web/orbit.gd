@tool
extends Node2D

# Allow room for the arrival ring and the spinning exit arms at both edges.
const EDGE_PADDING = 40
# Measured to the solid entry rim and the outermost rotating exit pixels.
const ENTRY_RADIUS_X = 10
const EXIT_RADIUS_X = 31
const ENTRY_OFFSET = Vector2(18,0)
const START = Vector2(EDGE_PADDING+ENTRY_RADIUS_X+ENTRY_OFFSET.x,148)
const EXIT_X = 480-EDGE_PADDING-EXIT_RADIUS_X
const STEP = 1.0/120
const CYAN = Color("56faff")
const GOLD = Color("ffda51")
const RED = Color("ff486b")
const WHITE = Color("effaff")
const INK = Color("090b24")
const COLORS = [Color("ab67ff"),Color("ff356d"),Color("ff5729"),Color("ff32bf")]
const G = [0.8,1.4,2.2,3.0]
# Exit, wells (x,y,tier), rock lanes (top x, bottom x, signed vertical speed, delay)
const MAPS = [
 ["FIRST SLINGSHOT",Vector2(EXIT_X,83),[[246,148,0]],[]],
 ["GRAVITY WELLS",Vector2(EXIT_X,182),[[224,97,1]],[[345,285,126,0]]],
 ["TWIN HORIZONS",Vector2(EXIT_X,110),[[206,173,0],[326,72,1]],[[175,85,-112,0]]],
 ["ALIEN CORRIDOR",Vector2(EXIT_X,78),[[211,92,0],[320,184,1]],[]],
 ["ASTEROID BELT",Vector2(EXIT_X,170),[[242,93,2]],[[180,105,-130,0],[339,307,139,0.55],[180,105,130,2.8]]],
 ["ECLIPSE PASS",Vector2(EXIT_X,133),[[207,78,1],[320,194,2]],[[106,150,125,0],[106,150,-125,2.8]]],
 ["RIFT RUN",Vector2(EXIT_X,185),[[189,191,0],[316,88,2]],[[54,125,-127,0]]],
 ["TRIPLE ORBIT",Vector2(EXIT_X,124),[[176,94,0],[244,179,1],[318,76,0]],[[65,129,-128,0]]],
 ["PLASMA STORM",Vector2(EXIT_X,70),[[217,165,2],[320,96,1]],[[169,90,130,0],[169,90,-130,2.8]]],
 ["SINGULARITY FINALE",Vector2(EXIT_X,88),[[244,156,3],[325,62,0]],[[195,109,137,0]]],
 ["ORBITAL SLALOM",Vector2(EXIT_X,83),[[194,62,0]],[[306,321,120,0]]],
 ["SWITCHEROO",Vector2(EXIT_X,174),[],[]],
 ["COMET CROSSING",Vector2(EXIT_X,100),[],[]],
 ["SALVAGE YARD",Vector2(EXIT_X,168),[],[]],
 ["MAGNETIC TIDE",Vector2(EXIT_X,105),[],[]],
 ["MIRROR DRIFT",Vector2(EXIT_X,117),[],[]]
]
const SLALOM_ROCKS = [Vector2(154,164),Vector2(255,109),Vector2(365,168)]
const TRICK = 11
const COMETS = 12
const SALVAGE = 13
const MAGNETS = 14
const MIRROR = 15
const MINES = [Vector2(196,103),Vector2(330,181)]
const ICE = [Vector2(145,191),Vector2(253,118),Vector2(368,81)]
const CROSSINGS = [Vector2(190,0),Vector2(337,1.1)]
const RIFT_IN = Vector2(173,148)
const RIFT_OUT = Vector2(255,182)
const REAL_EXIT = Vector2(EXIT_X,78)
var rift_locked = false
var switched = false
var exit_point: Vector2
var boulders = []
var level = 0
var stars = Array()
var attempts = 0
var retries = 0
var pos: Vector2
const TURN_RATE = 2.5*PI
var heading = Vector2.RIGHT
var firing = false
var vel: Vector2
var phase = "idle"
var fuel = 100.0
var clock_time = 0.0
var elapsed = 0.0
var skip_arrival = false
var delay = 0.0
var sound = true
const STICK_TRAVEL = 23.0
const STICK_THRESHOLDS = [9.0,5.0,2.0]
var stick_owner = null
var stick_offset = Vector2.ZERO
var wells = []
const OPEN_TIME = 0.65
const CLOSE_TIME = 0.19
var portal_rng = RandomNumberGenerator.new()
var portal_pos = Vector2.ZERO
var portal_age = -1.0
var hunter = Vector2.ZERO
var hunting = false
const GAME_SCALE = 0.75
const FIELD = Vector2(480,270)
const SETTINGS_SIZE = Vector2(236,136)
const SOUND_ROW = Rect2(2,31,232,32)
const STICK_ROW = Rect2(2,63,232,32)
const GUIDE_BUTTON = Rect2(10,99,216,29)
const VALUE_X = 179
const SENSITIVITY_NAMES = ["LOW","NORMAL","HIGH"]
var sensitivity = 1
var guide_open = false
var hangar_open = false
var hull = 0
var preview = 0
var settings_open = false:
	set(value):
		settings_open = value
		guide_open = false
		hangar_open = false
		if is_inside_tree() and not Engine.is_editor_hint():
			get_tree().auto_accept_quit = not value
var settings_row = 0
const SAVE_PATH = "user://sectors.cfg"
var unlocked = 0
const GALAXIES = ["LYRA","VELA","AURORA","NOVA"]
const HUES = [Color("43eaff"),Color("bc86ff"),Color("ff9654"),Color("fc6099")]
const STAGES = 4
const JUMP_TIME = 1.85
const FORMATION_TIME = 3.4
var formation_time = FORMATION_TIME

func forming():
	return phase=="map" and formation_time<FORMATION_TIME

func draw_formation(size:Vector2):
	var center = size*0.5
	var t = formation_time
	var expand = 1.0-pow(1.0-clampf(t/0.83,0,1),3)
	var swirl = smoothstep(0.38,1.88,t)
	var release = smoothstep(2.02,FORMATION_TIME,t)
	var radius = minf(size.x,size.y)*0.42
	var fade = 1.0-release
	draw_rect(Rect2(Vector2.ZERO,size),Color(INK,0.97*fade))
	var tilt = Transform2D(-0.28,center).scaled_local(Vector2(1,1-0.42*swirl))
	draw_set_transform_matrix(tilt)
	# A deterministic star field keeps the intro independent of gameplay randomness.
	for i in 1340:
		var r = sqrt(fmod(i*0.41421356,1.0))
		var scatter = fmod(i*2.399963,TAU)-PI
		var angle = i%3*TAU/3+4.8*r+scatter*lerpf(1.0,0.09 if i%6 else 0.52,swirl)+t*0.62
		var distance = radius*r*expand*(1.28-0.28*swirl)
		var at = Vector2.from_angle(angle)*distance
		var tint = GOLD.lerp(Color("89c5ff"),r) if i%3 else WHITE
		var spark = 1.0+0.33*sin(i*2.1+t*5)
		draw_circle(at,spark,Color(tint,fade*(0.94-0.44*r)))
	draw_set_transform(Vector2.ZERO)
	var flash = 1.0-smoothstep(0.05,0.88,t)
	glow(center,radius*(0.43+flash),Color(GOLD,fade))
	draw_circle(center,(6+flash*15)*fade,WHITE)
	if t<2.45:
		label("TAP TO SKIP",center.x,size.y-18,Color(WHITE,0.7),true)


var galaxy_art: Array[Texture2D] = []
var distant_art: Array[Texture2D] = []
var map_from = 0
var map_time = 0.0
var fire_center: Vector2
var fire_radius: float
var exit_button: Rect2
var flight_area = Rect2(Vector2.ZERO,FIELD)
const BOLT_SPEED = 620.0
const BOLT_LENGTH = 12.0
class Laser:
	var tip: Vector2
	var direction: Vector2

	func _init(origin:Vector2, aim:Vector2):
		tip = origin
		direction = aim

var lasers: Array[Laser] = []
var fire_inputs = {}
var shots_left = 0
var shot_delay = 0.0
var recharge = 0.0
var particles = []
var popup = ""
var popup_at: Vector2
var popup_time = 0.0
var background: Texture2D
var mobile = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or "--touch" in OS.get_cmdline_user_args()
var pad: Vector2
var margin: Vector2
var sounds = {}

func _ready():
	if Engine.is_editor_hint():
		set_physics_process(false)
		set_process_input(false)
		mobile = true
	stars.resize(MAPS.size())
	stars.fill(0)
	portal_rng.randomize()
	seed(792)
	for i in GALAXIES.size():
		galaxy_art.append(make_galaxy(i))
	load_progress()
	show_map(level)
	if not Engine.is_editor_hint():
		formation_time = 0.0
	layout()

func layout():
	var window = get_window()
	var required = Vector2i(FIELD)
	if not Engine.is_editor_hint() and window.content_scale_size!=required:
		window.content_scale_size = required
	var spare = (get_viewport_rect().size-Vector2(required)).max(Vector2.ZERO)
	margin = (spare/2).floor()
	if phase=="map":
		margin = Vector2.ZERO
	position = margin
	# Keep sector coordinates centered and open the extra width to flight.
	var screen = Rect2(-margin,get_viewport_rect().size)
	# Expand world coordinates around the sector center so physics and art scale together.
	var world_size = screen.size/GAME_SCALE
	var bounds = Rect2(screen.get_center()-world_size/2,world_size)
	if background==null or flight_area!=bounds:
		var extra_width = bounds.end.x-flight_area.end.x
		flight_area = bounds
		if phase=="idle":
			pos = start_position()
		if phase!="map":
			exit_point.x += extra_width
		background = make_sky()
	pad = Vector2(56-margin.x,screen.end.y-40)
	fire_center = Vector2(424+margin.x,screen.end.y-40) if mobile else Vector2(364,screen.end.y-19)
	fire_radius = 31 if mobile else 16
	exit_button = Rect2(screen.position+Vector2(8,8),Vector2(17,17))

func load_progress():
	var save = ConfigFile.new()
	if Engine.is_editor_hint() or save.load(SAVE_PATH)!=OK:
		return
	unlocked = clampi(save.get_value("run","unlocked",0),0,MAPS.size()-1)
	level = unlocked
	for i in MAPS.size():
		stars[i] = clampi(save.get_value("stars",str(i),0),0,3)
	attempts = save.get_value("run","attempts",0)
	retries = save.get_value("run","retries",0)
	sound = save.get_value("run","sound",true)
	hull = clampi(save.get_value("settings","hull",0),0,HULLS.size()-1)
	sensitivity = clampi(save.get_value("settings","sensitivity",1),0,2)

func save_progress():
	if Engine.is_editor_hint():
		return
	var save = ConfigFile.new()
	save.set_value("run","unlocked",unlocked)
	save.set_value("run","attempts",attempts)
	save.set_value("run","retries",retries)
	save.set_value("run","sound",sound)
	save.set_value("settings","hull",hull)
	save.set_value("settings","sensitivity",sensitivity)
	for i in MAPS.size():
		save.set_value("stars",str(i),stars[i])
	if save.save(SAVE_PATH)!=OK:
		push_warning("Could not save sector progress")

func show_map(next:int):
	formation_time = FORMATION_TIME
	map_from = level
	level = next
	reset()
	phase = "map"
	map_time = 0.0

func galaxy_of(i:int) -> int:
	return floori(float(i)/STAGES)

func galaxy_center(i:int) -> Vector2:
	var size = get_viewport_rect().size
	if size.y>size.x:
		return size*Vector2([0.28,0.7,0.29,0.7][i],0.14+i*0.236)
	return size*Vector2(0.134+i*0.244,[0.60,0.275,0.62,0.27][i])

func galaxy_scale() -> float:
	var size = get_viewport_rect().size
	return minf(size.x/480.0,size.y/270.0)*1.17

func station(i:int) -> Vector2:
	var offset = Vector2((i%STAGES-1.5)*21,54)
	return galaxy_center(galaxy_of(i))+offset*galaxy_scale()

func gear_center():
	return Vector2(get_viewport_rect().size.x-24,24)

func settings_origin():
	return ((get_viewport_rect().size-panel_size())/2).floor()

func panel_size():
	if hangar_open:
		return Vector2(388,202)
	return Vector2(380,248) if guide_open else SETTINGS_SIZE

func change_setting(row:int,step:int):
	match row:
		0: sound = !sound
		1: sensitivity = clampi(sensitivity+step,0,2)
		2:
			guide_open = true
			return
	save_progress()
	tone(640,0.08,880)

func settings_press(point:Vector2):
	var local = point-settings_origin()
	var size = panel_size()
	if not Rect2(Vector2.ZERO,size).has_point(local) or Rect2(size.x-36,0,36,31).has_point(local):
		if guide_open:
			guide_open = false
		else:
			settings_open = false
		return
	if hangar_open:
		for i in HULLS.size():
			if hull_card(i).has_point(local):
				preview = i
				tone(470,0.1,820)
				return
		if Rect2(114,159,160,32).has_point(local):
			equip_hull()
		return
	if guide_open:
		if Rect2(120,210,140,30).has_point(local):
			guide_open = false
		return
	if SOUND_ROW.has_point(local):
		settings_row = 0
		change_setting(0,1)
	elif STICK_ROW.has_point(local) and local.x>=128:
		settings_row = 1
		change_setting(1,-1 if local.x<VALUE_X else 1)
	elif GUIDE_BUTTON.has_point(local):
		settings_row = 2
		guide_open = true

func equip_hull():
	hull = preview
	save_progress()
	settings_open = false
	tone(530,0.18,1060)

func settings_key(key):
	if hangar_open:
		match key:
			KEY_ESCAPE,KEY_BACK: settings_open = false
			KEY_LEFT,KEY_RIGHT: preview = posmod(preview+(1 if key==KEY_RIGHT else -1),HULLS.size())
			KEY_ENTER,KEY_SPACE: equip_hull()
		return
	if guide_open:
		if key in [KEY_ESCAPE,KEY_BACK,KEY_SPACE,KEY_ENTER]:
			guide_open = false
		return
	match key:
		KEY_ESCAPE,KEY_BACK: settings_open = false
		KEY_UP: settings_row = posmod(settings_row-1,3)
		KEY_DOWN: settings_row = (settings_row+1)%3
		KEY_LEFT,KEY_RIGHT,KEY_ENTER,KEY_SPACE:
			change_setting(settings_row,-1 if key==KEY_LEFT else 1)

func traveling():
	return galaxy_of(map_from)!=galaxy_of(level) and map_time<JUMP_TIME

func select_sector(next:int):
	if next!=level:
		map_from = level
		level = next
		map_time = 0
		tone(420,0.13,850)

func map_press(point:Vector2):
	if forming():
		formation_time = FORMATION_TIME
		return
	if settings_open:
		settings_press(point)
		return
	if point.distance_to(Vector2(24,24))<=21:
		settings_open = true
		hangar_open = true
		preview = hull
		return
	if point.distance_to(gear_center())<=21:
		settings_open = true
		settings_row = 0
		tone(660,0.1,820)
		return
	if traveling():
		return
	var scale_px = galaxy_scale()
	for i in range(unlocked+1):
		if point.distance_to(station(i))<=10*scale_px:
			level = i
			reset()
			return
	for i in GALAXIES.size():
		if point.distance_to(galaxy_center(i))<=46*scale_px:
			if i*STAGES>unlocked:
				tone(190,0.1,90)
				return
			level = mini(i*STAGES+STAGES-1,unlocked)
			reset()
			return

func start_position() -> Vector2:
	return START+Vector2(flight_area.position.x,0)

func place_exit(target:Vector2) -> Vector2:
	return target+Vector2(flight_area.end.x-FIELD.x,0)

func reset():
	phase = "idle"
	release_stick()
	vel = Vector2.ZERO
	heading = Vector2.RIGHT
	firing = false
	pos = start_position()
	fuel = 100
	elapsed = 0
	skip_arrival = false
	popup_time = 0
	wells.clear()
	rift_locked = false
	switched = false
	exit_point = place_exit(MAPS[level][1])
	boulders = []
	if level==10:
		boulders = SLALOM_ROCKS
	elif level==TRICK:
		boulders = [Vector2(183,84),Vector2(216,207),Vector2(325,214)]
	portal_age = -1.0
	hunting = false
	lasers.clear()
	fire_inputs.clear()
	shots_left = 0
	shot_delay = 0.0
	recharge = 0.0
	for data in MAPS[level][2]:
		wells.append([Vector2(data[0],data[1]),data[2],false])

func tone(hz:int, duration:float, end:int):
	if not sound:
		return
	var key = [hz,duration,end]
	if not sounds.has(key):
		var wave = AudioStreamWAV.new()
		wave.format = AudioStreamWAV.FORMAT_8_BITS
		wave.mix_rate = 22050
		var bytes = PackedByteArray()
		var cycle = 0.0
		for i in int(duration*22050):
			var f = i/(duration*22050)
			cycle += lerpf(hz,end,f)/22050
			var value = 1 if fmod(cycle,1)<0.45 else -1
			if hz<100:
				value = randf_range(-1,1)
			bytes.append(int(32*value*(1-f)) & 255)
		wave.data = bytes
		sounds[key] = wave
	var player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = sounds[key]
	player.finished.connect(player.queue_free)
	player.play()

func direction():
	var axis = Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if stick_offset.length()>=STICK_THRESHOLDS[sensitivity]:
		axis += stick_offset.normalized()
	return axis.limit_length()

func press(point:Vector2,id):
	if phase=="map":
		map_press(point)
		return
	if phase=="victory":
		if Rect2(186,179,108,24).has_point(point):
			show_map(unlocked)
		return
	if exit_button.has_point(point):
		save_progress()
		show_map(level+1 if phase=="clear" and level<MAPS.size()-1 else level)
		return
	if phase=="clear":
		return
	if phase in ["idle","flight"] and point.distance_to(fire_center)<=fire_radius:
		fire_inputs[id] = true
		shoot()
	elif mobile and stick_owner==null and point.distance_to(pad)<=42:
		stick_owner = id
		drag_stick(point)

func drag_stick(point:Vector2):
	stick_offset = (point-pad).limit_length(STICK_TRAVEL)

func release_stick():
	stick_owner = null
	stick_offset = Vector2.ZERO

func release_control(id):
	if stick_owner==id:
		release_stick()
	fire_inputs.erase(id)

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and settings_open:
		settings_key(KEY_BACK)
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		release_stick()
		fire_inputs.clear()

func _input(event):
	if forming() and event is InputEventKey and event.pressed:
		formation_time = FORMATION_TIME
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if phase=="map":
			if settings_open:
				settings_key(event.keycode)
				return
			if event.keycode==KEY_ESCAPE:
				settings_open = true
				return
			if traveling():
				return
			if event.keycode in [KEY_ENTER,KEY_SPACE]:
				reset()
			elif event.keycode in [KEY_RIGHT,KEY_LEFT]:
				select_sector(clampi(level+(1 if event.keycode==KEY_RIGHT else -1),0,unlocked))
			return
		if event.keycode==KEY_ESCAPE and phase in ["idle","flight","dead"]:
			save_progress()
			show_map(level)
			return
		if event.keycode==KEY_SPACE:
			shoot()
		if event.keycode==KEY_R and phase!="victory":
			retry()
	if event is InputEventScreenTouch:
		if not mobile:
			mobile = true
			layout()
		if event.pressed:
			press(event.position-margin,event.index)
		else:
			release_control(event.index)
	elif event is InputEventScreenDrag and stick_owner==event.index:
		drag_stick(event.position-margin)
	elif event is InputEventMouseButton and event.device!=-1 and event.button_index==1:
		if event.pressed:
			press(event.position-margin,-2)
		else:
			release_control(-2)
	elif event is InputEventMouseMotion and stick_owner==-2:
		drag_stick(event.position-margin)

func retry():
	retries += 1
	reset()

func gravity(p:Vector2):
	var d: Vector2
	var acc = Vector2.ZERO
	for w in wells:
		d = w[0]-p
		if d.length()<84:
			acc += d.normalized()*G[w[1]]*285000/maxf(225,d.length_squared())
	if level==MAGNETS:
		for mine in MINES:
			var delta = mine-p
			if delta.length()<72:
				acc += delta.normalized()*180*(1-delta.length()/72)
		if p.x>205 and p.x<310:
			acc.y += 190
	if level==MIRROR:
		acc.y += -120 if switched else 32
	d = exit_point-p
	if d.length()<50:
		acc += d.normalized()*320
	return acc

func comet_position(track):
	var age = fposmod(elapsed+track.y,2.65)-0.75
	return Vector2(track.x-54*age,305-270*age)

func satellite():
	return Vector2(308+26*sin(elapsed*1.6),144+67*cos(elapsed*2.3))

func contact(p):
	for lane in MAPS[level][3]:
		if rock_time(lane)>=0 and p.distance_to(rock(lane))<14:
			return "rock"
	match level:
		COMETS:
			for track in CROSSINGS:
				if p.distance_to(comet_position(track))<15:
					return "comet"
		SALVAGE:
			if p.distance_to(satellite())<19:
				return "satellite"
			for chunk in ICE:
				if p.distance_to(chunk)<18:
					return "ice"
		MAGNETS:
			for mine in MINES:
				if p.distance_to(mine)<16:
					return "mine"
	for center in boulders:
		if p.distance_to(center)<27:
			return "rock"
	if p.distance_to(exit_point)<17:
		return "goal"
	for w in wells:
		if p.distance_to(w[0])<=12+w[1]:
			return "core"
	if not flight_area.has_point(p):
		return "lost"
	return ""

func burst(at,color,count):
	for i in count:
		particles.append([at,Vector2.from_angle(randf()*TAU)*randf_range(12,75),randf_range(0.15,0.6),color])

func message(s):
	popup = s
	popup_at = pos
	popup_time = 1.0

func die():
	phase = "dead"
	delay = 0.55
	burst(pos,RED,32)
	popup_time = 0
	tone(90,0.48,20)

const ROCK_WARNING = 0.75

# Reuse the same segment for rendering, collision and portal clearance.
func rock_entry(data):
	return Vector2(data[0],-15) if data[2]>0 else Vector2(data[1],285)

func rock_velocity(data):
	return Vector2((data[1]-data[0])/300.0,1)*data[2]

func rock_time(data):
	return fposmod(elapsed-data[3],5.6)-ROCK_WARNING

func rock(data):
	return rock_entry(data)+rock_velocity(data)*rock_time(data)

func near_lane(point):
	for data in MAPS[level][3]:
		var closest = Geometry2D.get_closest_point_to_segment(point,Vector2(data[0],-15),Vector2(data[1],285))
		if point.distance_to(closest)<46:
			return true
	return false

func draw_rock(data):
	var velocity = rock_velocity(data)
	var age = rock_time(data)
	if age<0:
		var edge = 36 if velocity.y>0 else 232
		var warning = rock(data)+velocity*((edge-rock(data).y)/velocity.y)
		var tint = RED if int(age*10)%2 else GOLD
		arrow(warning,velocity.angle(),tint)
		arrow(warning+velocity.normalized()*8,velocity.angle(),tint)
		return
	var point = rock(data)
	if point.y < flight_area.position.y-14 or point.y > flight_area.end.y+14:
		return
	for j in 6:
		var spark = point-velocity.normalized()*(12+j*3)
		box(spark.x,spark.y,2,2,Color(GOLD,0.8-j*0.13))
	world_transform(point.round(),floor(age*6)*PI/8)
	sprite(ROCK,Vector2.ZERO,2)
	world_transform(Vector2.ZERO)

func open_portal():
	# Leave room for the warning, the ship, and the exit vortex.
	for attempt in 49:
		var point = Vector2(portal_rng.randf_range(22,458),portal_rng.randf_range(52,214))
		if attempt==48:
			point = Vector2(447,52 if exit_point.y>135 else 214)
		if point.distance_to(pos)<118 or point.distance_to(exit_point)<52:
			continue
		if boulders.any(func(center):return point.distance_to(center)<48) or wells.any(func(w):return point.distance_to(w[0])<80):
			continue
		if near_lane(point):
			continue
		portal_pos = point
		portal_age = 0
		tone(820,0.25,380)
		return

func destroy_hunter():
	hunting = false
	portal_age = -1.0
	burst(hunter,Color.GREEN,12)

func shoot():
	if phase in ["idle","flight"] and recharge<=0 and shots_left==0:
		if phase=="idle":
			skip_arrival = true
		shots_left = 3

func update_cannon(dt):
	recharge -= dt
	shot_delay -= dt
	if Input.is_key_pressed(KEY_SPACE) or not fire_inputs.is_empty():
		shoot()
	if shots_left>0 and shot_delay<=0:
		lasers.append(Laser.new(pos+heading*10,heading))
		tone(1400,0.07,440)
		shots_left -= 1
		shot_delay = 0.09
		if shots_left==0:
			recharge = 0.45
	for i in range(lasers.size()-1,-1,-1):
		var bolt = lasers[i]
		bolt.tip += bolt.direction*BOLT_SPEED*dt
		var collision = contact(bolt.tip)
		if collision in ["core","rock"]:
			burst(bolt.tip,GOLD,4)
		elif hunting and bolt.tip.distance_to(hunter)<11:
			destroy_hunter()
			message("ALIEN DOWN")
		elif collision!="lost":
			continue
		lasers.remove_at(i)

func update_portal(dt):
	if portal_age>=0:
		portal_age += dt
		if portal_age>=OPEN_TIME and not hunting:
			hunter = portal_pos
			hunting = true
			burst(hunter,Color.GREEN,9)
			tone(290,0.18,610)
		if portal_age>=OPEN_TIME+CLOSE_TIME:
			portal_age = -1.0
	if hunting:
		# Slide around the outer ring rather than passing through the disk.
		var next = hunter.move_toward(pos,(58+level*4)*dt)
		for well in wells:
			var offset = next-well[0]
			var clearance = 73 if well[1]==3 else 66
			if offset.length()<clearance:
				next = well[0]+offset.normalized()*clearance
		# A second ring can redirect the step back into the first one.
		for well in wells:
			if next.distance_to(well[0])<(72 if well[1]==3 else 65):
				next = hunter
				break
		for center in boulders:
			if next.distance_to(center)<39:
				next = hunter
				break
		# Intercept approaching rocks before the two sprite outlines meet.
		for lane in MAPS[level][3]:
			if rock_time(lane)>=0 and next.distance_to(rock(lane))<36:
				destroy_hunter()
				return
		hunter = next
		if hunter.distance_to(pos)<13:
			die()

func trick_sector():
	var at_entry = pos.distance_to(RIFT_IN)<18
	var at_exit = pos.distance_to(RIFT_OUT)<18
	if not at_entry and not at_exit:
		rift_locked = false
	elif not rift_locked:
		rift_locked = true
		burst(pos,CYAN,16)
		pos = RIFT_OUT if at_entry else RIFT_IN
		burst(pos,GOLD,16)
		tone(390,0.26,1120)
	if level==MIRROR:
		if not switched and pos.x>=236:
			switched = true
			message("GRAVITY FLIP")
			boulders.append(Vector2(366,179))
			burst(Vector2(366,179),GOLD,16)
			tone(900,0.22,210)
		return
	if not switched and pos.x>=245:
		switched = true
		burst(exit_point,GOLD,24)
		boulders.append(exit_point)
		exit_point = place_exit(REAL_EXIT)
		burst(exit_point,CYAN,24)
		tone(920,0.21,280)
		message("EXIT MOVED")

func tick(dt):
	if phase in ["idle","flight"]:
		elapsed += dt
	if phase=="flight":
		update_portal(dt)
	if phase=="dead" or phase=="clear":
		delay -= dt
		if delay<=0:
			if phase=="dead":
				retry()
			elif level==MAPS.size()-1:
				phase = "victory"
			else:
				show_map(level+1)
		return
	var axis = direction()
	if phase=="idle":
		if axis.is_zero_approx():
			update_cannon(dt)
			return
		phase = "flight"
		attempts += 1
		if level>=3 and level<TRICK:
			open_portal()
	firing = not axis.is_zero_approx() and fuel>0
	# Turn the hull and exhaust together, easing into the requested heading.
	var target = axis if firing else vel
	if firing or target.length()>1:
		var turn = heading.angle_to(target)
		var step = minf(TURN_RATE,absf(turn)*18)*dt
		heading = heading.rotated(clampf(turn,-step,step)).normalized()
	update_cannon(dt)
	if firing:
		var burn = minf(dt,fuel/14)
		vel += axis*burn*230
		fuel = maxf(0,fuel-burn*14)
		if Engine.get_physics_frames()%3==0:
			particles.append([pos-heading*9,-heading*65,0.15,GOLD])
		if Engine.get_physics_frames()%6==0:
			tone(52,0.09,33)
	vel += gravity(pos)*dt
	pos += vel*dt
	if level in [TRICK,MIRROR]:
		trick_sector()
	match contact(pos):
		"comet": die()
		"satellite": die()
		"ice": die()
		"mine": die()
		"rock": die()
		"core": die()
		"lost": die()
		"goal":
			stars[level] = maxi(stars[level],1+int(fuel>=25)+int(fuel>=50))
			unlocked = maxi(unlocked,mini(level+1,MAPS.size()-1))
			save_progress()
			phase = "clear"
			delay = 1.35
			message("SECTOR CLEAR")
			burst(pos,GOLD,36)
			tone(523,0.17,523)
			get_tree().create_timer(0.16).timeout.connect(tone.bind(784,0.35,1046))
	for w in wells:
		var dist = pos.distance_to(w[0])
		if dist<46:
			w[2] = true
		elif dist>=84 and w[2]:
			w[2] = false
			if vel.length()>180 and phase=="flight":
				fuel = minf(100,fuel+12)
				message("SLINGSHOT +12 FUEL")
				burst(pos,GOLD,18)
				tone(660,0.29,1320)

func _physics_process(dt):
	if phase=="map":
		map_time += dt
		formation_time = minf(FORMATION_TIME,formation_time+dt)
	elif phase!="victory":
		for i in 2:
			tick(dt/2)
	clock_time += dt
	popup_time -= dt
	for part in particles.duplicate():
		part[0] += part[1]*dt
		part[2] -= dt
		if part[2]<=0:
			particles.erase(part)
	layout()
	queue_redraw()

const FONT = {
"A":"7e1111117e","B":"7f49494936","C":"3e41414122","D":"7f4141221c","E":"7f49494941","F":"7f09090901","G":"3e41495172","H":"7f0808087f","I":"00417f4100","J":"2040413f01","K":"7f08142241","L":"7f40404040","M":"7f020c027f","N":"7f0204087f","O":"3e4141413e","P":"7f09090906","Q":"3e4151215e","R":"7f09192946","S":"2649494932","T":"01017f0101","U":"3f4040403f","V":"1f2040201f","W":"7f2018207f","X":"6314081463","Y":"0304780403","Z":"6151494543",
"0":"3e4551493e","1":"00427f4000","2":"6249515146","3":"2241494936","4":"1814127f10","5":"2f49494931","6":"3e49494932","7":"0109710503","8":"3649494936","9":"264949493e",".":"0000600000",":":"0000360000","/":"6010080403","+":"08083e0808","-":"0808080808","%":"6313086463"
}
func box(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),w,h),c)

func label(s:String,x,y,c=WHITE,center=false,size=1,bold=false):
	if center:
		x -= floor(s.length()*3*size)
	for ch in s:
		if FONT.has(ch):
			for i in 5:
				var bits = FONT[ch].substr(i*2,2).hex_to_int()
				for j in 7:
					if bits & (1<<j):
						box(x+i*size+(floor((7-j)/3.0) if bold else 0),y+j*size,size+int(bold),size,c)
		x += 6*size

func make_sky():
	var width = int(flight_area.size.x)
	var img = Image.create(width,270,false,Image.FORMAT_RGB8)
	var noise = FastNoiseLite.new()
	noise.frequency = 0.018
	noise.fractal_octaves = 5
	for x in width:
		for y in 270:
			var n = noise.get_noise_2d(x,y)
			var mist = maxf(0,1-abs(y-252+x*0.44+76*n)/96)
			var a = floor(12*mist*maxf(0,0.62+n+randf()*0.095))/12
			var c = Color("070a20").lerp(Color("292165"),a)
			c = c.lerp(Color("77359d"),maxf(0,a-0.54))
			c = c.lerp(Color("114684"),maxf(0,noise.get_noise_2d(x+250,y)-0.17))
			img.set_pixel(x,y,c)
	for i in int(width*2.5):
		img.set_pixel(randi()%width,randi()%270,[Color("424477"),Color("59548d"),Color("99baff"),WHITE][randi()%4]*randf_range(0.38,1))
	return ImageTexture.create_from_image(img)

func glow(p,r,c):
	for i in range(12,0,-1):
		draw_circle(p,r*i/12,Color(c,0.047))

func ring(p,r,c):
	for i in 60:
		var v = p+Vector2.from_angle(i*TAU/60+clock_time*0.06)*r
		box(v.x,v.y,2,1,c)

func hole(w):
	var p = w[0]
	var tier = w[1]
	var c = COLORS[tier]
	var r = 9+tier
	glow(p,40,c)
	ring(p,46,Color(c,0.8))
	if tier==3:
		ring(p,51+sin(clock_time*5)*2,GOLD)
	for i in 26+tier*10:
		var f = fmod(i*0.618+clock_time*0.29,1)
		var v = p+Vector2.from_angle(i*2.4+f)*(46-34*f)
		box(v.x,v.y,1,1,Color(c,0.85))
	for layer in 2:
		for band in 7:
			for i in 88:
				var a = i*TAU/88
				if int(sin(a)>0)!=layer or sin(a*3+band*4-clock_time*(4+band*0.3))>0.74:
					continue
				var v = p+Vector2(cos(a)*(16+band*2),sin(a)*(4+band*0.7)).rotated(-0.29)
				box(v.x,v.y,2,1,Color(c.lerp(WHITE,0.65 if band<2 else 0.12),1-band*0.115))
		if layer==0:
			draw_circle(p,r+4,c)
			draw_circle(p,r+2,c.lerp(WHITE,0.7))
			draw_circle(p,r,Color.BLACK)
	world_label("%.1fG"%G[tier],p+Vector2(0,31),c)

func vortex(p):
	glow(p,45,CYAN)
	for arm in 6:
		var c = CYAN if arm%2==0 else GOLD
		for i in 48:
			var v = p+Vector2.from_angle(arm*TAU/6+(1 if arm%2 else -1)*(i*0.041+clock_time*1.8))*(5+i*0.51)
			box(v.x,v.y,3 if i<32 else 2,2,Color(c,1-i/60.0))
	draw_circle(p,14,CYAN)
	draw_circle(p,12,WHITE)
	draw_circle(p,10,Color("124bb4"))
	draw_circle(p,7,INK)
	world_label("EXIT",p+Vector2(0,35),GOLD)

const SHIP = [
 ".......ww.......",
 ".......ww.......",
 "......swws......",
 "......wwww......",
 ".....wwssww.....",
 ".....wbbbbw.....",
 "....swbccbws....",
 "..o.wbcwwcbw.o..",
 "..oswbccccbwso..",
 ".oowwbddddbwwoo.",
 ".wwwssbbbbsswww.",
 "wwwsswwwwwwsswww",
 "wss..swoows..ssw",
 "so...bbbbbb...os",
 ".....sdddds.....",
 "......cccc......"]
const HULL_NAMES = ["PIONEER","EMBER","MANTA","PHANTOM"]
const HULLS = [SHIP,[
 ".......yy.......",
 ".......ww.......",
 "......ywwy......",
 "......owwo......",
 ".....yobboy.....",
 ".....obyybo.....",
 ".y..yobwwboy..y.",
 ".o..wobyybow..o.",
 ".o.ywwboobwwy.o.",
 ".oywoybbbbyowyo.",
 ".ywooyywwyyoowy.",
 ".woobwwyywwboow.",
 ".oob.ssbbss.boo.",
 ".ob..bdyydb..bo.",
 ".b...soooos...b.",
 "......yyyy......"],[
 ".......ww.......",
 "......wggw......",
 ".....wgbbgw.....",
 "....wgbccbgw....",
 "...wggbwwbggw...",
 "..wgggbccbgggw..",
 ".wggssbbbbssggw.",
 "wggsswwggwwssggw",
 "ggsswggggggwssgg",
 "gswggswwwwsggwsg",
 "swggs.bggb.sggws",
 "wggs..bddb..sggw",
 "ggs..sswwss..sgg",
 "gs...bggggb...sg",
 "s.....dddd.....s",
 "......cccc......"],[
 ".......vv.......",
 "..v....ww....v..",
 "..v...vwwv...v..",
 "..w...pwwp...w..",
 "..wv.vpbbpv.vw..",
 "..vwpvbccbvpwv..",
 ".vpwvvbwwbvvwpv.",
 ".vpvvpbccbpvvpv.",
 ".vpvpsbbbbspvpv.",
 ".vpvssvwwvssvpv.",
 ".vps.vvppvv.spv.",
 ".ps..pvwwvp..sp.",
 ".s...sbppbs...s.",
 ".....bvvvvb.....",
 "......pccp......",
 "......cccc......"]]
const ROCK = ["...aaaaa...","..awwwwaa..",".awwasssaa.","awwaasssssa","awasaaawwsa","awaaaawwwsa","assawwaassa",".assaaassa.","..asssssa..","...aaaaa..."]
const BUG = ["..g.....g..","...g...g...","..ggggggg..",".ggbgggbgg.","gggbgggbggg","g.ggggggg.g","g.g.....g.g","...gg.gg..."]
const PALETTE = {"v":Color("c789ff"),"p":Color("852ade"),"y":GOLD,"w":WHITE,"s":Color("8994bc"),"b":INK,"c":CYAN,"d":Color("1063a1"),"o":Color("ff7946"),"g":Color("85ff65"),"a":Color("544871")}
func sprite(rows,p,scale_px=1,flip=1):
	var origin = p.round()-Vector2(rows[0].length()/2.0,rows.size()/2.0)*scale_px
	for y in rows.size():
		for x in rows[y].length():
			var k = rows[y][x]
			if PALETTE.has(k):
				box(origin.x+(x if flip>0 else rows[y].length()-1-x)*scale_px,origin.y+y*scale_px,scale_px,scale_px,PALETTE[k])

const EMERGE_END = 0.73
const ENTRY_END = 1.04

func arrival_gate(entry:Vector2):
	var scale_px = smoothstep(0.0,0.2,elapsed)*(1.0-smoothstep(EMERGE_END,ENTRY_END,elapsed))
	if scale_px<0.02:
		return
	world_transform(entry,0,Vector2(0.55,1)*scale_px)
	glow(Vector2.ZERO,29,CYAN)
	draw_circle(Vector2.ZERO,18,INK)
	for arm in 4:
		for j in 26:
			var a = arm*PI/2+j*0.08-elapsed*7
			var p = Vector2.from_angle(a)*(4+j*0.52)
			box(p.x,p.y,2,2,Color(CYAN,0.3+j*0.026))
	draw_arc(Vector2.ZERO,18,0,TAU,56,CYAN,2)
	draw_arc(Vector2.ZERO,16,0,TAU,56,WHITE,1)
	for i in 16:
		var angle = i*TAU/16+elapsed*4
		var v = Vector2.from_angle(angle)*(19+fmod(19*i+elapsed*35,9))
		box(v.x,v.y,2,2,GOLD if i%3==0 else CYAN)
	world_transform(Vector2.ZERO)

func spaceship():
	var at = pos
	var rows = HULLS[hull]
	# Animate only the sprite so the level starts at rest and accepts input immediately.
	if phase=="idle" and not skip_arrival and elapsed<ENTRY_END and not Engine.is_editor_hint():
		var entry = pos-ENTRY_OFFSET
		arrival_gate(entry)
		var progress = smoothstep(0.18,EMERGE_END,elapsed)
		at = (entry-Vector2(8,0)).lerp(pos,progress)
		var visible_rows = clampi(roundi(at.x-entry.x)+8,0,rows.size())
		if elapsed<0.18:
			return
		if visible_rows<rows.size():
			rows = rows.duplicate()
			for y in range(visible_rows,rows.size()):
				rows[y] = ".".repeat(rows[y].length())
	world_transform(at.round(),heading.angle()+PI/2)
	if firing:
		var flame = 5+int(clock_time*24)%4
		box(-2,8,4,flame,Color("ff7842"))
		box(-1,8,2,flame-2,GOLD)
		box(-1,8,2,2,WHITE)
	sprite(rows,Vector2.ZERO)
	if shot_delay>0.045:
		box(-2,-12,4,4,CYAN)
		box(-1,-13,2,5,WHITE)
	world_transform(Vector2.ZERO)

func arrow(p,a,c):
	for i in 5:
		var v = p+Vector2(2-i,0).rotated(a)
		var s = Vector2(0,i).rotated(a)
		draw_line(v-s,v+s+Vector2(0.1,0.1),c,1.6)

func button(x,y,w,h,s,c=WHITE):
	box(x,y,w,h,Color("343762"))
	box(x+1,y+1,w-2,h-2,Color("10132f"))
	label(s,x+w/2,y+(h-7)/2,c,true)

func rating(x,y,count,total=3):
	for i in total:
		var points = PackedVector2Array()
		for k in 10:
			points.append(Vector2(x+i*16,y)+Vector2.from_angle(k*PI/5-PI/2)*(7 if k%2==0 else 3.5))
		draw_colored_polygon(points,GOLD if i<count else Color("45486b"))

func draw_joystick():
	var active = stick_offset.length()>=STICK_THRESHOLDS[sensitivity]
	var knob = pad+stick_offset
	draw_circle(pad,36,Color("101732"))
	draw_arc(pad,36,0,TAU,64,Color("404676"),1.5)
	draw_arc(pad,20,0,TAU,48,Color("26365a"),1)
	for i in 4:
		var angle = i*PI/2
		var axis = Vector2.from_angle(angle)
		var lit = active and axis.dot(stick_offset.normalized())>0.5
		arrow(pad+axis*29,angle,GOLD if lit else CYAN)
	draw_circle(knob,12,CYAN if active else Color("56669f"))
	draw_circle(knob,10,Color("183768"))
	if active:
		arrow(knob,stick_offset.angle(),WHITE)
	else:
		draw_circle(knob,4,CYAN)

# Bake the luminous dust lanes once. Only the disc transform changes per frame.
func make_galaxy(index:int) -> Texture2D:
	var img = Image.create(128,128,false,Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 918+index
	var hue = HUES[index]
	var arms = [2,3,2,4][index]
	for y in 128:
		for x in 128:
			var p = Vector2(x-64,y-64)
			var r = p.length()
			if r>=63:
				continue
			var spin = p.angle()+log(1.0+r*0.09)*(3.1+index*0.27)
			var wave = 0.5+0.5*cos(arms*spin+0.34*sin(r*0.72)+rng.randf_range(-0.45,0.45))
			var dust = pow(wave,3)*rng.randf_range(0.33,1.4)
			var fade = 1.0-smoothstep(19,62,r)
			var core = exp(-r*r/96.0)
			var color = hue.lerp(WHITE,minf(1,core*1.6+dust*0.36))
			color.a = minf(1.0,core+fade*(0.14+dust*0.88))
			img.set_pixel(x,y,color)
	for i in 650:
		var r = rng.randf_range(5,54)
		var angle = TAU*(i%arms)/arms-log(1.0+r*0.09)*(3.1+index*0.27)+rng.randfn(0,0.19)
		var p = Vector2(64,64)+Vector2.from_angle(angle)*r
		img.set_pixelv(Vector2i(p),Color(WHITE,rng.randf_range(0.3,1.0)))
	var texture = ImageTexture.create_from_image(img)
	# Keep the spiral silhouette without the colored glow or orbiting stars.
	for y in 128:
		for x in 128:
			var alpha = img.get_pixel(x,y).a
			img.set_pixel(x,y,Color(0.55,0.59,0.76,alpha*0.62))
	distant_art.append(ImageTexture.create_from_image(img))
	return texture

func travel_point(a:Vector2,b:Vector2,t:float):
	return a.lerp(b,t)+Vector2(0,-24*sin(t*PI))

func draw_galaxy(i:int):
	var anim = clock_time
	var center = galaxy_center(i)
	var selected = galaxy_of(level)==i
	var locked = unlocked<i*STAGES
	var hue = HUES[i]
	var tilt = [-0.32,0.39,-0.44,0.21][i]
	var squash = [0.56,0.7,0.48,0.63][i]
	var scale_px = galaxy_scale()
	var scale_factor = scale_px*(1.0+0.035*sin(anim*1.7+i) if selected else 0.89)
	var spin = i*1.0 if locked else anim*0.13+i
	if not locked:
		glow(center,(50 if selected else 36)*scale_px,hue)
	var disc = Transform2D(tilt,center).scaled_local(Vector2(1,squash)*scale_factor)
	draw_set_transform_matrix(disc.rotated_local(spin))
	draw_texture(distant_art[i] if locked else galaxy_art[i],Vector2(-64,-64))
	draw_set_transform(Vector2.ZERO)
	if locked:
		return
	draw_circle(center,3,WHITE)
	for j in 6:
		var a = anim*(0.6+j*0.04)+j*TAU/6
		var orbit = Vector2(cos(a),sin(a)*squash).rotated(tilt)
		draw_circle(center+orbit*(21+j*5)*scale_px,1,hue)
	if selected:
		for j in 4:
			var a = anim*0.44+j*PI/2
			draw_arc(center,46*scale_px,a,a+0.45,12,CYAN,1.5)
	# Each star belongs to a playable sector in this galaxy.
	for j in STAGES:
		var sector = i*STAGES+j
		if sector>unlocked:
			break
		var at = station(sector)
		var tint = GOLD if stars[sector]>0 else CYAN
		if sector==level:
			glow(at,12,tint)
		var points = PackedVector2Array()
		for k in 10:
			var radius = 7 if k%2==0 else 3
			points.append(at+Vector2.from_angle(k*PI/5-PI/2)*radius)
		draw_colored_polygon(points,tint)

func draw_jump():
	var start = galaxy_center(galaxy_of(map_from))
	var end = galaxy_center(galaxy_of(level))
	var t = smoothstep(0.0,JUMP_TIME,map_time)
	for j in range(12,0,-1):
		var tail = travel_point(start,end,maxf(0,t-j*0.012))
		draw_circle(tail,3.0-j*0.18,Color(CYAN,1-j/13.0))
	var pulse = travel_point(start,end,t)
	glow(pulse,12,CYAN)
	draw_circle(pulse,3,CYAN)
	draw_circle(pulse,1.8,WHITE)

func draw_routes():
	for i in GALAXIES.size()-1:
		var a = galaxy_center(i)
		var b = galaxy_center(i+1)
		var tint = CYAN if unlocked>=(i+1)*STAGES else Color("939cc6")
		var path = PackedVector2Array()
		for j in 33:
			path.append(travel_point(a,b,j/32.0))
		draw_polyline(path,Color(INK,0.85),4,true)
		draw_polyline(path,Color(tint,0.72),1.5,true)
		var pulse = travel_point(a,b,fposmod(clock_time*0.4+i*0.35,1.0))
		glow(pulse,7,tint)
		draw_circle(pulse,1.5,WHITE)

func draw_map():
	var size = get_viewport_rect().size
	draw_texture_rect(background,Rect2(Vector2.ZERO,size),false)
	draw_rect(Rect2(Vector2.ZERO,size),Color(INK,0.29))
	for i in int(size.x*size.y/2400.0):
		var p = Vector2((i*137)%int(size.x),(i*73)%int(size.y))
		var tint = Color(WHITE,0.5+0.45*sin(clock_time*2+i))
		box(p.x-1,p.y,3,1,tint)
		box(p.x,p.y-1,1,3,tint)
	draw_routes()
	for i in GALAXIES.size():
		draw_galaxy(i)
	if forming():
		draw_formation(size)
		return
	if traveling():
		draw_jump()
	draw_circle(Vector2(24,24),16,Color("0b102e"))
	draw_arc(Vector2(24,24),16,0,TAU,48,CYAN,1)
	sprite(HULLS[hull],Vector2(24,24))
	draw_gear()
	if settings_open:
		draw_settings()

func draw_gear():
	var center = gear_center()
	draw_circle(center,16,Color("0b102e"))
	draw_arc(center,16,0,TAU,48,Color("43527a"),1)
	draw_set_transform(center)
	for j in 8:
		draw_set_transform(center,j*PI/4)
		box(-1.5,-10,3,5,CYAN)
	draw_circle(Vector2.ZERO,7.8,CYAN)
	draw_circle(Vector2.ZERO,4,INK)
	draw_set_transform(Vector2.ZERO)

func hull_card(i:int):
	return Rect2(12+i*92,47,88,100)

func draw_hangar():
	for i in HULLS.size():
		var card = hull_card(i)
		var at = card.get_center()
		var accent = [CYAN,GOLD,Color("85ff65"),Color("c789ff")][i]
		draw_rect(card,accent if i==preview else Color("343762"))
		draw_rect(card.grow(-2),Color("161d40") if i==preview else INK)
		glow(at-Vector2(0,9),33,accent)
		sprite(HULLS[i],at-Vector2(0,9),3)
		label(HULL_NAMES[i],at.x,128,accent,true)
		if hull==i:
			box(at.x-12,141,24,2,GOLD)
	button(114,159,160,32,"DONE" if hull==preview else "EQUIP",CYAN)

func draw_settings():
	var size = panel_size()
	draw_rect(get_viewport_rect(),Color(INK,0.78))
	draw_set_transform(settings_origin())
	box(0,0,size.x,size.y,Color("405782"))
	box(1,1,size.x-2,size.y-2,Color("0a0e27"))
	box(1,1,size.x-2,30 if size==SETTINGS_SIZE else 33,Color("161d40"))
	label("SHIP DESIGN" if hangar_open else ("HOW TO PLAY" if guide_open else "SETTINGS"),15,10,WHITE,false,2,true)
	var x = size.x-19
	draw_line(Vector2(x-5,12),Vector2(x+5,22),CYAN,2)
	draw_line(Vector2(x+5,12),Vector2(x-5,22),CYAN,2)
	if hangar_open:
		draw_hangar()
	elif guide_open:
		draw_guide()
	else:
		if settings_row<2:
			var row = SOUND_ROW if settings_row==0 else STICK_ROW
			draw_rect(row,Color("19274a"))
			box(2,row.position.y,2,row.size.y,CYAN)
		label("SOUND",12,44,WHITE)
		label("ON" if sound else "OFF",159,44,CYAN if sound else WHITE,true)
		box(184,39,37,17,CYAN if sound else Color("474b70"))
		box(204 if sound else 186,41,15,13,INK)
		label("STICK SENSITIVITY",12,76,WHITE)
		arrow(Vector2(VALUE_X-35,79),PI,CYAN)
		arrow(Vector2(VALUE_X+35,79),0,CYAN)
		label(SENSITIVITY_NAMES[sensitivity],VALUE_X,76,GOLD,true)
		button(GUIDE_BUTTON.position.x,GUIDE_BUTTON.position.y,GUIDE_BUTTON.size.x,GUIDE_BUTTON.size.y,"HOW TO PLAY",GOLD if settings_row==2 else CYAN)
		arrow(Vector2(211,113),0,CYAN)
	draw_set_transform(Vector2.ZERO)

func draw_guide():
	var steps = [
		["LAUNCH","TAP A GLOWING GALAXY OR REPLAY A GOLD STAR."],
		["STEER","DRAG THE STICK. RELEASE TO COAST." if mobile else "USE WASD OR ARROWS. RELEASE TO COAST."],
		["AIM","FACE THE ALIEN AND HOLD FIRE." if mobile else "FACE THE ALIEN AND HOLD SPACE."],
		["GRAVITY","CURVE AROUND WELLS. AVOID THE CORES."],
		["GOAL","REACH THE EXIT. SAVE FUEL FOR MORE STARS."]
	]
	for i in steps.size():
		var y = 48+i*32
		label(steps[i][0],15,y,CYAN)
		label(steps[i][1],15,y+12,WHITE)
	button(120,210,140,30,"BACK",CYAN)

func hud():
	var screen = Rect2(-margin,get_viewport_rect().size)
	draw_set_transform(exit_button.get_center(),0,Vector2(0.5,0.5))
	draw_polyline(PackedVector2Array([
		Vector2(1,-8),Vector2(9,-8),Vector2(9,8),Vector2(1,8)
	]),RED,2)
	draw_line(Vector2(-9,0),Vector2(4,0),RED,2)
	draw_polyline(PackedVector2Array([
		Vector2(-4,-5),Vector2(-9,0),Vector2(-4,5)
	]),RED,2)
	draw_set_transform(Vector2.ZERO)
	var x = screen.get_center().x-68
	var y = screen.position.y+15
	var col = RED if fuel<25 else (GOLD if fuel<50 else CYAN)
	label("JET",x,y,col)
	for i in 20:
		box(x+29+i*4,y-1,3,9,col if fuel>i*5 else Color("343558"))
	label("%d%%"%ceil(fuel),x+113,y,WHITE)
	for w in wells:
		if pos.distance_to(w[0])<84:
			var right = screen.end.x-78
			label("PULL",right,y,WHITE)
			label("%.1fG"%G[w[1]],right+31,y,COLORS[w[1]])
			break
	if phase in ["idle","flight"]:
		var tint_fire = GOLD if recharge<=0 and shots_left==0 else RED
		draw_circle(fire_center,fire_radius,tint_fire)
		draw_circle(fire_center,fire_radius-2,Color("36172d") if tint_fire==RED else Color("322339"))
		draw_arc(fire_center,fire_radius-5,0,TAU,64,Color("7b5151"),1)
		label("FIRE",fire_center.x,fire_center.y-(7 if mobile else 3),tint_fire,true,2 if mobile else 1,true)
	if mobile:
		draw_joystick()
	else:
		label("SPACE",306,y,GOLD)

func draw_space_hazards():
	match level:
		COMETS:
			for track in CROSSINGS:
				var head = comet_position(track)
				if head.y>285:
					var marker = Vector2(track.x-14,228)
					arrow(marker,-1.77,RED if int(elapsed*10)%2 else GOLD)
					continue
				for i in 17:
					var tail = head+Vector2(i*0.8,i*4)
					var radius = 6-i/3
					box(tail.x-radius,tail.y,2*radius+1,4,Color(GOLD.lerp(RED,i/17.0),1-i/17.0))
				draw_circle(head,9,GOLD)
				draw_circle(head,6,WHITE)
		SALVAGE:
			for chunk in ICE:
				draw_set_transform(chunk,0,Vector2.ONE)
				for i in range(-12,13):
					var width = 14-maxi(0,absi(i)-5)
					box(-width,i,width*2,1,CYAN)
					box(-width+2,i,width*2-4,1,Color("3288d4"))
				box(-8,-7,8,3,WHITE)
				box(-8,-4,3,5,WHITE)
				draw_set_transform(Vector2.ZERO)
			var sat = satellite().round()
			box(sat.x-16,sat.y-1,33,3,WHITE)
			for side in [-1,1]:
				for cell in 3:
					box(sat.x+side*(9+cell*4)-1,sat.y-5,3,11,Color("638bff"))
			box(sat.x-5,sat.y-7,11,15,GOLD)
			box(sat.x-3,sat.y-5,7,11,WHITE)
			box(sat.x-1,sat.y-10,3,3,RED)
		MAGNETS:
			for x in range(217,307,16):
				for j in 5:
					var y = 50+fmod(elapsed*82+j*34+x,169)
					arrow(Vector2(x,y),PI/2,Color(GOLD,0.6))
			for mine in MINES:
				ring(mine,71,Color(RED,0.54))
				glow(mine,19,RED)
				for i in 8:
					var spike = mine+Vector2.from_angle(i*TAU/8+elapsed)*10
					box(spike.x-2,spike.y-2,5,5,RED)
				draw_circle(mine,9,INK)
				draw_circle(mine,5,RED if int(elapsed*6)%2 else GOLD)
		MIRROR:
			for x in range(120,410,36):
				arrow(Vector2(x,44),-PI/2 if switched else PI/2,CYAN)
			if not switched:
				ring(Vector2(366,179),24,Color(RED,0.7))

func world_view() -> Transform2D:
	var center = flight_area.get_center()
	return Transform2D(0,Vector2.ONE*GAME_SCALE,0,center*(1.0-GAME_SCALE))

# Draw text at HUD resolution so thin strokes survive the gameplay zoom.
func world_label(value:String,point:Vector2,tint:Color):
	var at = (world_view()*point).round()
	draw_set_transform(Vector2.ZERO)
	var width = value.length()*6
	box(at.x-width/2-2,at.y-2,width+4,11,Color(INK,0.86))
	label(value,at.x,at.y,tint,true)
	draw_set_transform_matrix(world_view())

func world_transform(offset:Vector2,angle:float=0,stretch:Vector2=Vector2.ONE):
	draw_set_transform_matrix(world_view()*Transform2D(angle,stretch,0,offset))

func _draw():
	if background == null:
		return
	draw_rect(Rect2(-margin,get_viewport_rect().size),INK)
	draw_set_transform(Vector2.ZERO)
	if phase=="map":
		draw_map()
		return
	world_transform(Vector2.ZERO)
	draw_texture_rect(background,flight_area,false)
	for i in int(flight_area.size.x/9.6):
		var p = flight_area.position+Vector2((i*137)%int(flight_area.size.x),(i*73)%int(flight_area.size.y))
		var c = Color(WHITE,0.55+0.43*sin(clock_time*2+i))
		box(p.x-1,p.y,3,1,c)
		box(p.x,p.y-1,1,3,c)
	for w in wells:
		hole(w)
	for center in boulders:
		sprite(ROCK,center,4)
	if level in [TRICK,MIRROR]:
		for point in [RIFT_IN,RIFT_OUT]:
			glow(point,26,Color.MAGENTA)
			draw_circle(point,16,INK)
			for j in 60:
				var a = j*TAU/60+clock_time*2
				var pixel = point+Vector2(cos(a)*13,sin(a)*17)
				box(pixel.x,pixel.y,2,2,WHITE if j%10<3 else Color.MAGENTA)
			arrow(point,0 if point==RIFT_IN else PI,WHITE)
	draw_space_hazards()
	vortex(exit_point)
	for data in MAPS[level][3]:
		draw_rock(data)
	if portal_age>=0:
		var scale_factor = clampf(minf(portal_age/0.22,(OPEN_TIME+CLOSE_TIME-portal_age)/CLOSE_TIME),0,1)
		var col = RED if not hunting and int(portal_age*12)%2 else Color.GREEN
		glow(portal_pos,22*scale_factor,col)
		for i in 60:
			var v = portal_pos+Vector2(cos(i*0.105)*8,sin(i*0.105)*16)*scale_factor
			box(v.x,v.y,2,2,col)
	if phase in ["idle","flight"]:
		for bolt in lasers:
			var tail = bolt.tip-bolt.direction*BOLT_LENGTH
			draw_line(tail,bolt.tip,CYAN,3)
			draw_line(tail,bolt.tip,WHITE,1)
	if hunting:
		var rows = BUG.duplicate()
		if int(elapsed*5)%2:
			rows[7] = ".gg.....gg."
		sprite(rows,hunter,2)
	for part in particles:
		box(part[0].x,part[0].y,2,2,part[3])
	if phase in ["idle","flight"]:
		spaceship()
	if popup_time>0:
		label(popup,clampf(popup_at.x,68,412),clampf(popup_at.y-36+popup_time*15,39,228),GOLD,true)
	if phase=="clear":
		rating(224,134,stars[level])
	draw_set_transform(Vector2.ZERO)
	for y in range(int(-margin.y),int(get_viewport_rect().size.y-margin.y),2):
		box(-margin.x,y,get_viewport_rect().size.x,1,Color(0,0,0,0.055))
	if phase=="victory":
		draw_rect(Rect2(-margin,get_viewport_rect().size),Color(INK,0.89))
		label("MISSION COMPLETE",240,69,GOLD,true,2,true)
		label("%d / %d STARS"%[stars.reduce(func(a,b):return a+b),MAPS.size()*3],240,110,CYAN,true)
		label("%d ATTEMPTS    %d RETRIES"%[attempts,retries],240,139,WHITE,true)
		button(186,179,108,24,"SECTOR MAP",GOLD)
	else:
		hud()
