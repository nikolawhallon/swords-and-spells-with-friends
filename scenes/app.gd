extends Node

const MAX_HEROES = 4

var rng = RandomNumberGenerator.new()

var matches = {}

enum State {
	DEFAULT,
	HOST_PRESSED,
	CONNECT_PRESSED,
	WAITING,
	PLAYING
}

var state = State.DEFAULT
var quick_text_input = null
var stacked_menu = null

func get_arena_for_peer(peer_id):
	for match_id in matches:
		for peer in matches[match_id]["peers"]:
			if peer["peer_id"] == peer_id:
				return get_arena_by_match_id(match_id)
	return null

func get_arena_by_match_id(match_id):
	for arena in $Matches.get_children():
		if arena.match_id == match_id:
			return arena
	return null

func get_peer_ids_for_match(match_id):
	var peer_ids = []
	if !matches.has(match_id):
		return peer_ids

	for peer in matches[match_id]["peers"]:
		peer_ids.append(peer["peer_id"])

	return peer_ids

# every peer in a match holds at least one hero slot, even before their first hero spawns
func get_used_hero_slots(match_id):
	var arena = get_arena_by_match_id(match_id)
	var used = 0
	for peer_id in get_peer_ids_for_match(match_id):
		used += max(1, arena.get_heroes_for_peer(peer_id).size())
	return used

func reset_multiplayer_peer():
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()

func _ready():
	rng.randomize()

	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

	print(DisplayServer.get_name())

	if DisplayServer.get_name() == "headless":
		var port = 8000
		for arg in OS.get_cmdline_args():
			if arg.begins_with("--port="):
				port = int(arg.split("=")[1])

		if host_game(port):
			state = State.WAITING

	add_stacked_menu()

	if OS.has_feature("web"):
		request_wake_lock()

# TODO/NOTE: this actually doesn't work on itch.io because they forbid wake lock requests
func request_wake_lock():
	JavaScriptBridge.eval("""
		window.wakeLockSentinel = null;
		async function lockScreen() {
			if (!('wakeLock' in navigator) || document.visibilityState !== 'visible') {
				return;
			}
			// already holding one
			if (window.wakeLockSentinel !== null && !window.wakeLockSentinel.released) {
				return;
			}
			try {
				window.wakeLockSentinel = await navigator.wakeLock.request('screen');
			} catch (err) {
				console.warn('Wake Lock error:', err.name, err.message);
			}
		}
		lockScreen();

		// the browser drops the lock when the tab is hidden, so take it again on return
		document.addEventListener('visibilitychange', lockScreen);
		// some browsers want an interaction first, so retry on clicks and keys too
		window.addEventListener('pointerdown', lockScreen);
		window.addEventListener('keydown', lockScreen);
	""")

func add_stacked_menu():
	stacked_menu = load("res://scenes/menus/stacked_menu.tscn").instantiate()
	stacked_menu.action.connect(_on_stacked_menu_action)
	add_child(stacked_menu, true)
	stacked_menu.init(-1, -1)
	stacked_menu.push_menu(load("res://scenes/menus/main_menu.tscn"), null)

func remove_stacked_menu():
	stacked_menu.queue_free()
	stacked_menu = null

func _on_stacked_menu_action(action):
	if action[0] == "QUEUE":
		if queue_game():
			state = State.WAITING
			$LobbyUI/InfoMarginContainer/Label.text = "WAITING FOR OPPONENT"
			remove_stacked_menu()
		else:
			$LobbyUI/InfoMarginContainer/Label.text = "FAILED TO QUEUE"
			reset_multiplayer_peer()
			state = State.DEFAULT
	elif action[0] == "SOLO":
		state = State.PLAYING

		var peers = [
			{"peer_id": 1, "ready": false}
		]

		var match_id = rng.randi()
		var random_seed = rng.randi()

		matches[match_id] = {
			"state": "pending",
			"peers": peers,
			"seed": random_seed,
		}

		announce_boot_arena(match_id)
		remove_stacked_menu()

func _on_peer_connected(peer_id: int) -> void:
	print("Peer connected: ", peer_id)

	if not multiplayer.is_server():
		return

	if DisplayServer.get_name() != "headless":
		if matches.size() != 1:
			multiplayer.multiplayer_peer.disconnect_peer(peer_id)
			return
		var used_hero_slots = get_used_hero_slots(matches.keys()[0])
		if used_hero_slots > MAX_HEROES:
			# should be impossible - every spawn and join checks the slot count first
			print("ERROR - match has %d Heroes, while MAX_HEROES is %d" % [used_hero_slots, MAX_HEROES])
		if used_hero_slots >= MAX_HEROES:
			multiplayer.multiplayer_peer.disconnect_peer(peer_id)
			return

	enter_match(peer_id)

func _on_peer_disconnected(peer_id: int) -> void:
	print("Peer disconnected with peer id: ", peer_id)

	if not multiplayer.is_server():
		return

	remove_peer_from_match(peer_id)

func _on_connected_to_server() -> void:
	print("Connected to server")

func _on_connection_failed() -> void:
	print("Connection failed")
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		$LobbyUI/InfoMarginContainer/Label.text = "FAILED TO CONNECT"
	elif multiplayer.multiplayer_peer is WebSocketMultiplayerPeer:
		$LobbyUI/InfoMarginContainer/Label.text = "FAILED TO QUEUE"
	else:
		print("ERROR - this code path should be impossible")

	reset_multiplayer_peer()
	state = State.DEFAULT

func _on_server_disconnected() -> void:
	print("Server disconnected")

	for arena in $Matches.get_children():
		arena.queue_free()

	$LobbyUI.visible = true
	reset_multiplayer_peer()
	state = State.DEFAULT

func _on_host_text_submitted(text):
	if host_game(int(text)):
		# hosting drops the host straight into a match (announce_boot_arena sets PLAYING)
		if quick_text_input != null:
			quick_text_input.queue_free()
	else:
		$LobbyUI/InfoMarginContainer/Label.text = "FAILED TO HOST"

func _on_connect_text_submitted(text):
	if len(text.split(":")) != 2:
		$LobbyUI/InfoMarginContainer/Label.text = "FAILED TO CONNECT"
		return

	if connect_game(text.split(":")[0], int(text.split(":")[1])):
		if quick_text_input != null:
			quick_text_input.queue_free()
		state = State.WAITING
		$LobbyUI/InfoMarginContainer/Label.text = "WAITING FOR OPPONENT"
	else:
		$LobbyUI/InfoMarginContainer/Label.text = "FAILED TO CONNECT"

func host_game(port):
	var peer = null
	var result = null

	if DisplayServer.get_name() == "headless":
		peer = WebSocketMultiplayerPeer.new()
		result = peer.create_server(port)
	else:
		peer = ENetMultiplayerPeer.new()
		# the host takes one slot, and a listen server only ever runs one match
		# note that the game can fill up with Heroes at less than MAX_HEROES - 1
		# connected peers, so this is an upper limit, and the server must reject
		# more connections if/when it has filled up on Heroes
		result = peer.create_server(port, MAX_HEROES - 1)

	if result != OK:
		print("Failed to host: ", result)
		reset_multiplayer_peer()
		return false

	multiplayer.multiplayer_peer = peer
	print("Hosting on port: ", port)

	# a dedicated server isn't a player, so it never takes a slot in a match
	if DisplayServer.get_name() != "headless":
		enter_match(1)

	return true

func connect_game(ip, port):
	var peer = ENetMultiplayerPeer.new()
	var result = peer.create_client(ip, port)
	if result != OK:
		print("Failed to connect: ", result)
		return false

	multiplayer.multiplayer_peer = peer
	print("Connected to: ", ip, ":", port)

	return true

func queue_game():
	var peer = WebSocketMultiplayerPeer.new()

	var server_url = "wss://swordsandspellswithfriends.vacuumbrewstudios.com"
	if OS.is_debug_build():
		server_url = "wss://swordsandspellswithfriends.staging.vacuumbrewstudios.com"

	var result = peer.create_client(server_url)
	if result != OK:
		print("Failed to connect: ", result)
		return false

	multiplayer.multiplayer_peer = peer
	print("Connected to: ", server_url)

	return true

func enter_match(peer_id):
	assert(multiplayer.is_server())

	if get_arena_for_peer(peer_id) != null:
		return

	# join the first match that still has room
	for match_id in matches:
		var peers = matches[match_id]["peers"]
		if get_used_hero_slots(match_id) < MAX_HEROES:
			peers.append({"peer_id": peer_id, "ready": false})
			# the server already has this arena, only the joining peer needs to boot it
			if peer_id == 1:
				announce_boot_arena(match_id)
			else:
				announce_boot_arena.rpc_id(peer_id, match_id)
			return

	# every match is full (or there are none yet), so start a new one
	var match_id = rng.randi()
	# ensure no match_id collisions
	while matches.has(match_id):
		match_id = rng.randi()
	var random_seed = rng.randi()

	matches[match_id] = {
		"state": "pending",
		"peers": [{"peer_id": peer_id, "ready": false}],
		"seed": random_seed,
	}

	# the server always needs its own copy of the arena
	announce_boot_arena(match_id)
	if peer_id != 1:
		announce_boot_arena.rpc_id(peer_id, match_id)

@rpc("authority", "reliable")
func announce_boot_arena(match_id):
	$LobbyUI/InfoMarginContainer/Label.text = ""
	$LobbyUI.visible = false

	# the headless server stays WAITING so it keeps hosting matches
	if DisplayServer.get_name() != "headless":
		state = State.PLAYING

	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.match_id = match_id
	# NOTE: this is key - consistent Arena naming will allow me
	# to use node paths to sync across the network
	arena.name = "Arena_%d" % match_id
	$Matches.add_child(arena, true)
	arena.exit_requested.connect(_on_arena_exit_requested.bind(arena))
	arena.door_entered.connect(_on_arena_door_entered.bind(arena))
	arena.all_heroes_killed.connect(_on_arena_all_heroes_killed.bind(arena))

	if multiplayer.is_server():
		mark_match_ready_for_peer(multiplayer.get_unique_id(), match_id)
	else:
		request_mark_match_ready.rpc_id(1, match_id)

@rpc("any_peer", "reliable")
func request_mark_match_ready(match_id):
	if not multiplayer.is_server():
		return

	var peer_id = multiplayer.get_remote_sender_id()
	if not get_peer_ids_for_match(match_id).has(peer_id):
		return

	mark_match_ready_for_peer(peer_id, match_id)

func mark_match_ready_for_peer(peer_id, match_id):
	assert(multiplayer.is_server())
	if not matches.has(match_id):
		print("WARN - matches does not have this match_id: ", match_id)
		return

	var peers = matches[match_id]["peers"]

	for peer in peers:
		if peer["peer_id"] == peer_id:
			# already ready - ignore duplicate requests so nobody gets started twice
			if peer["ready"]:
				return
			peer["ready"] = true
			break

	var random_seed = matches[match_id]["seed"]
	var arena = get_arena_by_match_id(match_id)
	var level = Levels.campaign_levels[(arena.campaign_level_number - 1) % Levels.campaign_levels.size()]

	# a late joiner - the match is already running, so just start it for them
	if matches[match_id]["state"] == "playing":
		if peer_id != 1 and multiplayer.get_peers().has(peer_id):
			arena.announce_start_game.rpc_id(peer_id, random_seed, level, peers, arena.broken_tiles)
			arena.announce_update_score.rpc_id(peer_id, arena.score)
			arena.announce_update_level.rpc_id(peer_id, arena.campaign_level_number)
		return

	for peer in peers:
		if not peer["ready"]:
			return

	matches[match_id]["state"] = "playing"

	var peer_ids = []
	for peer in peers:
		if not peer_ids.has(peer["peer_id"]):
			peer_ids.append(peer["peer_id"])

	for id in peer_ids:
		if id == 1:
			continue
		arena.announce_start_game.rpc_id(id, random_seed, level, peers, Array([], TYPE_VECTOR2I, &"", null))

	arena.announce_start_game(random_seed, level, peers, Array([], TYPE_VECTOR2I, &"", null))

func _on_arena_exit_requested(arena):
	if multiplayer.is_server():
		remove_peer_from_match(multiplayer.get_unique_id())
	else:
		request_leave_match.rpc_id(1, arena.match_id)
	add_stacked_menu()

func _on_arena_door_entered(arena):
	if not multiplayer.is_server():
		return

	# late joiners get this seed and level in mark_match_ready_for_peer
	# so they can generate the current level
	var random_seed = rng.randi()
	var level = Levels.campaign_levels[(arena.campaign_level_number - 1) % Levels.campaign_levels.size()]
	matches[arena.match_id].seed = random_seed
	var peers = matches[arena.match_id].peers

	for peer_id in get_peer_ids_for_match(arena.match_id):
		if peer_id == 1:
			continue
		arena.announce_start_game.rpc_id(peer_id, random_seed, level, peers, Array([], TYPE_VECTOR2I, &"", null))

	arena.announce_start_game(random_seed, level, peers, Array([], TYPE_VECTOR2I, &"", null))

func _on_arena_all_heroes_killed(arena):
	if not multiplayer.is_server():
		return

	var random_seed = matches[arena.match_id].seed
	var level = Levels.campaign_levels[(arena.campaign_level_number - 1) % Levels.campaign_levels.size()]
	var peers = matches[arena.match_id].peers

	for peer_id in get_peer_ids_for_match(arena.match_id):
		if peer_id == 1:
			continue
		arena.announce_start_game.rpc_id(peer_id, random_seed, level, peers, Array([], TYPE_VECTOR2I, &"", null))

	arena.announce_start_game(random_seed, level, peers, Array([], TYPE_VECTOR2I, &"", null))

@rpc("any_peer", "reliable")
func request_leave_match(match_id):
	if not multiplayer.is_server():
		return

	var peer_id = multiplayer.get_remote_sender_id()
	if not get_peer_ids_for_match(match_id).has(peer_id):
		return

	remove_peer_from_match(peer_id)

# removes one peer from its match - the match keeps going for everyone else,
# and the server only frees the arena once nobody is left in it
func remove_peer_from_match(peer_id):
	assert(multiplayer.is_server())
	var arena = get_arena_for_peer(peer_id)
	if arena == null:
		return

	var match_id = arena.match_id

	# the host leaving its own listen server ends everything - announce_leave_match
	# resets the multiplayer peer, so the clients get server_disconnected
	# headless servers' peer ids are never added to matches and they only
	# tear down arenas after all peers have left them, so this only refers
	# to non-headless servers
	if peer_id == 1:
		announce_leave_match(match_id)
		return

	var peers = matches[match_id]["peers"]
	for i in peers.size():
		if peers[i]["peer_id"] == peer_id:
			peers.remove_at(i)
			break

	if multiplayer.get_peers().has(peer_id):
		announce_leave_match.rpc_id(peer_id, match_id)

	# the spawner despawns these for the remaining peers (heroes free their own swords)
	for hero in arena.get_heroes_for_peer(peer_id):
		hero.queue_free()

	var view = arena.get_view_for_peer(peer_id)
	if view != null:
		view.queue_free()

	if peers.is_empty():
		print("Freeing empty arena for match_id: ", match_id)
		matches.erase(match_id)
		arena.queue_free()
		return

	# the leaving peer's heroes are only queued for deletion, so they're still in the group until the end of the frame
	var remaining_heroes = NodeUtils.get_nodes_in_group_for_node(arena, "Hero").filter(func(hero): return not hero.is_queued_for_deletion())
	if not remaining_heroes.is_empty() and remaining_heroes.all(func(hero): return hero.health == 0):
		_on_arena_all_heroes_killed(arena)

@rpc("authority", "reliable")
func announce_leave_match(match_id):
	$LobbyUI.visible = true

	var arena = get_arena_by_match_id(match_id)
	if arena == null:
		print("ERROR - arena does not exist for match_id: ", match_id)
		return

	print("Freeing arena for peer id: ", multiplayer.get_unique_id())
	matches.erase(match_id)
	arena.queue_free()

	if DisplayServer.get_name() != "headless":
		state = State.DEFAULT
		reset_multiplayer_peer()
