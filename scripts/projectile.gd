extends Area2D

#How far away the projectile orbits
@export var orbit_radius: float = 180.0
#How fast the projectile orbits
@export var orbit_speed: float = 2.0
# How fast the projectile moves
@export var move_speed: float = 500.0
#Determines where the projectile starts orbiting. Edited in the inspector
@export var start_angle: float = 0.0
#So it won't go on forever (unimplemented)
@export var lifetime: float = 5.0

#Expects a Node2D object. To be used for its parent enemy
var _enemy: Node2D
#Angle of launch
var _angle: float
var _active: bool = false
#A 2D vector for launch direction
var _direction: Vector2 = Vector2.ZERO

# Its parent is the red enemy, and the start angle is for the position it starts rotating around the enemy. If it enters a body, calls _on_body entered
func _ready() -> void:
	_enemy = get_parent() as Node2D
	_angle = start_angle
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	# When the projectile is active, shoots at the direction of the player
	if _active:
		position += _direction * move_speed * delta
	else:
		# If the enemy exists (just to be safe), rotate around it at an offset
		if _enemy:
			_angle += orbit_speed * delta
			var offset = Vector2(cos(_angle), sin(_angle)) * orbit_radius
			global_position = _enemy.global_position + offset

func shoot_at(target: Node2D) -> void:
	if target:
		#gets the direction of the target player
		_direction = (target.global_position - global_position).normalized()
		_active = true
		
func _on_body_entered(body: Node) -> void:
	#Only damages and deletes itself upon being in contact with the player and launching
	if body.is_in_group("Player") && _active == true:
		body.take_damage(1)
		queue_free()
