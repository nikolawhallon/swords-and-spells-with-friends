# the arena is a SubViewportContainer whose World SubViewport holds the whole match - every
# viewport has its own World2D, so each match gets its own physics space and matches on the same
# server never collide with each other (tiles, bodies and areas included, even ones added later)
extends SubViewportContainer

signal exit_requested
signal door_entered
signal all_heroes_killed

var match_id = null

enum State {
	VOID,
	STARTING,
	PLAYING,
	GAME_OVER
}

const SPAWN_RADIUS = 64.0
const SPAWN_ATTEMPTS = 100

var state = State.VOID
var campaign_level_number = 1:
	set(value):
		campaign_level_number = value
		if is_node_ready():
			$World/CanvasLayer/MarginContainer/VBoxContainer/LevelLabel.text = "LEVEL: %d" % campaign_level_number

var score = 0:
	set(value):
		score = value
		if is_node_ready():
			$World/CanvasLayer/MarginContainer/VBoxContainer/ScoreLabel.text = "SCORE: %d" % score

# TODO: make a tile destroying animation
@export var broken_tiles: Array[Vector2i] = []:
	set(value):
		broken_tiles = value
		for cell in broken_tiles:
			break_tile_at_cell(cell)

func break_tile_at_cell(cell):
	# this can occur if there is a late joiner
	if $World/Map.map_data.is_empty():
		return

	if cell.x < 1 or cell.x >= $World/Map.mapw - 1 or cell.y < 1 or cell.y >= $World/Map.maph - 1:
		return

	var pipe_tiles = [$World/Map.PIPE_LEFT, $World/Map.PIPE_RIGHT, $World/Map.PIPE_UP, $World/Map.PIPE_DOWN]
	var cells_to_break = []
	if $World/Map.map_data[cell.x][cell.y] == $World/Map.WALL:
		cells_to_break.append(cell)
		if $World/Map.map_data[cell.x - 1][cell.y] == $World/Map.PIPE_LEFT:
			cells_to_break.append(Vector2i(cell.x - 1, cell.y))
		if $World/Map.map_data[cell.x + 1][cell.y] == $World/Map.PIPE_RIGHT:
			cells_to_break.append(Vector2i(cell.x + 1, cell.y))
		if $World/Map.map_data[cell.x][cell.y - 1] == $World/Map.PIPE_UP:
			cells_to_break.append(Vector2i(cell.x, cell.y - 1))
		if $World/Map.map_data[cell.x][cell.y + 1] == $World/Map.PIPE_DOWN:
			cells_to_break.append(Vector2i(cell.x, cell.y + 1))
	elif pipe_tiles.has($World/Map.map_data[cell.x][cell.y]):
		cells_to_break.append(cell)

	for cell_to_break in cells_to_break:
		$World/Map.map_data[cell_to_break.x][cell_to_break.y] = $World/Map.GROUND
		$World/Map.decorate_all_possible_tiles()
		if $World/Map.map_data[cell_to_break.x][cell_to_break.y] == $World/Map.GROUND:
			$World/Map.set_cell(cell_to_break, $World/Map.TILE_SOURCE_ID, $World/Map.GROUND_ATLAS_COORDS)
		elif $World/Map.map_data[cell_to_break.x][cell_to_break.y] == $World/Map.DECORATION:
			$World/Map.set_cell(cell_to_break, $World/Map.TILE_SOURCE_ID, $World/Map.DECORATION_ATLAS_COORDS)

		if multiplayer.is_server():
			for pipe in NodeUtils.get_nodes_in_group_for_node(self, "Pipe"):
				if pipe.global_position == $World/Map.map_to_local(cell_to_break):
					pipe.queue_free()

var stacked_menu = null

func get_view_for_peer(peer_id):
	return $World/Replicated.get_node_or_null("View_%d" % peer_id)

func get_living_heroes():
	return NodeUtils.get_nodes_in_group_for_node(self, "Hero").filter(func(hero): return hero.health > 0)

func get_heroes_for_peer(peer_id):
	return NodeUtils.get_nodes_in_group_for_node(self, "Hero").filter(func(hero): return hero.peer_id == peer_id)

func get_heroes_to_center_on(peer_id):
	if peer_id != null:
		var heroes_for_peer = get_heroes_for_peer(peer_id).filter(func(hero): return hero.health > 0)
		if not heroes_for_peer.is_empty():
			return heroes_for_peer

	return get_living_heroes()

func get_hero_center_for_peer(peer_id):
	var heroes = get_heroes_to_center_on(peer_id)
	if heroes.is_empty():
		return null

	var hero_center = Vector2.ZERO
	for hero in heroes:
		hero_center += hero.global_position

	return hero_center / heroes.size()

# near the peer's Heroes (or everyone's, if the peer doesn't have any yet), anywhere if the arena is empty
func get_spawn_position_for_peer(peer_id):
	var view = get_view_for_peer(peer_id)
	if view != null:
		var inner = view.get_inner_rect()
		for i in SPAWN_ATTEMPTS:
			var pos = $World/Map.get_random_floor_position()
			if inner.has_point(pos):
				return pos

	var heroes = get_heroes_to_center_on(peer_id)
	if heroes.is_empty():
		return $World/Map.get_random_floor_position()

	if view == null:
		var center = get_hero_center_for_peer(peer_id)
		for i in SPAWN_ATTEMPTS:
			var pos = $World/Map.get_random_floor_position()
			if pos.distance_to(center) <= SPAWN_RADIUS:
				return pos

	# the area around the center is all walls - a hero is always standing on ground,
	# so spawn on top of one of the heroes the center was based on
	return heroes.pick_random().global_position

func get_random_floor_position_near(pos):
	var floor_tile_coords = get_random_floor_tile_coords_near(pos)
	if floor_tile_coords == null:
		return null
	return $World/Map.map_to_local(floor_tile_coords)

func get_random_floor_tile_coords_near(pos):
	if not multiplayer.is_server():
		return null

	var center_tile_coords = $World/Map.local_to_map(pos)
	var attempts = 50
	for i in attempts:
		var offset = Vector2i(randi_range(-4, 4), randi_range(-4, 4))
		var candidate_tile_coords = center_tile_coords + offset
		if candidate_tile_coords.x < 0 or candidate_tile_coords.x >= $World/Map.mapw:
			continue
		if candidate_tile_coords.y < 0 or candidate_tile_coords.y >= $World/Map.maph:
			continue
		var tile = $World/Map.map_data[candidate_tile_coords.x][candidate_tile_coords.y]
		if $World/Map.is_floor(tile):
			return candidate_tile_coords

	return null

func _process(_delta: float) -> void:
	if state == State.STARTING:
		state = State.PLAYING

	if Input.is_action_just_pressed("exit"):
		emit_signal("exit_requested")

	# nobody looks through a headless server's camera
	if DisplayServer.get_name() != "headless":
		var view = get_view_for_peer(multiplayer.get_unique_id())
		if view != null:
			$World/Camera2D.global_position = view.position

	$World/Camera2D.limit_left   = int($World/Map.get_map_origin().x)
	$World/Camera2D.limit_top    = int($World/Map.get_map_origin().y)
	$World/Camera2D.limit_right  = int($World/Map.get_map_origin().x + $World/Map.get_map_size().x)
	$World/Camera2D.limit_bottom = int($World/Map.get_map_origin().y + $World/Map.get_map_size().y)

	if not multiplayer.is_server():
		return

	# bounce a wandering door
	var map_start = $World/Map.get_map_origin()
	var map_end = map_start + $World/Map.get_map_size()
	for door in NodeUtils.get_nodes_in_group_for_node(self, "Door"):
		if door.center.x <= map_start.x:
			door.velocity.x = abs(door.velocity.x)
		elif door.center.x >= map_end.x:
			door.velocity.x = -abs(door.velocity.x)
		if door.center.y <= map_start.y:
			door.velocity.y = abs(door.velocity.y)
		elif door.center.y >= map_end.y:
			door.velocity.y = -abs(door.velocity.y)

func _ready():
	# run after the Heroes' _physics_process, so the camera votes counted are this frame's
	process_physics_priority = 1
	# overriding _input enables the SubViewportContainer's input forwarding, and it also forwards
	# unhandled input by default, so every key/joypad event would reach the World twice
	set_process_unhandled_input(false)

func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return

	for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
		var heroes = get_heroes_for_peer(view.peer_id).filter(func(hero): return hero.health > 0)
		move_view_by_vote(view, heroes, delta)
		clamp_view_to_map(view)

# per axis, a Hero's vote only counts if it's pushing toward the half of the screen it's already in
# the majority picks the direction, and the fastest Hero voting that way sets the speed
func move_view_by_vote(view, heroes, delta):
	var inner = view.get_inner_rect()
	var new_position = view.position

	for axis in 2:
		var counted = []
		var votes = 0
		for hero in heroes:
			var vote = hero.camera_vote[axis]
			if (vote > 0.0 and hero.position[axis] > view.position[axis]) or (vote < 0.0 and hero.position[axis] < view.position[axis]):
				counted.append(vote)
				votes += int(sign(vote))

		var direction = sign(votes)
		var speed = 0.0
		for vote in counted:
			if sign(vote) == direction:
				speed = max(speed, abs(vote))

		var step = direction * speed * delta

		# the following block is analogous to "cam_ok" in Swords With Friends - the camera
		# doesn't move if that would push any Hero past the edge it's moving away from
		if step > 0.0 and heroes.all(func(hero): return hero.position[axis] >= inner.position[axis] + step):
			new_position[axis] += step
		elif step < 0.0 and heroes.all(func(hero): return hero.position[axis] <= inner.end[axis] + step):
			new_position[axis] += step

	view.position = new_position

func clamp_view_to_map(view):
	var half = view.view_size / 2.0
	var map_start = $World/Map.get_map_origin()
	var map_end = map_start + $World/Map.get_map_size()
	view.position = view.position.clamp(map_start + half, map_end - half)

func _input(event):
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_START:
			for hero in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
				if hero.device_id == event.device and hero.peer_id == multiplayer.get_unique_id():
					if is_instance_valid(stacked_menu) and stacked_menu.peer_id == hero.peer_id and stacked_menu.device_id == hero.device_id:
						remove_stacked_menu()
					elif not is_instance_valid(stacked_menu):
						add_stacked_menu(hero.peer_id, hero.device_id)

					return

			request_spawn_hero.rpc_id(1, event.device)

	if event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_ENTER:
			for hero in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
				if hero.device_id == event.device and hero.peer_id == multiplayer.get_unique_id():
					if not is_instance_valid(stacked_menu):
						add_stacked_menu(hero.peer_id, hero.device_id)
						# don't propagate this event to the menu
						get_viewport().set_input_as_handled()

					return

			request_spawn_hero.rpc_id(1, event.device)

func add_stacked_menu(peer_id, device_id):
	stacked_menu = load("res://scenes/menus/stacked_menu.tscn").instantiate()
	stacked_menu.closed.connect(_on_stacked_menu_closed)
	stacked_menu.action.connect(_on_stacked_menu_action)
	add_child(stacked_menu, true)
	stacked_menu.init(peer_id, device_id)
	stacked_menu.push_menu(load("res://scenes/menus/in_game_menu.tscn"), null)

func remove_stacked_menu():
	stacked_menu.queue_free()
	stacked_menu = null

func _on_stacked_menu_closed():
	if is_instance_valid(stacked_menu):
		stacked_menu.queue_free()
		stacked_menu = null

func _on_stacked_menu_action(command):
	if is_instance_valid(stacked_menu):
		stacked_menu.queue_free()
		stacked_menu = null
		request_process_command.rpc_id(1, command)

# why is _peers never used?
@rpc("authority", "reliable")
func announce_start_game(random_seed, level, _peers, initial_broken_tiles: Array[Vector2i]):
	state = State.STARTING
	$World/Map.init(random_seed, level)
	broken_tiles = initial_broken_tiles

	if not multiplayer.is_server():
		return

	# a new level - clear out the all objects from the last level except the Heroes
	# and what the Heroes may be carrying
	for group in ["Key", "Door", "Dweller", "DwellerSpawner", "Torch", "ScoutMarker"]:
		for node in NodeUtils.get_nodes_in_group_for_node(self, group):
			node.queue_free()
	for item in NodeUtils.get_nodes_in_group_for_node(self, "Item"):
		var carrier = item.get_carrier()
		if is_instance_valid(carrier):
			if carrier.is_in_group("Hero"):
				continue
		item.queue_free()

	var key = load("res://scenes/key.tscn").instantiate()
	key.global_position = $World/Map.get_random_floor_position()
	$World/Replicated.add_child(key, true)

	var door = load("res://scenes/door.tscn").instantiate()
	door.init($World/Map.get_random_floor_position())
	$World/Replicated.add_child(door, true)

	for i in level.random.cursed_torches:
		var cursed_torch = load("res://scenes/cursed_torch.tscn").instantiate()
		cursed_torch.global_position = $World/Map.get_random_floor_position()
		$World/Replicated.add_child(cursed_torch, true)

	for pipe_tile in $World/Map.get_used_cells_by_id($World/Map.TILE_SOURCE_ID, $World/Map.PIPE_LEFT_ATLAS_COORDS):
		var pipe = load("res://scenes/pipe.tscn").instantiate()
		pipe.init($World/Map.map_to_local(pipe_tile), "LEFT")
		$World/Replicated.add_child(pipe, true)
	for pipe_tile in $World/Map.get_used_cells_by_id($World/Map.TILE_SOURCE_ID, $World/Map.PIPE_RIGHT_ATLAS_COORDS):
		var pipe = load("res://scenes/pipe.tscn").instantiate()
		pipe.init($World/Map.map_to_local(pipe_tile), "RIGHT")
		$World/Replicated.add_child(pipe, true)
	for pipe_tile in $World/Map.get_used_cells_by_id($World/Map.TILE_SOURCE_ID, $World/Map.PIPE_UP_ATLAS_COORDS):
		var pipe = load("res://scenes/pipe.tscn").instantiate()
		pipe.init($World/Map.map_to_local(pipe_tile), "UP")
		$World/Replicated.add_child(pipe, true)
	for pipe_tile in $World/Map.get_used_cells_by_id($World/Map.TILE_SOURCE_ID, $World/Map.PIPE_DOWN_ATLAS_COORDS):
		var pipe = load("res://scenes/pipe.tscn").instantiate()
		pipe.init($World/Map.map_to_local(pipe_tile), "DOWN")
		$World/Replicated.add_child(pipe, true)

	for i in level.random.torches:
		var torch = load("res://scenes/torch.tscn").instantiate()
		torch.global_position = $World/Map.get_random_floor_position()
		$World/Replicated.add_child(torch, true)

	if level.spawns.gosohs:
		$World/GosohTimer.start(level.timers.gosoh)
	else:
		$World/GosohTimer.stop()

	if level.spawns.skeles:
		$World/SkeleTimer.start(level.timers.skele)
	else:
		$World/SkeleTimer.stop()

	var heroes = NodeUtils.get_nodes_in_group_for_node(self, "Hero")
	for hero in heroes:
		hero.halve_health()
		hero.halve_mana()
		hero.health_regen = false
		if not hero.health > 0:
			hero.revive()
		hero.health = hero.max_health
		hero.mana = hero.max_mana

	# the first Hero lands anywhere, then every View moves onto it, so everyone else spawns around it
	if not heroes.is_empty():
		heroes[0].position = $World/Map.get_random_floor_position()
		for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
			view.position = heroes[0].position
		for hero in heroes.slice(1):
			hero.position = get_spawn_position_for_peer(hero.peer_id)

	for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
		var center = get_hero_center_for_peer(view.peer_id)
		if center != null:
			view.position = center

@rpc("any_peer", "call_local", "reliable")
func request_spawn_hero(device_id):
	if not multiplayer.is_server():
		return

	if state != State.PLAYING:
		return

	var peer_id = multiplayer.get_remote_sender_id()
	var app = NodeUtils.get_first_ancestor_in_group_for_node(self, "App")
	if not app.get_peer_ids_for_match(match_id).has(peer_id):
		return

	var heroes_for_peer = get_heroes_for_peer(peer_id)

	# a peer's first hero goes into the slot they've held since joining,
	# any extra hero needs a free slot
	if not heroes_for_peer.is_empty() and app.get_used_hero_slots(match_id) >= app.MAX_HEROES:
		return

	# a client can send several requests before its first hero replicates back
	for hero in heroes_for_peer:
		if hero.device_id == device_id:
			return

	var spawn_position = get_spawn_position_for_peer(peer_id)

	if get_view_for_peer(peer_id) == null:
		var view = load("res://scenes/helpers/view.tscn").instantiate()
		view.name = "View_%d" % peer_id
		view.position = spawn_position
		$World/Replicated.add_child(view, true)

	var available_classes = ["BARBARIAN", "PALADIN", "RANGER", "ROGUE", "WIZARD", "DANCER"]
	for hero in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
		available_classes.erase(hero.hero_class)

	var hero = load("res://scenes/hero.tscn").instantiate()
	hero.init(peer_id, device_id, available_classes.pick_random(), spawn_position)
	hero.entered_door.connect(_on_hero_entered_door, CONNECT_DEFERRED)
	hero.killed.connect(_on_hero_killed, CONNECT_DEFERRED)
	hero.berserk_hit_tile.connect(_on_hero_berserk_hit_tile, CONNECT_DEFERRED)
	$World/Replicated.add_child(hero, true)

@rpc("any_peer", "call_local", "reliable")
func request_process_command(command):
	if not multiplayer.is_server():
		return

	if state != State.PLAYING:
		return

	print(command)

	var peer_id = multiplayer.get_remote_sender_id()
	if command.peer_id != peer_id:
		return

	var heroes_for_peer = get_heroes_for_peer(peer_id)

	for hero in heroes_for_peer:
		if hero.device_id == command.device_id:
			if command.assign != null:
				var hotkey = command.assign
				command.assign = null
				hero.hotkeys[hotkey] = command
				return
			match command.verb:
				"LEAVE":
					# TODO: just make the requesting Hero leave
					# (this will require spawning into the game with at least one Hero
					# and if all Heroes have left the game, THEN the peer leaves)
					emit_signal("exit_requested")
				"DROP":
					var object_group_name = command.object.to_pascal_case()
					for slot in hero.item_slots:
						var item = get_node_or_null(slot.item_path)
						if item != null and item.is_in_group(object_group_name):
							# TODO: rename all those "collision_direction"s "recoil_direction"
							var recoil_direction = (hero.global_position - item.global_position).normalized()
							item.global_position -= 8.0 * recoil_direction
							slot.item_path = NodePath()
							return
				"GIVE":
					var object_group_name = command.object.to_pascal_case()
					for slot in hero.item_slots:
						var item = get_node_or_null(slot.item_path)
						if item != null and item.is_in_group(object_group_name):
							for recipient in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if recipient.hero_class.to_upper() == command.location and recipient.health > 0:
									for recipient_slot in recipient.item_slots:
										if recipient_slot.item_path.is_empty():
											recipient_slot.item_path = slot.item_path
											slot.item_path = NodePath()
											return
				"DRINK":
					var object_group_name = command.object.to_pascal_case()
					for slot in hero.item_slots:
						var item = get_node_or_null(slot.item_path)
						if item != null and item.is_in_group(object_group_name):
							item.queue_free()
							slot.item_path = NodePath()
							if command.object == "CORDIAL":
								# TODO: have the hero handle this, including triggering some
								# animation and some shader flashes?
								hero.health = hero.max_health
								return
							if command.object == "ELIXIR":
								# TODO: have the hero handle this, including triggering some
								# animation and some shader flashes?
								hero.mana = hero.max_mana
								return
				"READ":
					var object_group_name = command.object.to_pascal_case()
					for slot in hero.item_slots:
						var item = get_node_or_null(slot.item_path)
						if item != null and item.is_in_group(object_group_name):
							var spells_not_read = hero.spells_not_read_in_category(command.object)
							# TODO: this was verified in the command menu already, consider
							if not spells_not_read.is_empty():
								item.queue_free()
								slot.item_path = NodePath()
								hero.names_of_spells_read.append(spells_not_read.pick_random().name)
								return
				"CAST":
					var spell = SpellDefinitions.spells.filter(func(s): return s.name == command.object)[0]
					if spell_command_target_and_location_ok(command, spell):
						# at this point, we have verified that the spell can go through
						if (spell.cost != null and spell.cost > hero.mana) or (spell.category == "EPIC" and hero.mana != hero.max_mana):
							if spell.cost > hero.mana:
								hero.start_transient("INSUFFICIENT_MANA", hero.INSUFFICIENT_MANA_TIME)
								return
						if spell.cost != null:
							hero.mana -= spell.cost
						if spell.category == "EPIC":
							hero.mana = 0

						if command.object == "TAUNT":
							hero.start_transient("TAUNT", hero.TAUNT_TIME)
							for dweller in NodeUtils.get_nodes_in_group_for_node(self, "Dweller"):
								dweller.target = hero
						if command.object == "TREMOR":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.location:
									for dweller in NodeUtils.get_nodes_in_group_for_node(self, "Dweller"):
										if position_in_view(other.peer_id, dweller.global_position, "IN_ALLY_VIEW"):
											dweller.start_transient("TREMOR", dweller.TREMOR_TIME)
											# TODO: get the center of this particular view (maybe?)
											dweller.tremor_epicenter = other.global_position
						if command.object == "ENRAGE":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.target:
									other.start_transient("BERSERK", hero.BERSERK_TIME)
									if other.health > 1:
										other.health = floor(other.health / 2)
						if command.object == "FURY":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								other.start_transient("BERSERK", hero.BERSERK_TIME)
								if other.health > 1:
									other.health = floor(other.health / 2)
									# TODO: when Windcut isn't always granted, grant one here
							hero.die()
						if command.object == "HEAL":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.target:
									other.health = other.max_health
						if command.object == "SHIELD":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.target:
									other.start_transient("SHIELD", hero.SHIELD_TIME)
						if command.object == "REVIVE":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.target:
									other.revive()
						if command.object == "SALVATION":
							hero.start_transient("EXHAUSTION", hero.EXHAUSTION_TIME)
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								other.revive()
						if command.object == "RAPTURE":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								other.revive()
							for dweller in NodeUtils.get_nodes_in_group_for_node(self, "Dweller"):
								dweller.die(Vector2.ZERO)
							hero.die()
						if command.object == "SCOUT":
							var scout_marker = load("res://scenes/scout_marker.tscn").instantiate()
							$World/Replicated.add_child(scout_marker, true)
							scout_marker.init(command.target)
						if command.object == "BULLSEYE":
							for enemy in NodeUtils.get_nodes_in_group_for_node(self, command.target.to_pascal_case()):
								if position_in_view(peer_id, enemy.global_position, "IN_ALLY_VIEW"):
									var arrow = load("res://scenes/arrow.tscn").instantiate()
									arrow.init(hero.global_position, enemy)
									$World/Replicated.add_child(arrow, true)
									return
						# can't really implement Trickshot until we have Risers and Bosses
						if command.object == "VOLLEY":
							hero.start_transient("EXHAUSTION", hero.EXHAUSTION_TIME)
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.location:
									for dweller in NodeUtils.get_nodes_in_group_for_node(self, "Dweller"):
										if position_in_view(other.peer_id, dweller.global_position, "IN_ALLY_VIEW"):
											var arrow = load("res://scenes/arrow.tscn").instantiate()
											arrow.init(hero.global_position, dweller)
											$World/Replicated.add_child(arrow, true)
						if command.object == "SAGITTARIUS":
							for dweller in NodeUtils.get_nodes_in_group_for_node(self, "Dweller"):
								var arrow = load("res://scenes/arrow.tscn").instantiate()
								arrow.init(hero.global_position, dweller)
								$World/Replicated.add_child(arrow, true)
							for thing in ["KEY", "DOOR"]:
								var scout_marker = load("res://scenes/scout_marker.tscn").instantiate()
								$World/Replicated.add_child(scout_marker, true)
								scout_marker.init(thing)
								scout_marker.get_node("Timer").stop()
							hero.die()
						if command.object == "STEAL":
							for item in NodeUtils.get_nodes_in_group_for_node(self, "Item"):
								if item.is_in_group(command.target.to_pascal_case()):
									var carrier = item.get_carrier()
									if carrier != null:
										if carrier.is_in_group("Dweller"):
											if position_in_view(peer_id, carrier.global_position, "IN_MY_VIEW"):
												for hero_slot in hero.item_slots:
													if hero_slot.item_path.is_empty():
														item.remove_carrier()
														hero_slot.item_path = item.get_path()
														return
						if command.object == "VANISH":
							hero.start_transient("VANISH", hero.VANISH_TIME)
							for dweller in NodeUtils.get_nodes_in_group_for_node(self, "Dweller"):
								if dweller.target == hero:
									dweller.target = null
						if command.object == "ASSASSINATE":
							for enemy in NodeUtils.get_nodes_in_group_for_node(self, command.target.to_pascal_case()):
								if position_in_view(peer_id, enemy.global_position, "IN_MY_VIEW"):
									enemy.die(Vector2.ZERO)
									hero.start_transient("EXHAUSTION", hero.EXHAUSTION_TIME)
									return
						if command.object == "HEIST":
							var locations = get_nodes_for_candidate_name(command.location)
							# TODO: if the "location" was, like, a Torch, then there could be several
							# Torches that are viable - the best may be to pick a random one 
							for location in locations:
								for item in NodeUtils.get_nodes_in_group_for_node(self, "Item"):
									var heist_position = get_random_floor_position_near(location.global_position)
									if heist_position == null:
										# TODO: technically, all transportations are likely to fail in this event
										continue
									var carrier = item.get_carrier()
									if carrier == null:
										item.global_position = heist_position
										continue
									if not carrier.is_in_group("Hero"):
										item.remove_carrier()
										item.global_position = heist_position
								break
							hero.die()
						if command.object == "BLINK":
							# TODO: handle West, East, North, South
							var target = get_nodes_for_candidate_name(command.target)
							if target.size() != 1:
								return
							target = target[0]
							var locations = get_nodes_for_candidate_name(command.location)
							# TODO: maybe pick a random location
							for location in locations:
								if position_in_view(hero.peer_id, location.global_position, "IN_MY_VIEW"):
									var blink_position = get_random_floor_position_near(location.global_position)
									if blink_position != null:
										target.global_position = blink_position
										return
						if command.object == "FREEZE":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.location:
									for dweller in NodeUtils.get_nodes_in_group_for_node(self, "Dweller"):
										if position_in_view(other.peer_id, dweller.global_position, "IN_ALLY_VIEW"):
											dweller.start_transient("FROZEN", dweller.FROZEN_TIME)
						if command.object == "LANTERN":
							hero.start_transient("LANTERN", hero.LANTERN_TIME)
						# TODO: Zoom doesn't play well with the View - that should be easy to fix
						if command.object == "ZOOM":
							hero.start_transient("EXHAUSTION", hero.EXHAUSTION_TIME)
							var targets = get_nodes_for_candidate_name(command.target)
							if targets.is_empty():
								return
							var locations = get_nodes_for_candidate_name(command.location)
							for location in locations:
								for target in targets:
									var zoom_position = get_random_floor_position_near(location.global_position)
									if zoom_position != null:
										target.global_position = zoom_position
										# TODO: what if one of these fails?
								break
						if command.object == "REBIRTH":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								other.start_transient("LANTERN", hero.LANTERN_TIME)
							hero.will_rebirth = true
							hero.die()
						if command.object == "POISE":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.target:
									other.start_transient("POISE", hero.POISE_TIME)
						if command.object == "DELIRIUM":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.location:
									for dweller in NodeUtils.get_nodes_in_group_for_node(self, "Dweller"):
										if position_in_view(other.peer_id, dweller.global_position, "IN_ALLY_VIEW"):
											dweller.start_transient("DELIRIUM", dweller.DELIRIUM_TIME)
						if command.object == "MUSE":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								# TODO: technically, by construction, we could also just key off
								# of whether or not this is the Dancer, but this feels safer
								if other.peer_id == command.peer_id and other.device_id == command.device_id:
									continue
								other.mana = other.max_mana
						if command.object == "AMPLIFY":
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								if other.hero_class == command.location:
									if command.target == "HEALTH":
										if other.health_doubled != true:
											other.double_health()
											hero.start_transient("EXHAUSTION", hero.EXHAUSTION_TIME)
									if command.target == "MANA":
										if other.mana_doubled != true:
											other.double_mana()
											hero.start_transient("EXHAUSTION", hero.EXHAUSTION_TIME)
						if command.object == "EUPHORIA":
							# even though the Hero dies, we do this in case they get resurrected
							hero.double_health()
							hero.double_mana()
							hero.health_regen = true
							for other in NodeUtils.get_nodes_in_group_for_node(self, "Hero"):
								other.double_health()
								other.double_mana()
								other.health_regen = true
							hero.die()

func get_spell_target_candidates(peer_id, spell, check_conditions):
	if spell.targets.is_empty():
		return null
	return get_spell_candidates(peer_id, spell.targets, check_conditions)

func get_spell_location_candidates(peer_id, spell, check_conditions):
	if spell.locations.is_empty():
		return null
	return get_spell_candidates(peer_id, spell.locations, check_conditions)

# entries is either a list of target candidates or location candidates
# this function applies conditions to those candidates to filter them
func get_spell_candidates(peer_id, entries, check_conditions):
	var candidates = []
	for entry in entries:
		if entry.name in ["HEALTH", "MANA", "WEST", "EAST", "NORTH", "SOUTH"]:
			candidates.push_back(entry.name)
		elif entry.name == "HEROES":
			var heroes = NodeUtils.get_nodes_in_group_for_node(self, "Hero")
			if not check_conditions or heroes.all(func(hero): return node_meets_conditions(peer_id, hero, entry.conditions)):
				candidates.push_back(entry.name)
		else:
			var nodes = get_nodes_for_candidate_name(entry.name)
			if not check_conditions or nodes.any(func(node): return node_meets_conditions(peer_id, node, entry.conditions)):
				candidates.push_back(entry.name)
	return candidates

# get the explicit nodes for candidates, in order to check their conditions
func get_nodes_for_candidate_name(candidate_name):
	if candidate_name == "HEROES":
		return NodeUtils.get_nodes_in_group_for_node(self, "Hero")
	if candidate_name in ["BARBARIAN", "PALADIN", "RANGER", "ROGUE", "WIZARD", "DANCER"]:
		return NodeUtils.get_nodes_in_group_for_node(self, "Hero").filter(func(hero): return hero.hero_class.to_upper() == candidate_name)
	# KEY, CORDIAL, ELIXIR, POEM, EPIC, REQUIEM, BLUEPRINT
	# DOOR, TORCH
	# GOSOH, SKELE, BLOFIRE, GLOM
	return NodeUtils.get_nodes_in_group_for_node(self, candidate_name.capitalize())
	# NOTE: West, East, North, and South will return null

func node_meets_conditions(peer_id, node, conditions):
	for condition in conditions:
		match condition:
			"ALIVE":
				if not node.health > 0:
					return false
			"DEAD":
				if node.health > 0:
					return false
			"IN_MY_VIEW", "IN_ALLY_VIEW":
				if not position_in_view(peer_id, node.global_position, condition):
					return false
			"ENEMY_HELD":
				var carrier = node.get_carrier()
				if not is_instance_valid(carrier):
					return false
				if not ["Dweller", "Riser", "Boss"].any(func(group): return carrier.is_in_group(group)):
					return false
	return true

func spell_command_target_and_location_ok(command, spell):
	if not multiplayer.is_server():
		return false

	var target_candidates = get_spell_target_candidates(command.peer_id, spell, true)
	var location_candidates = get_spell_location_candidates(command.peer_id, spell, true)

	var target_ok = false
	if command.target == null and target_candidates == null:
		target_ok = true
	elif command.target == null or target_candidates == null:
		target_ok = false
	elif target_candidates.has(command.target):
		target_ok = true

	var location_ok = false
	if command.location == null and location_candidates == null:
		location_ok = true
	elif command.location == null or location_candidates == null:
		location_ok = false
	elif location_candidates.has(command.location):
		location_ok = true

	return target_ok and location_ok

func _on_gosoh_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	var dweller = load("res://scenes/gosoh.tscn").instantiate()
	var initial_global_position = get_random_position_around_map()
	dweller.init(initial_global_position)
	dweller.killed.connect(_on_dweller_killed)
	$World/Replicated.add_child(dweller, true)

	# TODO: allow other Dwellers to carry items too
	if randf() < 0.25:
		var item_name = null
		match randi() % 2:
			0:
				item_name = "cordial"
			1:
				item_name = "elixir"
		var item = load("res://scenes/%s.tscn" % item_name).instantiate()
		$World/Replicated.add_child(item, true)
		dweller.item_slots[0].item_path = item.get_path()
	else:
		# don't spawn more Poems than could be read
		var num_poems_in_play = NodeUtils.get_nodes_in_group_for_node(self, "Poem").size()
		var num_poems_could_be_read = 0
		for hero in get_living_heroes():
			num_poems_could_be_read += hero.spells_not_read_in_category("POEM").size()
		if num_poems_could_be_read > num_poems_in_play:
			var item = load("res://scenes/poem.tscn").instantiate()
			$World/Replicated.add_child(item, true)
			dweller.item_slots[0].item_path = item.get_path()

func _on_skele_timer_timeout() -> void:
	if not multiplayer.is_server():
		return

	var dweller = load("res://scenes/skele.tscn").instantiate()
	var initial_global_position = get_random_floor_position_outside_all_views()
	if initial_global_position == null:
		return
	dweller.init(initial_global_position)
	dweller.killed.connect(_on_dweller_killed)
	$World/Replicated.add_child(dweller, true)

func _on_dweller_killed():
	if not multiplayer.is_server():
		return

	score += 1
	for peer in NodeUtils.get_first_ancestor_in_group_for_node(self, "App").get_peer_ids_for_match(match_id):
		if peer == 1:
			continue
		announce_update_score.rpc_id(peer, score)

func _on_hero_entered_door():
	if not multiplayer.is_server():
		return

	campaign_level_number += 1
	for peer in NodeUtils.get_first_ancestor_in_group_for_node(self, "App").get_peer_ids_for_match(match_id):
		if peer == 1:
			continue
		announce_update_level.rpc_id(peer, campaign_level_number)

	emit_signal("door_entered")

func _on_hero_killed():
	if not multiplayer.is_server():
		return

	if get_living_heroes().is_empty():
		emit_signal("all_heroes_killed")

func _on_hero_berserk_hit_tile(coords):
	if not multiplayer.is_server():
		return

	# in-place mutation doesn't trigger synchronization, so we duplicate and explicitly set
	var broken_tiles_copy = broken_tiles.duplicate()
	broken_tiles_copy.append(coords)
	broken_tiles = broken_tiles_copy

func get_random_position_in_map() -> Vector2:
	var map_size = $World/Map.get_map_size()
	var map_origin = $World/Map.get_map_origin()

	return Vector2(
		randf_range(map_origin.x, map_origin.x + map_size.x),
		randf_range(map_origin.y, map_origin.y + map_size.y)
	)

func get_random_position_around_map() -> Vector2:
	var margin = 64.0
	var map_size = $World/Map.get_map_size()
	var map_origin = $World/Map.get_map_origin()

	match randi() % 4:
		0: # top
			return Vector2(
				randf_range(map_origin.x - margin, map_origin.x + map_size.x + margin),
				map_origin.y - margin
			)
		1: # bottom
			return Vector2(
				randf_range(map_origin.x - margin, map_origin.x + map_size.x + margin),
				map_origin.y + map_size.y + margin
			)
		2: # left
			return Vector2(
				map_origin.x - margin,
				randf_range(map_origin.y - margin, map_origin.y + map_size.y + margin)
			)
		3: # right
			return Vector2(
				map_origin.x + map_size.x + margin,
				randf_range(map_origin.y - margin, map_origin.y + map_size.y + margin)
			)

	return map_origin

func get_random_floor_position_outside_all_views():
	for i in SPAWN_ATTEMPTS:
		var pos = $World/Map.get_random_floor_position()
		var pos_in_some_view = false
		for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
			if view.get_rect().has_point(pos):
				pos_in_some_view = true
				break
		if pos_in_some_view:
			continue
		else:
			return pos
	return null

# both clients and servers need to be able to call this
func position_in_view(peer_id, pos, view_condition):
	if view_condition == "IN_MY_VIEW":
		for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
			if view.peer_id == peer_id:
				if view.get_rect().has_point(pos):
					return true
	elif view_condition == "IN_ALLY_VIEW":
		for view in NodeUtils.get_nodes_in_group_for_node(self, "View"):
			if view.get_rect().has_point(pos):
				return true
	return false

@rpc("authority", "reliable")
func announce_update_score(new_score: int) -> void:
	score = new_score

@rpc("authority", "reliable")
func announce_update_level(new_campaign_level_number: int) -> void:
	campaign_level_number = new_campaign_level_number
