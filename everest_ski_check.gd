extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var game = (load("res://world.tscn") as PackedScene).instantiate()
	game.save_path = "res://everest_ski_check.cfg"
	root.add_child(game)
	await physics_frame
	game.set_physics_process(false)
	game._start_or_resume()
	game.player.position = game._ground(934.0, game._ski_offset(934.0)) + Vector3.UP * 1.1
	game.player.velocity = Vector3.ZERO
	for i in range(20):
		await physics_frame
		game._walk_step(1.0 / 60.0, Vector3.ZERO, 0.0, 0.0)
	game._set_skis(true)
	var lowest := 940.0
	var latest_jump := 0.0
	var jumps := 0
	for i in range(7400):
		await physics_frame
		var distance: float = -game.player.position.z
		lowest = minf(lowest, distance)
		if distance < 21.5:
			print("Skied from summit approach to Base Camp finish. Jump count: ", jumps, " finish at ", distance)
			quit(0)
			return
		if i % 1600 == 0:
			print("Descent position: ", distance, " speed: ", game.ski_velocity.length())
		var ahead := maxf(distance - clampf(game.ski_velocity.length() * 0.42, 3.0, 7.0), 14.0)
		var target: Vector3 = game._ground(ahead, game._ski_offset(ahead))
		var direction: Vector3 = target - game.player.position
		direction.y = 0.0
		if game.player.is_on_floor() and game.ski_velocity.length() >= 5.0 and i - latest_jump > 72.0:
			for lip in game.SKI_JUMPS:
				if absf(distance - float(lip)) < 1.9:
					game.jump_buffer = 0.15
					latest_jump = i
					jumps += 1
					break
		game._ski_step(1.0 / 60.0, direction.normalized(), false, 0.35)
		game.jump_buffer = maxf(0.0, game.jump_buffer - 1.0 / 60)
		if game.slip_time > 0.0:
			game.slip_time = maxf(0.0, game.slip_time - 1.0 / 60)
	print("Descent did not finish. Lowest distance ", lowest, " position ", game.player.position, " speed ", game.ski_velocity)
	quit(1)

