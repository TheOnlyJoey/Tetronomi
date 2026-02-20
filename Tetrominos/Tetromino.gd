extends Spatial

const NB_MINOES = 4
const CLOCKWISE = -1
const COUNTERCLOCKWISE = 1
const DROP_MOVEMENT = Vector3(0, -1, 0)

#export(enum) enum TYPE {}
export(int, "I", "J", "L","O","S","T","Z") var TYPE
#export Type = null

var super_rotation_system = [
	{
		COUNTERCLOCKWISE: [
			Vector3(0, 0, 0),
			Vector3(1, 0, 0),
			Vector3(1, 1, 0),
			Vector3(0, -2, 0),
			Vector3(1, -2, 0)
		],
		CLOCKWISE: [
			Vector3(0, 0, 0),
			Vector3(-1, 0, 0),
			Vector3(-1, 1, 0),
			Vector3(0, -2, 0),
			Vector3(-1, -2, 0)
		],
	},
	{
		COUNTERCLOCKWISE: [
			Vector3(0, 0, 0),
			Vector3(1, 0, 0),
			Vector3(1, -1, 0),
			Vector3(0, 2, 0),
			Vector3(1, 2, 0)
		],
		CLOCKWISE: [
			Vector3(0, 0, 0),
			Vector3(1, 0, 0),
			Vector3(1, -1, 0),
			Vector3(0, 2, 0),
			Vector3(1, 2, 0)
		],
	},
	{
		COUNTERCLOCKWISE: [
			Vector3(0, 0, 0),
			Vector3(-1, 0, 0),
			Vector3(-1, 1, 0),
			Vector3(0, -2, 0),
			Vector3(-1, -2, 0)
		],
		CLOCKWISE: [
			Vector3(0, 0, 0),
			Vector3(1, 0, 0),
			Vector3(1, 1, 0),
			Vector3(0, -2, 0),
			Vector3(1, -2, 0)
		],
	},
	{
		COUNTERCLOCKWISE: [
			Vector3(0, 0, 0),
			Vector3(-1, 0, 0),
			Vector3(-1, -1, 0),
			Vector3(0, 2, 0),
			Vector3(-1, 2, 0)
		],
		CLOCKWISE: [
			Vector3(0, 0, 0),
			Vector3(-1, 0, 0),
			Vector3(-1, -1, 0),
			Vector3(0, -2, 0),
			Vector3(-1, 2, 0)
		]
	}
]

#Tetromino Colors
#Line: Cyan: 
var ColI = Color8(0, 240, 240)
#J Block: Blue: 
var ColJ = Color8(0, 0, 240)
#L Block: Orange: 
var ColL = Color8(221, 164, 34)
#O Block: Yellow: 
var ColO = Color8(241, 239, 47)
#var ColO = Color(0.98,0.97,0.1)
#S Block: Green: 
var ColS = Color8(138, 234, 40)
#T Block: Purple: 
var ColT = Color8(136, 44, 237)
#Z ColZ: Red: 
var ColZ = Color8(207, 54, 22)

func set_color():
	var m = minoes[0].get_child(0).mesh.surface_get_material(0).duplicate() 
	match(TYPE):
		0:
			m.albedo_color = ColI
			m.emission = ColI
		1:
			m.albedo_color = ColJ
			m.emission = ColJ
		2:
			m.albedo_color = ColL
			m.emission = ColL
		3:
			m.albedo_color = ColO
			m.emission = ColO
		4:
			m.albedo_color = ColS
			m.emission = ColS
		5:
			m.albedo_color = ColT
			m.emission = ColT
		6:
			m.albedo_color = ColZ
			m.emission = ColZ
	
	for mino in minoes:
		mino.get_child(0).set_material_override(m)
	for gh in ghost.get_children():
		gh.get_child(0).set_material_override(m)
	
var minoes = []
var orientation = 0
var rotation_point_5_used = false
var rotated_last = false
var grid_map
var lock_delay
var ghost

func _ready():
	for i in range(NB_MINOES):
		minoes.append(get_node("Mino"+str(i)))
	grid_map = get_node("../Matrix/GridMap")
	lock_delay = get_node("../LockDelay")
	ghost = get_node("../Ghost")
	print(name)
	set_color()
	
func set_translations(translations):
	for i in range(NB_MINOES):
		minoes[i].translation = to_local(translations[i])
	
func get_translations():
	var translations = []
	for mino in minoes:
		translations.append(to_global(mino.translation))
	return translations

func move(movement):
	if grid_map.possible_positions(get_translations(), movement):
		translate(movement)
		unlocking()
		rotated_last = false
		move_ghost()
		return true
	else:
		if movement == DROP_MOVEMENT:
			locking()
		return false
	
func turn(direction):
	var translations = get_translations()
	var rotated_translations = [translations[0]]
	var center = translations[0]
	for i in range(1, NB_MINOES):
		var rt = translations[i] - center
		rt = Vector3(-1*direction*rt.y, direction*rt.x, 0)
		rt += center
		rotated_translations.append(rt)
	var movements = super_rotation_system[orientation][direction]
	for i in range(movements.size()):
		if grid_map.possible_positions(rotated_translations, movements[i]):
			orientation = (orientation - direction) % NB_MINOES
			set_translations(rotated_translations)
			translate(movements[i])
			unlocking()
			rotated_last = true
			if i == 4:
				rotation_point_5_used = true
			move_ghost()
			return true
	return false
	
func move_ghost():
	ghost.set_translations(get_translations())
	while grid_map.possible_positions(ghost.get_translations(), DROP_MOVEMENT):
		ghost.translate(DROP_MOVEMENT)
	
func t_spin():
	return ""
	
func locking():
	if lock_delay.is_stopped():
		lock_delay.start()
	for mino in minoes:
		mino.get_node("LockingMesh").visible = true

func unlocking():
	if not lock_delay.is_stopped():
		lock_delay.start()
