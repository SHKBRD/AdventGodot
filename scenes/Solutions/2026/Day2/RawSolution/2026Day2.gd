extends Solution

func get_next_step_dist_sol1(startLetter: String, endLetter: String) -> int:
	var compareStr: String = "roygbvroygbv"
	var ind1: int = compareStr.find(startLetter)
	var ind2: int = compareStr.find(endLetter, ind1+1)
	return ind2-ind1

func solve1(input: String) -> Variant:
	var solution: int = 0
	var program: String = input.substr(0, input.length()-1)
	for ind: int in program.length():
		var prevLetter: String = program[ind-1] if ind != 0 else "r"
		solution += get_next_step_dist_sol1(prevLetter, program[ind])
	
	return solution

func solve2(input: String) -> Variant:
	var solution: int = 0
	var program: String = input.substr(0, input.length()-1)
	var colors: String = "roygbv"
	var colorCounts: Dictionary[String, int] = {}
	for color: String in colors:
		var colorCount: int = program.count(color)
		if colorCount == 0: continue
		colorCounts[color] = colorCount
	
	var colorLookup: String = colors + colors
	var focusLetter: String = "r"
	for colorCycle: int in colorCounts.size():
		# find next available, highest distance color
		var colorInd: int = colorLookup.find(focusLetter)
		var nextBestColorInd: int = colorInd + colors.length()
		while not colorCounts.has(colorLookup[nextBestColorInd]):
			nextBestColorInd -= 1
		var chosenLetter: String = colorLookup[nextBestColorInd]
		
		# first step away from previous color is less than a whole cycle, rest are whole cycles
		var diff: int = nextBestColorInd-colorInd
		var totalMove: int = diff + ((colorCounts[chosenLetter]-1) * colors.length())
		solution += totalMove
		print_log(chosenLetter + " - " + str(diff) + " - " + colorLookup[nextBestColorInd])
		print_log(totalMove)
		
		# ignore the color going forward, all instructions used up
		colorCounts.erase(chosenLetter)
		focusLetter = chosenLetter
		
	print_log(colorCounts)
	
	return solution
