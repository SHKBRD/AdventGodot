extends Solution

class UnionFind extends RefCounted:
	var strLookup: Dictionary[String, int]
	var nodeGroupToLocation: Array
	var parent: PackedInt32Array
	var rank: PackedInt32Array
	var count: int

	func _init(strs: Dictionary[String, int]) -> void:
		strLookup = strs
		count = strs.size()
		parent.resize(strs.size())
		rank.resize(strs.size())
		rank.fill(0)
		nodeGroupToLocation.resize(strs.size())
		nodeGroupToLocation.fill(null)
		for i in range(strs.size()):
			parent[i] = i

	func find(i: int) -> int:
		if parent[i] != i:
			parent[i] = find(parent[i])
		return parent[i]
	
	func find_str(string: String) -> int:
		return find(strLookup[string])

	func union(i: int, j: int) -> bool:
		var root_i: int = find(i)
		var root_j: int = find(j)
		
		if root_i == root_j:
			return false
			
		if rank[root_i] < rank[root_j]:
			parent[root_i] = root_j
		elif rank[root_i] > rank[root_j]:
			parent[root_j] = root_i
		else:
			parent[root_j] = root_i
			rank[root_i] += 1
			
		count -= 1
		return true
	
	func union_str(str1: String, str2: String) -> bool:
		return union(strLookup[str1], strLookup[str2])

	func connected(i: int, j: int) -> bool:
		return find(i) == find(j)
	
	func connected_str(str1: String, str2: String) -> bool:
		return connected(strLookup[str1], strLookup[str2])

	func get_count() -> int:
		return count
	
	func get_union_set(string: String) -> Array[String]:
		var unionSet: Array[String] = []
		var targetUnionID: int = find_str(string)
		for node: String in strLookup:
			if find_str(node) == targetUnionID:
				unionSet.append(node)
		return unionSet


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

func attempt_instruction_evaluation(instruction: Array, evaluatedLocations: Dictionary[String, Vector2i], shareds: UnionFind) -> bool:
	var evaluateds: Array = instruction[0].map(func(n:String):return evaluatedLocations.has(n))
	var evalCount: int = evaluateds.count(true)
	if evalCount == instruction[0].size(): return true
	if (evalCount == (instruction[0].size()-1)):
		var editVal: int
		match instruction[0].size():
			2:
				if evaluateds[1]:
					editVal = 0
					evaluatedLocations[instruction[0][editVal]] = evaluatedLocations[instruction[0][1]]+instruction[1]
				else:
					editVal = 1
					evaluatedLocations[instruction[0][editVal]] = evaluatedLocations[instruction[0][0]]-instruction[1]
			3:
				if not evaluateds[0]:
					editVal = 0
					var pos1: Vector2i = evaluatedLocations[instruction[0][1]]
					var pos2: Vector2i = evaluatedLocations[instruction[0][2]]
					evaluatedLocations[instruction[0][editVal]] = (pos1+pos2)/2
				elif not evaluateds[1]:
					editVal = 1
					var pos1: Vector2i = evaluatedLocations[instruction[0][0]]
					var pos2: Vector2i = evaluatedLocations[instruction[0][2]]
					evaluatedLocations[instruction[0][editVal]] = pos1-(pos2-pos1)
				elif not evaluateds[2]:
					editVal = 2
					var pos1: Vector2i = evaluatedLocations[instruction[0][0]]
					var pos2: Vector2i = evaluatedLocations[instruction[0][1]]
					evaluatedLocations[instruction[0][editVal]] = pos1+(pos1-pos2)
		print(editVal)
	else:
		return false
	return true

func get_p2_indeces(lookup: Array) -> Dictionary[String, int]:
	var nodeInds: Dictionary[String, int] = {}
	for instr: Array in lookup[1] + lookup[2]:
		for node: String in instr[0]:
			if not nodeInds.has(node): nodeInds[node] = nodeInds.size()
	return nodeInds

func resolve_ats(lookup: Array, evaluatedLocations: Dictionary[String, Vector2i]) -> void:
	var ind: int = 0
	while ind < lookup.size():
		var instruction: Array = lookup[ind]
		if instruction[0].size()==1:
			evaluatedLocations[instruction[0][0]] = instruction[1]
			lookup.pop_at(ind)
			ind -= 1
		ind += 1

func get_uncommon_items(arr1: Array, arr2: Array) -> Array:
	var only_in_1: Array = arr1.filter(func(item): return not arr2.has(item))
	var only_in_2: Array = arr2.filter(func(item): return not arr1.has(item))
	return only_in_1 + only_in_2

func resolve_equivs(lookup: Array, evaluatedLocations: Dictionary[String, Vector2i], shareds: UnionFind) -> void:
	var betweenLookup: Array = lookup[2]
	for lookup1: Array in betweenLookup:
		#print(lookup1)
		var lookup1UnionRepresentation: Array = lookup1[0].map(func(s:String): return shareds.find_str(s))
		for lookup2Ind: int in range(1, betweenLookup.size()): 
			var lookup2: Array = betweenLookup[lookup2Ind]
			var lookup2UnionRepresentation: Array = lookup2[0].map(func(s:String): return shareds.find_str(s))
			var commons: Array = []
			var commonCount: int = 0
			var uniqueTerms: Dictionary[int, bool] = {}
			for elementInd: int in lookup1UnionRepresentation.size():
				uniqueTerms[lookup1UnionRepresentation[elementInd]]=true
				uniqueTerms[lookup2UnionRepresentation[elementInd]]=true
				
			var uniqueTermsCount: int = uniqueTerms.size()
			
			match uniqueTermsCount:
				2,3:
					var mergeInds: Array = lookup1UnionRepresentation+lookup2UnionRepresentation
					for ind: int in mergeInds.size()-1:
						shareds.union(mergeInds[ind], mergeInds[ind+1])
				4:
					var rh1: Array = lookup1UnionRepresentation.slice(1)
					var rh2: Array = lookup2UnionRepresentation.slice(1)
					var connectUncommonCondition: bool
					# connect all only if left side has 1+right side has 1, or if right side has 2
					if lookup1UnionRepresentation[0] == lookup2UnionRepresentation[0]:
						connectUncommonCondition = rh1[0] in rh2 or rh1[1] in rh2
					else:
						connectUncommonCondition = rh1[0] in rh2 and rh1[1] in rh2
					if connectUncommonCondition:
						var connectUnionInds: Array = get_uncommon_items(lookup1UnionRepresentation, lookup2UnionRepresentation)
						shareds.union(connectUnionInds[0], connectUnionInds[1])
				5:
					# too many terms for now...
					pass
				6:
					# too many terms for now...
					pass
	var fromLookup: Array = lookup[1]
	for lookup1: Array in fromLookup:
		#print(lookup1)
		for lookup2Ind: int in range(1, betweenLookup.size()): 
			var lookup2: Array = betweenLookup[lookup2Ind]
			var lookup2UnionRepresentation: Array = lookup2[0].map(func(s:String): return shareds.find_str(s))
			

func instruction_evaluation_pass(lookup: Array, evaluatedLocations: Dictionary[String, Vector2i], shareds: UnionFind) -> void:
	var ind: int = 0
	while ind < lookup[1].size():
		var instruction: Array = lookup[1][ind]
		attempt_instruction_evaluation(instruction, evaluatedLocations, shareds)
		ind += 1
	ind = 0
	while ind < lookup[2].size():
		var instruction: Array = lookup[2][ind]
		attempt_instruction_evaluation(instruction, evaluatedLocations, shareds)
		ind += 1

func update_shared_locations(evaluatedLocations: Dictionary[String, Vector2i], shareds: UnionFind) -> void:
	for node: String in evaluatedLocations:
		var unionGroupID: int = shareds.find_str(node)
		if shareds.nodeGroupToLocation[unionGroupID] == null:
			if evaluatedLocations.has(node):
				shareds.nodeGroupToLocation[unionGroupID] = evaluatedLocations[node]
	for node: String in shareds.strLookup:
		var root: int = shareds.find_str(node)
		if shareds.nodeGroupToLocation[root] != null:
			evaluatedLocations[node] = shareds.nodeGroupToLocation[root]
		elif evaluatedLocations.has(node):
			shareds.nodeGroupToLocation[root] = evaluatedLocations[node]
				

func solve2(input: String) -> Variant:
	var solution: String = ""
	var lookup: Array = get_p2_instructions(input)
	var nodeIndeces: Dictionary[String, int] = get_p2_indeces(lookup)
	var nodeUnionFind: UnionFind = UnionFind.new(nodeIndeces)
	
	var evaluatedLocations: Dictionary[String, Vector2i] = {}
	resolve_ats(lookup[0], evaluatedLocations)
	
	while not evaluatedLocations.has("SHOVEL"):
		print(evaluatedLocations.size())
		resolve_equivs(lookup, evaluatedLocations, nodeUnionFind)
		update_shared_locations(evaluatedLocations, nodeUnionFind)
		instruction_evaluation_pass(lookup, evaluatedLocations, nodeUnionFind)
	
	var xPosition: Vector2i = evaluatedLocations["SHOVEL"]
	solution = str(xPosition.x) + "," + str(xPosition.y)
	#Helper.print_dict(lookup)
	
	return solution
