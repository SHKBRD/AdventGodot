extends Solution

func build_lookup(input: String) -> Dictionary[String, Array]:
	var lookup: Dictionary[String, Array] = {}
	for line: String in input.split("\n", false):
		
		var focusChar: String = line.substr(0, line.find(" "))
		if not lookup.has(focusChar): lookup[focusChar] = []
		if line.contains(" at "):
			var coords: Array = line.split(" ", false)[3].split(",")
			#print(coords)
			lookup[focusChar].append(["A", coords[0].to_int(), coords[1].to_int()])
		elif line.contains(" from "):
			var lineSplit: PackedStringArray = line.split(" ")
			var nums: PackedStringArray = lineSplit[2].split(",")
			var num1: int = nums[0].to_int() if nums[0].is_valid_int() else nums[0].substr(1).to_int()
			var num2: int = nums[1].to_int() if nums[1].is_valid_int() else nums[1].substr(1).to_int()
			lookup[focusChar].append(["F", num1, num2, lineSplit[4]])
		elif line.contains(" between "):
			var lineSplit: PackedStringArray = line.split(" ")
			lookup[focusChar].append(["B", lineSplit[3], lineSplit[5]])
	return lookup

func evaluate_position_p1(target: String, lookup: Dictionary[String, Array]) -> Vector2i:
	var lookupArr: Array = lookup[target][0]
	match lookupArr[0]:
		"A":
			return Vector2i(lookupArr[1], lookupArr[2])
		"B":
			var pos1: Vector2i = evaluate_position_p1(lookupArr[1], lookup)
			var pos2: Vector2i = evaluate_position_p1(lookupArr[2], lookup)
			var pos: Vector2i = (pos1+pos2)/2
			lookup[target] = ["A", pos.x, pos.y]
			return pos
		"F":
			var pos: Vector2i = Vector2i(lookupArr[1], lookupArr[2]) + evaluate_position_p1(lookupArr[3], lookup)
			lookup[target] = ["A", pos.x, pos.y]
			return pos
		"_":
			print_log("Error! Position unevaluatable!")
			return Vector2i(-1, -1)
	return Vector2i(-1, -1)

func solve1(input: String) -> Variant:
	var lookup: Dictionary[String, Array] = build_lookup(input)
	
	var shovelPosition: Vector2i = evaluate_position_p1("SHOVEL", lookup)
	var solution: String = str(shovelPosition.x) + "," + str(shovelPosition.y)
	#Helper.print_dict(lookup)
	
	return solution
#[[[nodes], Vector2i]]
func get_p2_instructions(input: String) -> Array:
	var instructions: Array = [[],[],[]]
	for line: String in input.split("\n", false):
		var nodes: Array[String] = []
		var position: Vector2i = Vector2.ZERO
		var lineSplit: PackedStringArray = line.split(" ", false)
		match lineSplit.size():
			# is at
			4:
				nodes.append(lineSplit[0])
				var posSplit: PackedStringArray = lineSplit[3].split(",")
				position = Vector2i(posSplit[0].to_int(), posSplit[1].to_int())
			# is from
			5:
				nodes.append_array([lineSplit[0], lineSplit[4]])
				var posSplit: PackedStringArray = lineSplit[2].split(",")
				var x: int = posSplit[0].to_int() if posSplit[0].is_valid_int() else posSplit[0].substr(1).to_int()
				var y: int = posSplit[1].to_int() if posSplit[1].is_valid_int() else posSplit[1].substr(1).to_int()
				position = Vector2i(x, y)
			#is between
			6:
				nodes.append_array([lineSplit[0], lineSplit[3], lineSplit[5]])
		instructions[lineSplit.size()-4].append([nodes, position])
	return instructions

func get_p2_indeces(lookup: Array) -> Dictionary[String, int]:
	var nodeInds: Dictionary[String, int] = {}
	for instr: Array in lookup[1] + lookup[2]:
		for node: String in instr[0]:
			if not nodeInds.has(node): nodeInds[node] = nodeInds.size()
	return nodeInds

func solve2(input: String) -> Variant:
	var solution: String = ""
	var lookup: Array = get_p2_instructions(input)
	var nodeIndeces: Dictionary[String, int] = get_p2_indeces(lookup)
	
	var solveMatrix: Helper.Matrix = Helper.Matrix.new(lookup.size(), nodeIndeces.size()+1)
	for instrInd: int in lookup.size():
		var instr: Array = lookup[instrInd]
		match instr[0].size():
			1:
				var node1: String = instr[0][0]
				solveMatrix.mtx[instrInd][nodeIndeces[node1]] = 1
				solveMatrix.mtx[instrInd][nodeIndeces.size()] = instr[1]
			2:
				var node1: String = instr[0][0]
				var node2: String = instr[0][1]
				solveMatrix.mtx[instrInd][nodeIndeces[node1]] = 1
				solveMatrix.mtx[instrInd][nodeIndeces[node2]] = -1
				solveMatrix.mtx[instrInd][nodeIndeces.size()] = instr[1]
			3:
				var node1: String = instr[0][0]
				var node2: String = instr[0][1]
				var node3: String = instr[0][2]
				solveMatrix.mtx[instrInd][nodeIndeces[node1]] = 2
				solveMatrix.mtx[instrInd][nodeIndeces[node2]] = -1
				solveMatrix.mtx[instrInd][nodeIndeces[node3]] = -1
				solveMatrix.mtx[instrInd][nodeIndeces.size()] = Vector2i.ZERO
	
	
	
	return solution
