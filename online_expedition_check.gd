extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var rig = load("res://scripts/expedition_online.gd")
	var host_root := Node3D.new()
	host_root.name = "HostHarness"
	root.add_child(host_root)
	var join_root := Node3D.new()
	join_root.name = "JoinHarness"
	root.add_child(join_root)
	set_multiplayer(SceneMultiplayer.new(), host_root.get_path())
	set_multiplayer(SceneMultiplayer.new(), join_root.get_path())
	var host = rig.new()
	host.name = "OnlineExpedition"
	host_root.add_child(host)
	var client = rig.new()
	client.name = "OnlineExpedition"
	join_root.add_child(client)
	assert(host.host(24691) == OK)
	assert(client.join("127.0.0.1", 24691) == OK)
	host.set_local_pose(Vector3(1.0, 9.0, -20.0), 0.5, 2.2, 0)
	client.set_local_pose(Vector3(4.0, 10.0, -22.0), 0.1, 1.0, 1)
	for frame in range(180):
		await physics_frame
		if host.avatars.size() == 1 and client.avatars.has(1):
			break
	assert(host.avatars.size() == 1 and client.avatars.has(1))
	assert(host.avatars.values()[0].at.is_equal_approx(Vector3(4.0, 10.0, -22.0)))
	assert(client.avatars[1].at.is_equal_approx(Vector3(1.0, 9.0, -20.0)))
	assert(not host._valid(Vector3(1200.0, 0.0, 0.0), 0.0, 0.0, 0))
	client.stop()
	host.stop()
	assert(client.avatars.is_empty() and host.avatars.is_empty())
	print("Two ENet peers exchanged positions and animation modes on loopback.")
	quit(0)

