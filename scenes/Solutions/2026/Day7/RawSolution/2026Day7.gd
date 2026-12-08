extends Solution

class P2Node:
	var name: String
	var isEvaluated: bool = false
	var evaluatedPos: Vector2i = Vector2i.ZERO
	var dependencies: Array[Array] = []
	var reliances: Dictionary[String, Array] = {}
	var dependenciesFulfilled: Array[Array] = []
	var reliancesFulfilled: Dictionary[String, Array] = {}
	func _init(newName: String) -> void:
		self.name = newName
	func _to_string() -> String:
		var assemble: String = ""
		assemble += "NODE ID: " + name + "\n"
		assemble += "Position" + (": " + str(evaluatedPos) if isEvaluated else " not evaluated!") + "\n"
		assemble += "Dependencies: " + str(dependencies) + " Fulfilled: " + str(dependenciesFulfilled) + "\n"
		assemble += "Reliances: " + str(reliances) + " Fulfilled: " + str(reliancesFulfilled) + "\n"
		return assemble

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

func build_from_instruction(nodeLookup: Dictionary[String, P2Node], selfNode: P2Node, nodeInstruction: Array) -> void:
	var id: String = selfNode.name
	match nodeInstruction[0]:
		"A": 
			selfNode.evaluatedPos = Vector2i(nodeInstruction[1], nodeInstruction[2])
			selfNode.isEvaluated = true
		"B":
			var dep1: String = nodeInstruction[1]
			var dep2: String = nodeInstruction[2]
			selfNode.dependencies.append([dep1, dep2])
			selfNode.dependenciesFulfilled.append([])
			
			var depNode1: P2Node
			var depNode2: P2Node
			if not nodeLookup.has(dep1): depNode1 = P2Node.new(dep1) 
			else: depNode1 = nodeLookup[dep1]
			if not nodeLookup.has(dep2): depNode2 = P2Node.new(dep2) 
			else: depNode2 = nodeLookup[dep2]
			depNode1.reliances[id] = [id, dep1, dep2]
			depNode1.reliancesFulfilled[id] = []
			depNode2.reliances[id] = [id, dep1, dep2]
			depNode2.reliancesFulfilled[id] = []
			nodeLookup[dep1] = depNode1
			nodeLookup[dep2] = depNode2
		"F":
			var dep1: String = nodeInstruction[3]
			selfNode.dependencies.append([dep1])
			selfNode.dependenciesFulfilled.append([])
			
			var depNode: P2Node
			if not nodeLookup.has(dep1): depNode = P2Node.new(dep1) 
			else: depNode = nodeLookup[dep1]
			depNode.reliances[id] = [id]
			nodeLookup[dep1] = depNode

func build_node_pool(lookup: Dictionary[String, Array]) -> Dictionary[String, P2Node]:
	var nodeLookup: Dictionary[String, P2Node] = {}
	for id: String in lookup:
		if id == "WHB":
			pass
		var selfNode: P2Node
		if not nodeLookup.has(id): selfNode = P2Node.new(id) 
		else: selfNode = nodeLookup[id]
		for nodeInstruction: Array in lookup[id]:
			build_from_instruction(nodeLookup, selfNode, nodeInstruction)
		nodeLookup[id] = selfNode
		
	return nodeLookup

func evaluate_dependencies(node: P2Node, nodeObjs: Dictionary[String, P2Node], tentEvals: Array[String]) -> void:
	for depInstr: int in node.dependencies.size():
		for dep: String in node.dependencies[depInstr]:
			var depObj: P2Node = nodeObjs[dep]
			if depObj.isEvaluated: continue
			for relianceNode: String in depObj.reliances:
				if dep in depObj.reliances[relianceNode]:
					depObj.reliancesFulfilled[relianceNode].append(dep)
					

func evaluate_reliances(node: P2Node, nodeObjs: Dictionary[String, P2Node]) -> void:
	pass

func evaluate_neighbors(node: P2Node, nodeObjs: Dictionary[String, P2Node]) -> void:
	#evaluate_dependencies(node, nodeObjs)
	evaluate_reliances(node, nodeObjs)

func solve1(input: String) -> Variant:
	var lookup: Dictionary[String, Array] = build_lookup(input)
	
	var shovelPosition: Vector2i = evaluate_position_p1("SHOVEL", lookup)
	var solution: String = str(shovelPosition.x) + "," + str(shovelPosition.y)
	#Helper.print_dict(lookup)
	
	return solution
#[[[nodes], Vector2i]]
func get_p2_instructions(input: String) -> Array:
	var instructions: Array = []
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
		instructions.append([nodes, position])
	return instructions

func attempt_instruction_evaluation(instruction: Array, evaluatedLocations: Dictionary[String, Vector2i]) -> bool:
	var evaluateds: Array = instruction[0].map(func(n:String):return evaluatedLocations.has(n))
	var evalCount: int = evaluateds.count(true)
	if evaluateds.size() == 3:
		if evalCount > 1:
			pass
	print(instruction[0])
	print(evaluateds)
	if evalCount == instruction[0].size(): return true
	if not (evalCount  >= (instruction[0].size()-1)): return false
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
	return true

func solve2(input: String) -> Variant:
	var solution: String = ""
	var lookup: Array = get_p2_instructions(input)
	var evaluatedLocations: Dictionary[String, Vector2i] = {}
	
	
	var ind: int = 0
	while ind < lookup.size():
		
		var instruction: Array = lookup[ind]
		if instruction[0].size()==1:
			evaluatedLocations[instruction[0][0]] = instruction[1]
			lookup.pop_at(ind)
			ind -= 1
		ind += 1
		
	
	
	var lookupSize: int = lookup.size()
	while not evaluatedLocations.has("X"):
		var prevSize: int = lookupSize
		ind = 0
		while ind < lookup.size():
			
			var instruction: Array = lookup[ind]
			if attempt_instruction_evaluation(instruction, evaluatedLocations):
				lookup.pop_at(ind)
				ind -= 1
			ind += 1
		lookupSize = lookup.size()
		if lookupSize==prevSize: break
	
	for instr: Array in lookup:
		print(instr)
		print(instr[0].map(func(i:String):return evaluatedLocations.has(i)))
		print()
	Helper.print_dict(evaluatedLocations)
	
	var xPosition: Vector2i = evaluatedLocations["X"]
	solution = str(xPosition.x) + "," + str(xPosition.y)
	#Helper.print_dict(lookup)
	
	return solution
