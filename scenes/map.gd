extends TileMapLayer

@export var mapw: int = 128
@export var maph: int = 64
@export var border: int = 3

const GROUND := 0
const WALL := 1
const DECORATION := 2
const PIPE_LEFT := 3
const PIPE_RIGHT := 4
const PIPE_UP := 5
const PIPE_DOWN := 6

const TILE_SOURCE_ID := 0
const GROUND_ATLAS_COORDS := Vector2i(0, 0)
const WALL_ATLAS_COORDS := Vector2i(1, 0)
const DECORATION_ATLAS_COORDS := Vector2i(2, 0)
const PIPE_LEFT_ATLAS_COORDS := Vector2i(3, 0)
const PIPE_RIGHT_ATLAS_COORDS := Vector2i(4, 0)
const PIPE_UP_ATLAS_COORDS := Vector2i(5, 0)
const PIPE_DOWN_ATLAS_COORDS := Vector2i(6, 0)

var map_data: Array = []
var rng := RandomNumberGenerator.new()

func get_map_origin():
	return Vector2(get_used_rect().position * tile_set.tile_size)

func get_map_center():
	return get_map_origin() + get_map_size() / 2.0

func get_map_size():
	return Vector2(get_used_rect().size * tile_set.tile_size)

func get_tile_size():
	return Vector2(tile_set.tile_size)

func is_floor(tile):
	return tile == GROUND or tile == DECORATION

# the center of a random floor tile (never the border, which is always wall)
func get_random_floor_position():
	while true:
		var pos = Vector2i(randi_range(border, mapw - border - 1), randi_range(border, maph - border - 1))
		if is_floor(map_data[pos.x][pos.y]):
			return to_global(map_to_local(pos))

func place_pipe():
	while true:
		var pos = Vector2i(rng.randi_range(border, mapw - border - 1), rng.randi_range(border, maph - border - 1))
		if map_data[pos.x - 1][pos.y] == PIPE_LEFT:
			continue
		if map_data[pos.x + 1][pos.y] == PIPE_RIGHT:
			continue
		if map_data[pos.x][pos.y - 1] == PIPE_UP:
			continue
		if map_data[pos.x][pos.y + 1] == PIPE_DOWN:
			continue

		if map_data[pos.x][pos.y] == WALL:
			if is_floor(map_data[pos.x - 1][pos.y]) and map_data[pos.x + 1][pos.y] == WALL:
				map_data[pos.x][pos.y] = PIPE_LEFT
				return
			if is_floor(map_data[pos.x + 1][pos.y]) and map_data[pos.x - 1][pos.y] == WALL:
				map_data[pos.x][pos.y] = PIPE_RIGHT
				return
			if is_floor(map_data[pos.x][pos.y - 1]) and map_data[pos.x][pos.y + 1] == WALL:
				map_data[pos.x][pos.y] = PIPE_UP
				return
			if is_floor(map_data[pos.x][pos.y + 1]) and map_data[pos.x][pos.y - 1] == WALL:
				map_data[pos.x][pos.y] = PIPE_DOWN
				return

func init(random_seed, level):
	rng.seed = random_seed
	map_data = []
	for x in range(mapw):
		map_data.append([])
		for y in range(maph):
			map_data[x].append(WALL)

	if level.random.walls:
		for x in range(border, mapw - border):
			for y in range(border, maph - border):
				if rng.randf() < 0.65:
					map_data[x][y] = GROUND

		for i in range(11):
			var new_map := copy_map_data()

			for x in range(border, mapw - border):
				for y in range(border, maph - border):
					var n := wall_check(x, y)
					if n > 4:
						new_map[x][y] = WALL
					elif n < 3:
						new_map[x][y] = GROUND

			map_data = new_map

		keep_largest_region()
	else:
		assert(level.map.size() == maph)
		assert(level.map[0].length() == mapw)
		for y in level.map.size():
			for x in len(level.map[y]):
				match level.map[y][x]:
					".": map_data[x][y] = GROUND
					"#": map_data[x][y] = WALL
					"<": map_data[x][y] = PIPE_LEFT
					">": map_data[x][y] = PIPE_RIGHT
					"^": map_data[x][y] = PIPE_UP
					"v": map_data[x][y] = PIPE_DOWN

	# decoration pass
	decorate_all_possible_tiles()

	for i in level.random.pipes:
		place_pipe()

	apply_to_tilemap()

func decorate_all_possible_tiles():
	for x in range(0, mapw):
		for y in range(0, maph):
			if (x + 1) % 8 == 0 and (y + 1) % 8 == 0:
				var points := [
					Vector2i(x, y),
					Vector2i(x + 1, y),
					Vector2i(x, y + 1),
					Vector2i(x + 1, y + 1),
				]
				for p in points:
					decorate(p)
			if (x + 5) % 8 == 0 and (y + 5) % 8 == 0:
				var points := [
					Vector2i(x - 1, y - 1), Vector2i(x - 1, y),
					Vector2i(x - 1, y + 1), Vector2i(x - 1, y + 2),
					Vector2i(x + 2, y - 1), Vector2i(x + 2, y),
					Vector2i(x + 2, y + 1), Vector2i(x + 2, y + 2),
					Vector2i(x, y - 1), Vector2i(x + 1, y - 1),
					Vector2i(x, y + 2), Vector2i(x + 1, y + 2),
				]
				for p in points:
					decorate(p)

func decorate(p):
	if p.x >= 0 and p.y >= 0 and p.x < mapw and p.y < maph and map_data[p.x][p.y] == GROUND:
		map_data[p.x][p.y] = DECORATION

func keep_largest_region():
	var region = []
	for x in range(mapw):
		region.append([])
		region[x].resize(maph)
		region[x].fill(-1)

	var sizes = []
	for x in range(border, mapw - border):
		for y in range(border, maph - border):
			if map_data[x][y] != GROUND or region[x][y] != -1:
				continue
			var id = sizes.size()
			var n = 0
			var stack = [Vector2i(x, y)]
			region[x][y] = id
			while not stack.is_empty():
				var c = stack.pop_back()
				n += 1
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var q = c + d
					if q.x >= border and q.y >= border and q.x < mapw - border and q.y < maph - border and map_data[q.x][q.y] == GROUND and region[q.x][q.y] == -1:
						region[q.x][q.y] = id
						stack.append(q)
			sizes.append(n)

	if sizes.size() <= 1:
		return

	var biggest = sizes.find(sizes.max())
	for x in range(border, mapw - border):
		for y in range(border, maph - border):
			if region[x][y] != -1 and region[x][y] != biggest:
				map_data[x][y] = WALL

func wall_check(x: int, y: int) -> int:
	var n := 0

	if map_data[x][y - 1] == WALL: n += 1
	if map_data[x][y + 1] == WALL: n += 1
	if map_data[x - 1][y] == WALL: n += 1
	if map_data[x + 1][y] == WALL: n += 1
	if map_data[x + 1][y + 1] == WALL: n += 1
	if map_data[x + 1][y - 1] == WALL: n += 1
	if map_data[x - 1][y + 1] == WALL: n += 1
	if map_data[x - 1][y - 1] == WALL: n += 1

	return n

func copy_map_data() -> Array:
	var result: Array = []
	for x in range(map_data.size()):
		result.append(map_data[x].duplicate())
	return result

func apply_to_tilemap() -> void:
	self.clear()

	for x in range(mapw):
		for y in range(maph):
			var atlas_coords := GROUND_ATLAS_COORDS

			match map_data[x][y]:
				WALL:
					atlas_coords = WALL_ATLAS_COORDS
				DECORATION:
					atlas_coords = DECORATION_ATLAS_COORDS
				GROUND:
					atlas_coords = GROUND_ATLAS_COORDS
				PIPE_LEFT:
					atlas_coords = PIPE_LEFT_ATLAS_COORDS
				PIPE_RIGHT:
					atlas_coords = PIPE_RIGHT_ATLAS_COORDS
				PIPE_UP:
					atlas_coords = PIPE_UP_ATLAS_COORDS
				PIPE_DOWN:
					atlas_coords = PIPE_DOWN_ATLAS_COORDS

			self.set_cell(Vector2i(x, y), TILE_SOURCE_ID, atlas_coords)
