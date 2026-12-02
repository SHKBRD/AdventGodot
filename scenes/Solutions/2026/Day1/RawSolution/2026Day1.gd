extends Solution

#func get_max_3_sol1(idRecord: Dictionary[String, int]) -> Array[String]:
	#var ids: Array[String] = idRecord.keys()
	#var scores: Array[String] = idRecord.values()
	#
	#var maxs: Array = [[ids[0], scores[0]], [ids[1], scores[1]], [ids[2], scores[2]]].sort()
	#for ind: int in range(3, idRecord.size()):
		#

func solve1(input: String) -> Variant:
	var solution: int = 1
	
	# map ids to their total counts
	var idRecord: Dictionary[String, int] = {}
	for id: String in input.split("\n", false):
		idRecord[id] = (idRecord[id]+1 if idRecord.has(id) else 1)
	
	print_log(idRecord)
	
	# map counts to a list of ids that appear that many times via an array
	# last elements in the array are the ones that appear the most 
	var ids: Array = idRecord.keys()
	var counts: Array = idRecord.values()
	var maxRecord: Array = []
	maxRecord.resize(counts.max()+1)
	for countInd: int in counts.size():
		var count: int = counts[countInd]
		if maxRecord[count] != null:
			maxRecord[count].append(ids[countInd])
		else:
			maxRecord[count] = [ids[countInd]]
	
	print_log(maxRecord)
	
	# go through the array backwards until 3 maxes appear
	var topNIds: int = 3
	var idsCounted: int = 0
	for countInd: int in range(maxRecord.size()-1, -1, -1):
		if maxRecord[countInd] == null or idsCounted == topNIds: continue
		for id: String in maxRecord[countInd]:
			if idsCounted == topNIds: continue
			solution *= id.to_int()
			print_log(id)
			idsCounted += 1
	
	return solution

func solve2(input: String) -> Variant:
	var solution: int = 1
	
	# map ids to their total counts
	var idRecord: Dictionary[String, int] = {}
	for id: String in input.split("\n", false):
		idRecord[id] = (idRecord[id]+1 if idRecord.has(id) else 1)
	
	print_log(idRecord)
	
	# map counts to a list of ids that appear that many times via an array
	# last elements in the array are the ones that appear the most 
	var ids: Array = idRecord.keys()
	var counts: Array = idRecord.values()
	var maxRecord: Array = []
	maxRecord.resize(counts.max()+1)
	for countInd: int in counts.size():
		var count: int = counts[countInd]
		if maxRecord[count] != null:
			maxRecord[count].append(ids[countInd])
		else:
			maxRecord[count] = [ids[countInd]]
	
	print_log(maxRecord)
	
	# go through the array backwards until 3 maxes appear
	var topNIds: int = 3
	var idsCounted: int = 0
	for countInd: int in range(0, maxRecord.size()):
		if maxRecord[countInd] == null or idsCounted == topNIds: continue
		for id: String in maxRecord[countInd]:
			if idsCounted == topNIds: continue
			solution *= id.to_int()
			print_log(id)
			idsCounted += 1
	
	return solution
