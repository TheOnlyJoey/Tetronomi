extends MeshInstance

export(int, "Rotate", "Move", "Scale") var Primary
export(int, "Rotate", "Move", "Scale") var Secondary
var speed = 1
var modspeed = 1
var maintween
# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	maintween = create_tween().set_loops()
	maintween.tween_property(self, "rotation", Vector3(0,0,1), 1).as_relative()
	
func action():
	modspeed += 1.5
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if (modspeed > 1):
		modspeed -= delta
		maintween.set_speed_scale(modspeed)
	
	if Input.is_action_just_released("hard_drop"):
		action()
	#print(delta)
	#var current_rot = Quat(transform.basis)
	#var target_rot = Quat(Vector3(0,0,1), (rotation_degrees.z+1)*delta)
	#var smoothrot = current_rot.slerp(target_rot, 0.5)
	#transform.basis = Basis(smoothrot)
