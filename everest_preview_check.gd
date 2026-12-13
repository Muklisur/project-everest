extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var game = (load("res://world.tscn") as PackedScene).instantiate()
	game.save_path = "res://everest_preview_only.cfg"
	root.add_child(game)
	print("Game scene instantiated for rendering.")
	for frame in range(6):
		await process_frame
	RenderingServer.force_draw()
	var output := "C:/Users/test/.codex/visualizations/2026/12/07/01a25246-b9c6-7182-932f-237a06551f55/"
	assert(root.get_texture().get_image().save_png(output + "everest-title-preview.png") == OK)
	game._start_or_resume()
	await physics_frame
	game.set_physics_process(false)
	game.player.position = game._ground(77.0) + Vector3.UP * 0.95
	game.yaw = -0.15
	game.pitch = -0.21
	game.local_hour = 9.75
	game.weather_phase = 0
	game._update_daylight(4.0)
	game._update_exposure(0.016, 0.15)
	game._update_first_person(0.0, true)
	game.notice_time = 0.0
	game._update_hud(0.0)
	for frame in range(6):
		await process_frame
	RenderingServer.force_draw()
	assert(root.get_texture().get_image().save_png(output + "everest-terrain-preview.png") == OK)
	print("Rendered title and terrain previews.")
	quit()

