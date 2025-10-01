extends CharacterBody2D

@export var health: int = 1
@export var speed: float = 500
@export var gravity: float = 2000
@export var jump_force: float = 800

var alive = true;

var jumps_available: int = 2
var MAX_JUMPS: int = 2

func _ready() -> void:
	$AnimatedSprite2D.play("default")

func _physics_process(delta):
	# If in the air, fall down (with maximum fall velocity)
	if !is_on_floor():
		velocity.y += gravity * delta
		if velocity.y > 1200:
			velocity.y = 1200
	
	# Jump
	if Input.is_action_just_pressed("ui_up") && jumps_available > 1 && alive == true:
		velocity.y = -jump_force
		jumps_available -= 1
	
	# Resets double jump count
	if is_on_floor():
		jumps_available = MAX_JUMPS
	
	# Moves left and right using move_and_slide()
	var xdirect = Input.get_axis("ui_left", "ui_right")
	if (alive == true):
		velocity.x = speed * xdirect
		move_and_slide()

	if Input.is_action_just_pressed("attack") && alive == true:
		perform_attack()

# Called when an event where the player would take damage would happen
func take_damage(amount: int) -> void:
	health -= amount
	print("Player HP:", health)
	if health <= 0:
		die()

# Death (For the future: play death animation, disable input, remove from player group(?))
func die() -> void:
	$AnimatedSprite2D.play("death")
	alive = false
	print("Player died!")

# Attacking
func perform_attack() -> void:
	$AnimatedSprite2D.play("parry")
	print("Swing!")
	$Swing.play()
	for body in $SwingRange.get_overlapping_bodies():
		if body.is_in_group("Enemy"):
			if body.has_method("take_damage"):
				body.take_damage(1)
	await get_tree().create_timer(0.3).timeout
	$AnimatedSprite2D.play("default")
