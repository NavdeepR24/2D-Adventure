extends ParallaxLayer

const clouds_speed = -3

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.motion_offset.x += clouds_speed * delta
