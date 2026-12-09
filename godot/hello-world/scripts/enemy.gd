class_name Enemy extends Area3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Enemy initialized")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		print("Body is player, emit death")
		Signals.player_death.emit()
