extends CharacterBody2D

@export var bob_height: float = 5.0
@export var bob_speed: float = 2.0
@export var player: NodePath
@export var delay_between_shots: float = 3.0
@export var health = 3

var _time: float = 0.0
var _projectiles: Array = []
var _launching: bool = false
var _player_in_range: bool = false 

func _ready() -> void:
	# Detects any children projectiles that have a shoot_at method and adds to the array of their projectiles
	for child in get_children():
		if child.has_method("shoot_at"):
			_projectiles.append(child)

	# Calls _on_frame_changed when the frame changes
	$AnimatedSprite2D.frame_changed.connect(_on_frame_changed)

	# Calls _on_body_entered and _on_body_exited when a body enters or exits the detection area respectively
	$DetectionArea.body_entered.connect(_on_body_entered)
	$DetectionArea.body_exited.connect(_on_body_exited)

	# Start idle animation
	$AnimatedSprite2D.play("default")

func _process(delta: float) -> void:
	# Bobbing motion
	_time += delta * bob_speed
	position.y += sin(_time) * (bob_height * delta)
	
	if _player_in_range and not _launching and $AnimatedSprite2D.animation == "default":
		attack()

# Plays the attack animation when attacking
func attack():
	$AnimatedSprite2D.play("attack")

# When the attack animation is on the second frame, launch the projectile
func _on_frame_changed() -> void:
	if $AnimatedSprite2D.animation == "attack" and $AnimatedSprite2D.frame == 2:
		if not _launching:
			_launching = true
			_launch_projectiles()

func _launch_projectiles() -> void:
	var player_node = get_node_or_null(player)
	if not player_node:
		return
	
	# Sequentially shoot each projectile by creating a timer
	for i in range(_projectiles.size()):
		var p = _projectiles[i]
		if p and is_instance_valid(p):
			# Calls the shoot_at function of the projectile
			p.shoot_at(player_node)
			$AnimatedSprite2D.play("default")  # back to idle while waiting
			await get_tree().create_timer(3.0).timeout
			if _player_in_range:
				$AnimatedSprite2D.play("attack")
	
	# Reset for next cycle
	_launching = false
	$AnimatedSprite2D.play("default")

# If a node in a player group is in range of attack, then declare that the player is in range then attack
func _on_body_entered(body: Node) -> void:
	if body.is_in_group("Player"):
		_player_in_range = true
		$AnimatedSprite2D.play("attack")

# If the player leaves, stop attacking
func _on_body_exited(body: Node) -> void:
	if body.is_in_group("Player"):
		_player_in_range = false
		$AnimatedSprite2D.play("default")
		
# How the enemy takes damage from the player
func take_damage(amount: int) -> void:
	health -= amount
	print("Enemy HP:", health)
	if health <= 0:
		die()

# Deletes enemy when dead
func die() -> void:
	print("Enemy died")
	queue_free()
	
func attack_cooldown() -> void:
	$AnimatedSprite2D.play("default")
