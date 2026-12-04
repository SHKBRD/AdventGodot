extends Solution

func solve1(input: String) -> Variant:
	var solution: int = 0
	
	var inputGrid: PackedStringArray = input.split("\n")
	var xToYLookup: Array[Array] = []
	xToYLookup.resize(inputGrid[0].length())
	for i: int in xToYLookup.size():
		xToYLookup[i] = []
	
	var treeLookup: Dictionary[Vector2i, bool] = {}
	for rowInd: int in inputGrid.size():
		for colInd: int in inputGrid[rowInd].length():
			if inputGrid[rowInd][colInd] == "#": 
				treeLookup[Vector2i(colInd, rowInd)] = true
				xToYLookup[colInd].append(rowInd)
	
	# only check for squares leftward and downward, searching right+left/up+down results in duplicates
	# pick a tree, this will be our "top left" corner
	for tree: Vector2i in treeLookup:
		# look at trees below it on the same column
		for y: int in xToYLookup[tree.x]:
			if y <= tree.y: continue
			var squareLength: int = y-tree.y
			
			# check if:
			# square length doesn't go past edge
			if tree.x+squareLength < xToYLookup.size() and \
			# bottom right corner lines up
			treeLookup.has(Vector2i(tree.x+squareLength, y)) and \
			# top right corner lines up
			treeLookup.has(Vector2i(tree.x+squareLength, tree.y)): 
				solution+=1

	print_log(xToYLookup)
	
	return solution

func solve2(input: String) -> Variant:
	var solution: int = 0
	
	var inputGrid: PackedStringArray = input.split("\n")
	var xToYLookup: Array[Array] = []
	xToYLookup.resize(inputGrid[0].length())
	for i: int in xToYLookup.size():
		xToYLookup[i] = []
	
	var treeLookup: Dictionary[Vector2i, bool] = {}
	for rowInd: int in inputGrid.size():
		for colInd: int in inputGrid[rowInd].length():
			if inputGrid[rowInd][colInd] == "#": 
				treeLookup[Vector2i(colInd, rowInd)] = true
				xToYLookup[colInd].append(rowInd)
	
	# only check for squares leftward and downward, searching right+left/up+down results in duplicates
	# pick a tree, this will be our "top left" corner
	for tree: Vector2i in treeLookup.keys():
		# observe all of the trees on and to the right of this tree 
		# (must count trees on current column for regular squares)
		for focusX: int in range(tree.x, inputGrid[0].length()):
			var xOff: int = focusX-tree.x
			# look only for trees below this one
			for y: int in xToYLookup[focusX]:
				if y <= tree.y: continue
				var yOff: int = y-tree.y
				# true for all "rotated squares"
				var squareLength: int = xOff+yOff
			
				# check if:
				# square length doesn't go past edge
				if tree.x+squareLength < xToYLookup.size() and \
				# "bottom right" corner lines up
				treeLookup.has(Vector2i(tree.x+squareLength, y-xOff)) and \
				# "top right" corner lines up
				treeLookup.has(Vector2i(tree.x+squareLength-xOff, tree.y-xOff)):
					solution+=1
	
	print_log(xToYLookup)
	
	return solution
