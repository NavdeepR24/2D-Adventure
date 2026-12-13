extends ParallaxLayer

const cloud_speed = 1.5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.motion_offset.x += cloud_speed * delta
