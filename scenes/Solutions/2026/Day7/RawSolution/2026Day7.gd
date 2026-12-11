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
	var instructions: Array = [[], [], []]
	
	for line: String in input.split("\n", false):
		var nodes: Array[String] = []
		var position: Vector2 = Vector2.ZERO
		
		var focusChar: String = line.substr(0, line.find(" "))
		
		if line.contains(" at "):
			var coords: PackedStringArray = line.split(" ", false)[3].split(",")
			position = Vector2(coords[0].to_int(), coords[1].to_int())
			nodes.append(focusChar)
			
		elif line.contains(" from "):
			var lineSplit: PackedStringArray = line.split(" ", false)
			var coords: PackedStringArray = lineSplit[2].split(",")
			
			var x: int = coords[0].to_int() if coords[0].is_valid_int() else coords[0].substr(1).to_int()
			var y: int = coords[1].to_int() if coords[1].is_valid_int() else coords[1].substr(1).to_int()
			
			position = Vector2(x, y)
			nodes.append_array([focusChar, lineSplit[4]])
			
		elif line.contains(" between "):
			var lineSplit: PackedStringArray = line.split(" ", false)
			nodes.append_array([focusChar, lineSplit[3], lineSplit[5]])
			
		else:
			push_error("Unrecognized instruction: " + line)
			continue
		
		instructions[nodes.size() - 1].append([nodes, position])
	
	return instructions

func get_p2_indeces(lookup: Array) -> Dictionary[String, int]:
	var nodeInds: Dictionary[String, int] = {}
	for instr: Array in lookup[0] + lookup[1] + lookup[2]:
		for node: String in instr[0]:
			if not nodeInds.has(node): nodeInds[node] = nodeInds.size()
	return nodeInds

func get_closest_row_to_1(mat: Helper.Matrix, colInd: int, startRow: int) -> int:
	var minNum = INF
	var minInd: int = -1
	for rowInd: int in range(startRow, mat.mtx.size()):
		var colVal = mat.mtx[rowInd][colInd]
		if abs(colVal) < 1e-9: continue
		if abs(colVal) < abs(minNum): 
			minNum = colVal
			minInd = rowInd
	return minInd

func build_matrix(lookup: Array, nodeIndeces: Dictionary[String, int]) -> Helper.Matrix:
	var allInstrs: Array = lookup[0]+lookup[1]+lookup[2]
	var solveMatrix: Helper.Matrix = Helper.Matrix.new(allInstrs.size(), nodeIndeces.size()+1)
	
	for instrInd: int in allInstrs.size():
		var instr: Array = allInstrs[instrInd]
		match instr[0].size():
			1:
				var node1: String = instr[0][0]
				solveMatrix.mtx[instrInd][nodeIndeces[node1]] = 1.0
				solveMatrix.mtx[instrInd][nodeIndeces.size()] = instr[1]
			2:
				var node1: String = instr[0][0]
				var node2: String = instr[0][1]
				solveMatrix.mtx[instrInd][nodeIndeces[node1]] = 1.0
				solveMatrix.mtx[instrInd][nodeIndeces[node2]] = -1.0
				solveMatrix.mtx[instrInd][nodeIndeces.size()] = instr[1]
			3:
				var node1: String = instr[0][0]
				var node2: String = instr[0][1]
				var node3: String = instr[0][2]
				solveMatrix.mtx[instrInd][nodeIndeces[node1]] = 2.0
				solveMatrix.mtx[instrInd][nodeIndeces[node2]] = -1.0
				solveMatrix.mtx[instrInd][nodeIndeces[node3]] = -1.0
				solveMatrix.mtx[instrInd][nodeIndeces.size()] = Vector2.ZERO
	return solveMatrix

func get_unit_row_based_on_column(targetRow: Array, focusColumn: int) -> Array:
	if targetRow[focusColumn] == 0: push_error("cannot normalize 0 columned row")
	if targetRow[focusColumn] == 1: return targetRow
	var scale = 1 / targetRow[focusColumn]
	return targetRow.map(func(n):return n*scale)

func normalize_row_on_column(targetRow: Array, unitRow: Array, focusColumn: int) -> Array:
	var scale = targetRow[focusColumn]
	var offsetRow: Array = unitRow.map(func(n):return n*scale)
	var assembleRow: Array = []
	for colInd: int in targetRow.size():
		assembleRow.append(targetRow[colInd]-offsetRow[colInd])
	return assembleRow

func resolve_matrix_downwards(matrix: Helper.Matrix) -> Array[int]:
	var pivotCols: Array[int] = []
	var pivotRow: int = 0
	for colInd: int in matrix.mtx[0].size()-1:
		if pivotRow >= matrix.mtx.size(): break
		var focusRowInd: int = get_closest_row_to_1(matrix, colInd, pivotRow)
		if focusRowInd == -1: continue
		var normRow: Array = get_unit_row_based_on_column(matrix.mtx.pop_at(focusRowInd), colInd)
		
		matrix.mtx.insert(pivotRow, normRow)
		for remainingRow: int in range(pivotRow+1, matrix.mtx.size()):
			if abs(matrix.mtx[remainingRow][colInd]) > 1e-9:
				matrix.mtx[remainingRow] = normalize_row_on_column(matrix.mtx[remainingRow], normRow, colInd)
		pivotCols.append(colInd)
		pivotRow += 1
	return pivotCols

func zero_out_row(targetRow: Array, unitRow: Array, colInd: int) -> Array:
	var scale: float = targetRow[colInd]
	if abs(scale) < 1e-9: return targetRow
	var manipRow: Array = []
	for i: int in targetRow.size():
		manipRow.append(targetRow[i] - unitRow[i]*scale)
	return manipRow
	

func resolve_matrix_upwards(matrix: Helper.Matrix, pivotCols: Array[int]) -> void:
	for focusRowInd: int in range(matrix.mtx.size()-1, -1, -1):
		var focusRow: Array = matrix.mtx[focusRowInd]
		var pivotCol: int = pivotCols[focusRowInd]
		for adjustRowInd: int in range(0, focusRowInd):
			matrix.mtx[adjustRowInd] = zero_out_row(matrix.mtx[adjustRowInd], focusRow, pivotCol)

func solve2(input: String) -> Variant:
	var solution: String = ""
	var lookup: Array = get_p2_instructions(input)
	var nodeIndeces: Dictionary[String, int] = get_p2_indeces(lookup)
	var solveMatrix: Helper.Matrix = build_matrix(lookup, nodeIndeces)
	print(nodeIndeces)
	#for row in solveMatrix.mtx:
	#	print(row)
	#print()
	var pivotCols: Array[int] = resolve_matrix_downwards(solveMatrix)
	#for row in solveMatrix.mtx:
	#	print(row)
	#print()
	resolve_matrix_upwards(solveMatrix, pivotCols)
	#for row in solveMatrix.mtx:
	#	print(row)
	
	var shovelRow: int = pivotCols.find(nodeIndeces["X"])
	if shovelRow == -1:
		push_error("SHOVEL is not determined")
		return ""
	var shovelPos: Vector2 = solveMatrix.mtx[shovelRow].back()
	solution = str(str(int(shovelPos.x)) + "," + str(int(shovelPos.y)))
	return solution
