extends Solution

func build_lookup(input: String) -> Dictionary[String, Array]:
	var lookup: Dictionary[String, Array] = {}
	for line: String in input.split("\n", false):
		var focusChar: String = line.substr(0, line.find(" "))
		if line.contains(" at "):
			var coords: Array = line.split(" ", false)[3].split(",")
			#print(coords)
			lookup[focusChar] = ["A", coords[0].to_int(), coords[1].to_int()]
		elif line.contains(" from "):
			var lineSplit: PackedStringArray = line.split(" ")
			var nums: PackedStringArray = lineSplit[2].split(",")
			var num1: int = nums[0].to_int() if nums[0].is_valid_int() else nums[0].substr(1).to_int()
			var num2: int = nums[1].to_int() if nums[1].is_valid_int() else nums[1].substr(1).to_int()
			lookup[focusChar] = ["F", num1, num2, lineSplit[4]]
		elif line.contains(" between "):
			var lineSplit: PackedStringArray = line.split(" ")
			lookup[focusChar] = ["B", lineSplit[3], lineSplit[5]]
	return lookup

func rely_on_lookup(lookup: Dictionary[String, Array]) -> Dictionary[String, Array]:
	var relyLookup: Dictionary[String, Array] = {}
	for node: String in lookup:
		var lookupArr: Array = lookup[node]
		match lookupArr[0]:
			"B":
				if relyLookup.has(lookupArr[1]): relyLookup[lookupArr[1]].append(node)
				else: relyLookup[lookupArr[1]] = [node]
				if relyLookup.has(lookupArr[2]): relyLookup[lookupArr[2]].append(node)
				else: relyLookup[lookupArr[2]] = [node]
			"F":
				if relyLookup.has(lookupArr[3]): relyLookup[lookupArr[3]].append(node)
				else: relyLookup[lookupArr[3]] = [node]
	return relyLookup
	

func evaluate_position(target: String, lookup: Dictionary[String, Array], relylookup: Dictionary[String, Array]) -> Vector2i:
	var lookupArr: Array = lookup[target]
	match lookupArr[0]:
		"A":
			return Vector2i(lookupArr[1], lookupArr[2])
		"B":
			var pos1: Vector2i = evaluate_position(lookupArr[1], lookup, relylookup)
			var pos2: Vector2i = evaluate_position(lookupArr[2], lookup, relylookup)
			var pos: Vector2i = (pos1+pos2)/2
			lookup[target] = ["A", pos.x, pos.y]
			return pos
		"F":
			var pos: Vector2i = Vector2i(lookupArr[1], lookupArr[2]) + evaluate_position(lookupArr[3], lookup, relylookup)
			lookup[target] = ["A", pos.x, pos.y]
			return pos
		"_":
			print_log("Error! Position unevaluatable!")
			return Vector2i(-1, -1)
	return Vector2i(-1, -1)

func solve1(input: String) -> Variant:
	var lookup: Dictionary[String, Array] = build_lookup(input)
	
	var shovelPosition: Vector2i = evaluate_position("SHOVEL", lookup, {})
	var solution: String = str(shovelPosition.x) + "," + str(shovelPosition.y)
	#Helper.print_dict(lookup)
	
	return solution

func solve2(input: String) -> Variant:
	var solution: String = ""
	var lookup: Dictionary[String, Array] = build_lookup(input)
	var relyLookup: Dictionary[String, Array] = rely_on_lookup(lookup)
	Helper.print_dict(relyLookup)
	
	var xPosition: Vector2i = evaluate_position("X", lookup, relyLookup)
	#var solution: String = str(shovelPosition.x) + "," + str(shovelPosition.y)
	#Helper.print_dict(lookup)
	
	return solution
