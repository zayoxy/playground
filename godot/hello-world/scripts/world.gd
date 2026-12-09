# Here the class "World" is already instantiated once, do NOT make an Autoload as it will duplicates the scripts...
class_name World extends StaticBody3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("World initialized")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
