extends Area2D

var offset = 12.0
var unsheathed = false

func sheath():
	if not multiplayer.is_server():
		return

	if unsheathed:
		scale = Vector2(0.5, 0.5)
		unsheathed = false
		$PopUpTimer.stop()
		$PopDownTimer.stop()
		$HoldTimer.stop()
		$ShrinkTimer.stop()

func unsheath():
	if not multiplayer.is_server():
		return

	if not unsheathed:
		scale = Vector2(0.5, 0.5)
		unsheathed = true
		$PopUpTimer.stop()
		$PopDownTimer.stop()
		$HoldTimer.stop()
		$ShrinkTimer.stop()

		$PopUpTimer.start()

func _physics_process(delta):
	if not multiplayer.is_server():
		return

	if not unsheathed:
		return

	if not $PopUpTimer.is_stopped():                                                                                                                       
		scale += (delta / $PopUpTimer.wait_time) * (0.85 * Vector2.ONE)                                                                                      
	if not $PopDownTimer.is_stopped():                                                                                                                     
		scale -= (delta / $PopDownTimer.wait_time) * (0.35 * Vector2.ONE)                                                                                    
	if not $HoldTimer.is_stopped():                                                                                                                        
		scale -= (delta / $HoldTimer.wait_time) * (0.2 * Vector2.ONE)                                                                                        
	if not $ShrinkTimer.is_stopped():                                                                                                                      
		scale -= (delta / $ShrinkTimer.wait_time) * (0.8 * Vector2.ONE)                                                                                      

func _process(delta):
	offset -= 10.0 * delta
	if offset <= 2.0:
		offset = 12.0

	queue_redraw()

func _draw():
	var tri = PackedVector2Array([Vector2(-8, -10), Vector2(12, 0), Vector2(-8, 10)])
	var clip = PackedVector2Array([Vector2(-8, -10), Vector2(6, 0), Vector2(-8, 10)])
	var slice = Geometry2D.clip_polygons(tri, clip)

	for p in slice:
		draw_colored_polygon(p, Color("29adff"))

		var wind_tri = PackedVector2Array([Vector2(-16 + offset, -14), Vector2(0 + offset, 0), Vector2(-16 + offset, 14)])
		var wind_clip = PackedVector2Array([Vector2(-16 + offset, -14), Vector2(-4 + offset, 0), Vector2(-16 + offset, 14)])
		var wind_slice = Geometry2D.clip_polygons(wind_tri, wind_clip)
		
		for q in wind_slice:
			var wind_slice_slice = Geometry2D.intersect_polygons(q, p)
			for r in wind_slice_slice:
				if Geometry2D.triangulate_polygon(r).is_empty():
					continue
				draw_colored_polygon(r, Color("fff1e8"))

func _on_pop_up_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	$PopDownTimer.start()

func _on_pop_down_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	$HoldTimer.start()

func _on_hold_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	$ShrinkTimer.start()

func _on_shrink_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	scale = Vector2.ZERO
