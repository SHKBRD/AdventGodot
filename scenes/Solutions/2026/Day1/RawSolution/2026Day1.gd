extends Solution

# map ids to their total counts
func get_id_to_max_record(input: String) -> Dictionary[String, int]:
	var idRecord: Dictionary[String, int] = {}
	for id: String in input.split("\n", false):
		idRecord[id] = (idRecord[id]+1 if idRecord.has(id) else 1)
	return idRecord

# map counts to a list of ids that appear that many times via an array
# last elements in the array are the ones that appear the most, first elements appear the least
func get_max_to_id_record(idRecord: Dictionary[String, int]) -> Array:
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
	return maxRecord

# go through the array backwards until n maxes appear
func get_extreme_ids_product(maxRecord: Array, topNIds: int, scoreRange: Array = range(maxRecord.size()-1, -1, -1)) -> int:
	var product: int = 1
	var idsCounted: int = 0
	for countInd: int in scoreRange:
		if maxRecord[countInd] == null: continue
		elif idsCounted == topNIds: break
		
		for id: String in maxRecord[countInd]:
			if idsCounted == topNIds: break
			product *= id.to_int()
			print_log(id)
			idsCounted += 1
	return product

func solve1(input: String) -> Variant:
	var idRecord = get_id_to_max_record(input)
	print_log(idRecord)
	
	var maxRecord: Array = get_max_to_id_record(idRecord)
	print_log(maxRecord)
	
	
	return get_extreme_ids_product(maxRecord, 3)

func solve2(input: String) -> Variant:
	var idRecord = get_id_to_max_record(input)
	print_log(idRecord)
	
	var maxRecord: Array = get_max_to_id_record(idRecord)
	print_log(maxRecord)
	
	# today is how i learned godot's range() isn't a unique object. it's just some array ig
	return get_extreme_ids_product(maxRecord, 3, range(0, maxRecord.size()))
