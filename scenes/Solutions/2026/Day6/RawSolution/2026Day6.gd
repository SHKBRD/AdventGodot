extends Solution

func get_grid_graph(input: String) -> Dictionary[int, Array]:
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
	return graphDict

func get_grid_from_graph(graphDict) -> Array[Array]:
	var nodeArray: Array[Array] = []
	
	var sideLength: int = sqrt(graphDict.keys().size())
	print("sidelength: " + str(sideLength))
	
	for x: int in sideLength:
		var row: Array = []
		row.resize(sideLength)
		row.fill(0)
		nodeArray.append(row)
	
	var chosenCorner: int = -1
	for node: int in graphDict.keys():
		if graphDict[node].size() == 2:
			chosenCorner = node
	
	# first row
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
	
	# following rows
	for row: int in sideLength-1:
		for col: int in sideLength:
			var possibleEdges: Array = graphDict[nodeArray[row][col]]
			if row > 0: possibleEdges.erase(nodeArray[row-1][col])
			if col > 0: possibleEdges.erase(nodeArray[row][col-1])
			if col < sideLength-1: possibleEdges.erase(nodeArray[row][col+1])
			assert(possibleEdges.size()==1, "edgecandidatess=="+str(possibleEdges.size()))
			nodeArray[row+1][col] = possibleEdges[0]
	return nodeArray

func get_id_positions(nodeArray: Array[Array]) -> Dictionary[int, Vector2i]:
	var positions: Dictionary[int, Vector2i] = {}
	for row: int in nodeArray.size():
		for col: int in nodeArray[0].size():
			positions[nodeArray[row][col]] = Vector2i(col, row)
	return positions

func solve1(input: String) -> Variant:
	var solution: int = 0
	var graphDict: Dictionary[int, Array] = get_grid_graph(input)
	var nodeArray: Array[Array] = get_grid_from_graph(graphDict)
	solution = nodeArray[nodeArray.size()/2][nodeArray.size()/2]
	
	#Helper.print_grid(nodeArray)
	
	return solution

func solve2(input: String) -> Variant:
	var graphDict: Dictionary[int, Array] = get_grid_graph(input)
	var nodeArray: Array[Array] = get_grid_from_graph(graphDict)
	var nodePositions: Dictionary[int, Vector2i] = get_id_positions(nodeArray)
	
	var reals: Array[Vector2i] = [Vector2i(47,30), Vector2i(29,59), Vector2i(56,35)]
	#var realsSample: Array[Vector2i] = [Vector2i(11,20), Vector2i(10,22), Vector2i(12,20)]
	var realsDiffs: Array[Vector2i] = [reals[0]-reals[1], reals[1]-reals[2], reals[0]-reals[2]]
	var realsDiffsSigns: Array = realsDiffs.map(func(v:Vector2i):return v.sign())
	var graphs: Array[Vector2i] = [nodePositions[1], nodePositions[2], nodePositions[3]]
	
	# manually flip and rotate the graph node positions until differences between nodes line up with "real" positions
	var flip: bool = false
	var rotateClockwiseXTimes: int = -1
	var translatePosition: Vector2i = Vector2i(0,0)
	
	print("wannacompare: " + str(realsDiffsSigns))
	print("testing: ")
	var manipGraphs: Array
	for flipCheck: int in range(0,2):
		manipGraphs = graphs.duplicate()
		if flipCheck==1:
			manipGraphs = manipGraphs.map(func(v:Vector2i):return v*Vector2i(-1,1))
			flip = true
		for rotCheck: int in range(0,4):
			var graphDiff: Array[Vector2i] = [manipGraphs[0]-manipGraphs[1], manipGraphs[1]-manipGraphs[2], manipGraphs[0]-manipGraphs[2]]
			var rotDiffSigns: Array = graphDiff.map(func(v:Vector2i):return v.sign())
			print(rotDiffSigns)
			if realsDiffsSigns==rotDiffSigns:
				rotateClockwiseXTimes = rotCheck
				translatePosition = reals[0]-manipGraphs[0]
				break
			
			# rotate
			manipGraphs = manipGraphs.map(func(v:Vector2i):return Vector2i(v.y,-v.x))
		if rotateClockwiseXTimes!=-1:break
	
	# apply discovered rotations and translations
	var chosenNodeInt: int = 2026
	var queryNode: Vector2i = nodePositions[chosenNodeInt]
	if flip: queryNode*=Vector2i(-1,1)
	for i: int in range(rotateClockwiseXTimes):
		queryNode = Vector2i(queryNode.y, -queryNode.x)
	queryNode+=translatePosition
	
	
	print(reals)
	print(graphs)
	return str(queryNode.x)+","+str(queryNode.y)
