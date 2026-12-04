extends Solution

func solve1(input: String) -> Variant:
	var solution: int = 0
	
	var inputGrid: PackedStringArray = input.split("\n")
	
	var trees: Array[Vector2i] = []
	var xToYLookup: Array[Array] = []
	var yToXLookup: Array[Array] = []
	xToYLookup.resize(inputGrid[0].length())
	yToXLookup.resize(inputGrid.size())
	for i: int in xToYLookup.size():
		xToYLookup[i] = []
	for i: int in yToXLookup.size():
		yToXLookup[i] = []
	
	for rowInd: int in inputGrid.size():
		for colInd: int in inputGrid[rowInd].length():
			if inputGrid[rowInd][colInd] == "#": 
				trees.append(Vector2i(colInd, rowInd))
				xToYLookup[colInd].append(rowInd)
				yToXLookup[rowInd].append(colInd)
	
	# only check for squares leftward and downward, searching right+left/up+down results in duplicates
	# pick a tree, this will be our "top left" corner
	for tree: Vector2i in trees:
		# look at trees below it on the same column
		for y: int in xToYLookup[tree.x]:
			if y <= tree.y: continue
			var squareLength: int = y-tree.y
			
			# check if:
			# square length doesn't go past edge
			if tree.x+squareLength < xToYLookup.size() and \
			# bottom right corner lines up
			y in xToYLookup[tree.x+squareLength] and \
			# top right corner lines up
			tree.y in xToYLookup[tree.x+squareLength]: 
				solution+=1
	
	print_log(trees)
	print_log(xToYLookup)
	print_log(yToXLookup)
	print_log(trees.size())
	
	return solution

func solve2(input: String) -> Variant:
	var solution: int = 0
	
	var inputGrid: PackedStringArray = input.split("\n")
	
	var trees: Array[Vector2i] = []
	var xToYLookup: Array[Array] = []
	var yToXLookup: Array[Array] = []
	xToYLookup.resize(inputGrid[0].length())
	yToXLookup.resize(inputGrid.size())
	for i: int in xToYLookup.size():
		xToYLookup[i] = []
	for i: int in yToXLookup.size():
		yToXLookup[i] = []
	
	for rowInd: int in inputGrid.size():
		for colInd: int in inputGrid[rowInd].length():
			if inputGrid[rowInd][colInd] == "#": 
				trees.append(Vector2i(colInd, rowInd))
				xToYLookup[colInd].append(rowInd)
				yToXLookup[rowInd].append(colInd)
	
	# only check for squares leftward and downward, searching right+left/up+down results in duplicates
	# pick a tree, this will be our "top left" corner
	for tree: Vector2i in trees:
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
				y-xOff in xToYLookup[tree.x+squareLength] and \
				# "top right" corner lines up
				tree.y-xOff in xToYLookup[tree.x+squareLength-xOff]: 
					solution+=1
	
	print_log(trees)
	print_log(xToYLookup)
	print_log(yToXLookup)
	print_log(trees.size())
	
	return solution
