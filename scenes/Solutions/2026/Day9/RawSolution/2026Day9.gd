extends Solution

# [N, E, S, W]

# - Result Tiles -
# X = Impossible
# U = Undetermined

# block check:
# true - block tile
# false - any other tile
# connection check:
# false - connection tile
# true - any other tile
var blockCases: Dictionary[Array, String] = {
	[true, true, false, false]: "7",
	[false, true, true, false]: "J",
	[false, false, true, true]: "L",
	[true, false, false, true]: "F",
	[true, false, true, false]: "-",
	[false, true, false, true]: "|",
}

var connectCases: Dictionary[Array, String] = {
	[true, true, false, false]: "L",
	[false, true, true, false]: "F",
	[false, false, true, true]: "7",
	[true, false, false, true]: "J",
	[true, false, true, false]: "|",
	[false, true, false, true]: "-",
}

var connections: Dictionary[String, Array] = {
	"F": [Vector2i(1, 0), Vector2i(0, 1)],
	"7": [Vector2i(-1, 0), Vector2i(0, 1)],
	"J": [Vector2i(-1, 0), Vector2i(0, -1)],
	"L": [Vector2i(1, 0), Vector2i(0, -1)],
	"|": [Vector2i(0, -1), Vector2i(0, 1)],
	"-": [Vector2i(-1, 0), Vector2i(1, 0)]
}

var nextOrientation: Dictionary[Array, Vector2i] = {
	[Vector2i.UP, "F"]: Vector2i.RIGHT,
	[Vector2i.LEFT, "F"]: Vector2i.DOWN,
	
	[Vector2i.RIGHT, "7"]: Vector2i.DOWN,
	[Vector2i.UP, "7"]: Vector2i.LEFT,
	
	[Vector2i.RIGHT, "J"]: Vector2i.UP,
	[Vector2i.DOWN, "J"]: Vector2i.LEFT,
	
	[Vector2i.LEFT, "L"]: Vector2i.UP,
	[Vector2i.DOWN, "L"]: Vector2i.RIGHT,
	
	[Vector2i.UP, "|"]: Vector2i.UP,
	[Vector2i.DOWN, "|"]: Vector2i.DOWN,
	
	[Vector2i.LEFT, "-"]: Vector2i.LEFT,
	[Vector2i.RIGHT, "-"]: Vector2i.RIGHT,
}

var tileFromOrientations: Dictionary[Array, String] = {
	[Vector2i.UP, Vector2i.RIGHT]: "F",
	[Vector2i.LEFT, Vector2i.DOWN]: "F",
	
	[Vector2i.RIGHT, Vector2i.DOWN]: "7",
	[Vector2i.UP, Vector2i.LEFT]: "7",
	
	[Vector2i.RIGHT, Vector2i.UP]: "J",
	[Vector2i.DOWN, Vector2i.LEFT]: "J",
	
	[Vector2i.LEFT, Vector2i.UP]: "L",
	[Vector2i.DOWN, Vector2i.RIGHT]: "L",
	
	[Vector2i.UP, Vector2i.UP]: "|",
	[Vector2i.DOWN, Vector2i.DOWN]: "|",
	
	[Vector2i.LEFT, Vector2i.LEFT]: "-",
	[Vector2i.RIGHT, Vector2i.RIGHT]: "-",
}

var possibleTilesFromOrientation: Dictionary[Vector2i, Array] = {
	Vector2i.UP: ["|", "F", "7"],
	Vector2i.RIGHT: ["J", "-", "7"],
	Vector2i.DOWN: ["|", "J", "L"],
	Vector2i.LEFT: ["-", "L", "F"]
}

var costs: Dictionary[String, int] = {
	"|": 2,
	"-": 3,
	"F": 5,
	"7": 7,
	"L": 11,
	"J": 13,
}

func get_walled_grid(input: String) -> Array[Array]:
	var grid: Array[Array] = []
	var splitLines: PackedStringArray = input.split("\n", false)
	
	grid.resize(splitLines.size()+2)
	for gridInd: int in grid.size():
		var insertGrid: Array = []
		insertGrid.resize(splitLines[0].length()+2)
		if gridInd == 0 or gridInd == grid.size()-1:
			insertGrid.fill("#")
		else:
			insertGrid[0] = "#"
			insertGrid[insertGrid.size()-1] = "#"
			for charInd: int in splitLines[0].length():
				insertGrid[charInd+1] = splitLines[gridInd-1][charInd]
		grid[gridInd] = insertGrid
	
	return grid

func is_connect(trace: String, offset: Vector2i) -> bool:
	var possibleConnects: Array = connections[trace]
	return offset + possibleConnects[0] == Vector2i.ZERO or offset + possibleConnects[1] == Vector2i.ZERO 

# kind = false: block check
# kind = true: connect check
func get_adjacent_result(spot: Vector2i, grid: Array[Array], kind: bool) -> String:
	if spot == Vector2i(2, 1):
		pass
	var offs: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	var blockList: Array[bool] = []
	for off: Vector2i in offs:
		var charAtOff: String = grid[spot.y+off.y][spot.x+off.x]
		if charAtOff == "#":
			blockList.append(not kind)
		elif charAtOff == ".":
			blockList.append(false)
		else:
			var isConnected: bool = is_connect(charAtOff, off)
			if not kind: isConnected = not isConnected
			blockList.append(isConnected)
	if not kind:
		return "X" if not blockCases.has(blockList) else blockCases[blockList]
	else:
		return "X" if not connectCases.has(blockList) else connectCases[blockList]


func resolve_spot(spot: Vector2i, grid: Array[Array]) -> bool:
	var blockResult: String = get_adjacent_result(spot, grid, false)
	if blockResult != "X":
		grid[spot.y][spot.x] = blockResult
		return true
	var connectResult: String = get_adjacent_result(spot, grid, true)
	if connectResult != "X":
		grid[spot.y][spot.x] = connectResult
		return true
	return false

func get_cost_of_tile(tile: String, pos: Vector2i) -> int:
	return costs[tile] * (1 + pos.y + (pos.x*1000))

func evaluate_cost_of_grid(grid: Array[Array]) -> int:
	var sum: int = 0
	for rowInd: int in grid.size():
		for colInd: int in grid[0].size():
			var focusChar: String = grid[rowInd][colInd]
			if focusChar not in ["#", "."]:
				sum += get_cost_of_tile(focusChar, Vector2i(colInd-1, rowInd-1))
	return sum

func deduce_grid(grid: Array[Array]) -> int:
	var spotsToVisit: Array[Vector2i] = []
	
	for rowInd: int in grid.size():
		for colInd: int in grid[0].size():
			if grid[rowInd][colInd] == ".":
				spotsToVisit.append(Vector2i(colInd, rowInd))
	
	var spotsToBeVisited: Array[Vector2i] = []
	while spotsToVisit != spotsToBeVisited:
		if spotsToBeVisited != []:
			spotsToVisit = spotsToBeVisited
			spotsToBeVisited = []
		for spot: Vector2i in spotsToVisit:
			if resolve_spot(spot, grid):
				pass
			else:
				spotsToBeVisited.append(spot)
		#Helper.print_grid(grid)
	
	return spotsToBeVisited.size()

func solve1(input: String) -> Variant:
	var solution: int = 0
	
	var grid: Array[Array] = get_walled_grid(input)
	print_log("Got Walled Grid")
	
	deduce_grid(grid)
	print_log("Deduced Grid")
	
	solution = evaluate_cost_of_grid(grid)
	print_log("Evaluated Cost of Grid")
	return solution

func is_grid_valid(grid: Array[Array], tileMarks: Dictionary[Vector2i, String]) -> bool:
	print_log("found potential grid candidate...")
	for rowInd: int in grid.size():
		for colInd: int in grid[0].size():
			var focusCharacter: String = grid[rowInd][colInd]
			if focusCharacter == "#": continue
			if focusCharacter == ".": 
				if tileMarks.has(Vector2i(colInd, rowInd)):
					focusCharacter = tileMarks[Vector2i(colInd, rowInd)]
				else:
					return false
			var twoOutDirs: Array = connections[focusCharacter]
			for outDir: Vector2i in twoOutDirs:
				var checkPos: Vector2i = Vector2i(colInd+outDir.x, rowInd+outDir.y)
				var checkChar: String = grid[checkPos.y][checkPos.x]
				if checkChar == ".":
					if tileMarks.has(checkPos):
						checkChar = tileMarks[checkPos]
					else: return false
				if checkChar not in possibleTilesFromOrientation[outDir]:
					return false
	return true

func rollback_trace_stack(traceStack: Array[Array], tileMarks: Dictionary[Vector2i, String]) -> void:
	# keep removing stack entries that are on their last tile index
	while traceStack.back()[3] == traceStack.back()[2].size()-1:
		tileMarks.erase(traceStack.back()[0])
		traceStack.pop_back()
	# increment the last entry's possible tile index
	var currentStack: Array = traceStack.back()
	currentStack[3] += 1
	tileMarks[currentStack[0]] = currentStack[2][currentStack[3]]

func tile_fits(pos: Vector2i, tile: String, grid: Array[Array], tileMarks: Dictionary[Vector2i, String]) -> bool:
	var opens: Array = connections[tile]
	for off: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		var isOpen: bool = off in opens
		var p: Vector2i = pos + off
		var n: String = grid[p.y][p.x]
		if n == "#":
			if isOpen: return false
			continue
		if n == ".":
			if not tileMarks.has(p): continue  # still unknown, no constraint yet
			n = tileMarks[p]
		# neighbour must open back toward us exactly when we open toward it
		if is_connect(n, off) != isOpen:
			return false
	return true

func get_possible_nexts(nextTilePos: Vector2i, incomingOrientation: Vector2i, grid: Array[Array], tileMarks: Dictionary[Vector2i, String]) -> Array[String]:
	var offs: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	var nextList: Array[String] = []
	for off: Vector2i in offs:
		if off == -incomingOrientation:
			continue
		var checkPos: Vector2i = nextTilePos+off
		var charGet: String = grid[checkPos.y][checkPos.x]
		
		var ok: bool = false
		if charGet == ".":
			ok = not tileMarks.has(checkPos)
		elif connections.has(charGet):
			ok = is_connect(charGet, off) # deduced tile that connects back toward us
		if ok:
			var t: String = tileFromOrientations[[incomingOrientation, off]]
			if tile_fits(nextTilePos, t, grid, tileMarks):
				nextList.append(tileFromOrientations[[incomingOrientation, off]])
	return nextList

func apply_grid_stack_changes(traceStack: Array[Array], grid: Array[Array]) -> void:
	for stackEntry: Array in traceStack:
		var tilePos: Vector2i = stackEntry[0]
		var tile: String = stackEntry[2][stackEntry[3]]
		grid[tilePos.y][tilePos.x] = tile

func backtrack(traceStack: Array[Array], tileMarks: Dictionary[Vector2i, String]) -> bool:
	while not traceStack.is_empty() and traceStack.back()[3] == traceStack.back()[2].size() - 1:
		tileMarks.erase(traceStack.back()[0])
		traceStack.pop_back()
	if traceStack.is_empty():
		return false
	var cur: Array = traceStack.back()
	cur[3] += 1
	tileMarks[cur[0]] = cur[2][cur[3]]
	return true

func start_tracing_grid(grid: Array, remainingCount: int) -> bool:
	var traceStack: Array[Array] = []
	var tileMarks: Dictionary[Vector2i, String] = {}
	var position: Vector2i = Vector2i.ONE
	var orientation: Vector2i = Vector2i.DOWN

	var iter: int = 0
	while true:
		if (iter % 1_000_000) == 0:
			print_log("iter " + str(iter))
			print_log("stack: " + str(traceStack.size()) + "/" + str(remainingCount))
		
		var failed: bool = false

		if position == Vector2i.ONE and not traceStack.is_empty():
			if traceStack.size() == remainingCount and is_grid_valid(grid, tileMarks):
				break
			failed = true # closed the loop, but wrong size or invalid
		else:
			var nextTilePos: Vector2i = position + orientation
			var tileGet: String = grid[nextTilePos.y][nextTilePos.x]
			if tileGet == "#":
				failed = true
			elif tileGet == ".":
				if tileMarks.has(nextTilePos):
					failed = true # self-intersection
				else:
					var nexts: Array[String] = get_possible_nexts(nextTilePos, orientation, grid, tileMarks)
					if nexts.is_empty():
						failed = true
					else:
						traceStack.append([nextTilePos, orientation, nexts, 0])
						tileMarks[nextTilePos] = nexts[0]
						position = nextTilePos
						orientation = nextOrientation[[orientation, nexts[0]]]
			elif is_connect(tileGet, orientation):
				position = nextTilePos
				orientation = nextOrientation[[orientation, tileGet]]
			else:
				failed = true

		if failed:
			if not backtrack(traceStack, tileMarks):
				return false # no solution
			var top: Array = traceStack.back()
			position = top[0]
			orientation = nextOrientation[[top[1], tileMarks[position]]]
		iter += 1
	apply_grid_stack_changes(traceStack, grid)
	return true

func solve2(input: String) -> Variant:
	var solution: int = 0
	
	var grid: Array[Array] = get_walled_grid(input)
	print_log("Got Walled Grid")
	
	var remainingCount: int = deduce_grid(grid)
	print_log("Deduced Grid")
	Helper.print_grid(grid)
	
	start_tracing_grid(grid, remainingCount)
	Helper.print_grid(grid)
	
	solution = evaluate_cost_of_grid(grid)
	print_log("Evaluated Cost of Grid")
	return solution
