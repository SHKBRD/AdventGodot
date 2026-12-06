extends Solution

func solve1(input: String) -> Variant:
	var solution: int = 0
	
	var instructions: PackedStringArray = input.split("\n", false)
	
	var graphDict: Dictionary[int, Array] = {}
	
	for instruction: String in instructions:
		var instrSplit: PackedStringArray = instruction.split("-", false)
		var connectionsSplit: PackedStringArray = instrSplit[1].split(",", false)
		var num1: int = instrSplit[0].to_int()
		if not graphDict.has(num1): graphDict[num1] = []
		for connection: String in connectionsSplit:
			var num2: int = connection.to_int()
			if not graphDict.has(num2): graphDict[num2] = []
			graphDict[num1].append(num2)
			graphDict[num2].append(num1)
	
	var sideLength: int = sqrt(graphDict.keys().size())
	print("sidelength: " + str(sideLength))
	var nodeArray: Array[Array] = []
	for x: int in sideLength:
		var row: Array = []
		row.resize(sideLength)
		row.fill(0)
		nodeArray.append(row)
	
	var chosenCorner: int = -1
	for node: int in graphDict.keys():
		if graphDict[node].size() == 2:
			chosenCorner = node
	
	var previousEdgeNode: int = chosenCorner
	var nextEdgeNode: int = graphDict[chosenCorner][0]
	nodeArray[0][0] = previousEdgeNode
	nodeArray[0][1] = nextEdgeNode
	var edgeCount: int = 2
	while edgeCount<sideLength:
		var nextConnections: Array = graphDict[nextEdgeNode].duplicate()
		nextConnections.erase(previousEdgeNode)
		previousEdgeNode = nextEdgeNode
		if graphDict[nextConnections[0]].size() < 4:
			nextEdgeNode = nextConnections[0]
		else:
			nextEdgeNode = nextConnections[1]
		nodeArray[0][edgeCount] = nextEdgeNode
		edgeCount+=1
	
	for row: int in sideLength-1:
		for col: int in sideLength:
			var possibleEdges: Array = graphDict[nodeArray[row][col]]
			if row > 0: possibleEdges.erase(nodeArray[row-1][col])
			if col > 0: possibleEdges.erase(nodeArray[row][col-1])
			if col < sideLength-1: possibleEdges.erase(nodeArray[row][col+1])
			assert(possibleEdges.size()==1, "edgecandidatess=="+str(possibleEdges.size()))
			nodeArray[row+1][col] = possibleEdges[0]
	
	solution = nodeArray[sideLength/2][sideLength/2]
	
	Helper.print_grid(nodeArray)
	
	
	return solution

func solve2(input: String) -> Variant:
	var solution: int = 0
	
	return solution
