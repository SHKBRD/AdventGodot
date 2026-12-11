extends Solution

func get_password(seed: String, start: int, length: int, offset: int = 0) -> String:
	var assembleString: String = ""
	for charInd: int in length:
		var absolutePosition: int = start+charInd
		var lookupSquaredInd: int = start-(seed.length()-1)
		var lookupInd: int = floor(sqrt(lookupSquaredInd))+charInd+offset
		var lookupChar: String
		if lookupInd >= seed.length():
			lookupChar = get_password(seed, lookupInd, 1, charInd)
		else:
			lookupChar = seed[lookupInd]
		assembleString += lookupChar
	return assembleString
		

func get_lists_until(seedLength: int, until: int) -> Array[Array]:
	var assembleRangeMaps: Array[Array] = []
	var maxNumber: int = 0
	var iter: int = 0
	var iter2: int = 0
	while maxNumber < until:
		var startRange: Array = [iter,iter*2+1]
		var furthest: int = seedLength+(iter2+iter)
		var endRange: Array = [furthest,seedLength+(iter2-1)]
		var rangeMap: Array = [startRange, endRange]
		assembleRangeMaps.append(rangeMap)
		#print_log(rangeMap)
		maxNumber = furthest
		iter+=1
		iter2+=iter
	
	
	return assembleRangeMaps

func lookup_character_from_index(charInd: int, lookupMaps: Array[Array], seed: String) -> String:
	if charInd < seed.length():
		return seed[charInd]
	for lookupMap: Array in lookupMaps:
		if lookupMap[1][0] >= charInd:
			print(lookupMap, " ", charInd)
			
			return lookup_character_from_index(int(remap(charInd, lookupMap[1][0], lookupMap[1][1], lookupMap[0][0], lookupMap[0][1])), lookupMaps, seed)
	return ""

func solve1(input: String) -> Variant:
	var solution: String = ""
	var splitInput: PackedStringArray = input.split("\n", false)
	var seed: String = splitInput[0].split(": ")[1]
	var start: int = splitInput[1].split(": ")[1].to_int()
	var length: int = splitInput[2].split(": ")[1].to_int()
	var lookupMaps: Array[Array] = get_lists_until(seed.length(), start+length)
	
	var assembleString: String = ""
	for charInd: int in range(start, start+length):
		assembleString += lookup_character_from_index(charInd-1, lookupMaps, seed)
		print()
	
	#solution = get_password(seed, start, length)
	
	return assembleString

func solve2(input: String) -> Variant:
	var solution: String = ""
	var splitInput: PackedStringArray = input.split("\n", false)
	var seed: String = splitInput[0].split(": ")[1]
	var start: int = splitInput[1].split(": ")[1].to_int()
	start += 100_000_000_000_000
	var length: int = splitInput[2].split(": ")[1].to_int()
	
	var lookupMaps: Array[Array] = get_lists_until(seed.length(), start+length)
	
	var assembleString: String = ""
	for charInd: int in range(start, start+length):
		assembleString += lookup_character_from_index(charInd-1, lookupMaps, seed)
		print()
	
	#solution = get_password(seed, start, length)
	
	return assembleString
