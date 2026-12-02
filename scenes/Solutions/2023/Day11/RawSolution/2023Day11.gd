extends Solution

func translate_galaxy_sol1(galaxy: Vector2i, xTrans: Dictionary[int, int], yTrans: Dictionary[int, int]) -> Vector2i:
	var transGalaxy: Vector2i = Vector2i()
	transGalaxy.x = xTrans[galaxy.x]
	transGalaxy.y = yTrans[galaxy.y]
	return transGalaxy

func mark_galaxies(rowArr: PackedStringArray, galaxyList: Array[Vector2i], xMarks: Array[bool], yMarks: Array[bool]) -> void:
	for rowInd: int in rowArr.size():
		var row: String = rowArr[rowInd]
		for colInd: int in row.length():
			var focus_char = row[colInd]
			if focus_char == "#":
				galaxyList.append(Vector2i(colInd, rowInd))
				xMarks[colInd] = true
				yMarks[rowInd] = true

func build_translation_dicts(xMarks: Array[bool], yMarks: Array[bool], xDict: Dictionary[int, int], yDict: Dictionary[int, int], scale: int = 2) -> void:
	var xTrack: int = 0
	for col: int in xMarks.size():
		xDict[col] = xTrack
		if not xMarks[col]: xTrack += scale-1
		xTrack += 1
	var yTrack: int = 0
	for row: int in yMarks.size():
		yDict[row] = yTrack
		if not yMarks[row]: yTrack += scale-1
		yTrack += 1
	print_log(xDict)
	print_log(yDict)

func get_translated_distances(galaxies: Array[Vector2i], xTranslationDict: Dictionary[int, int], yTranslationDict: Dictionary[int, int]) -> int:
	var distance: int = 0
	for galaxyInd: int in galaxies.size():
		var g1: Vector2i = galaxies[galaxyInd]
		var translatedG1: Vector2i = translate_galaxy_sol1(g1, xTranslationDict, yTranslationDict)
		for subGalaxyInd: int in range(galaxyInd+1, galaxies.size()):
			var g2: Vector2i = galaxies[subGalaxyInd]
			var translatedG2: Vector2i = translate_galaxy_sol1(g2, xTranslationDict, yTranslationDict)
			var diff: Vector2i = (translatedG2-translatedG1).abs()
			distance += diff.x + diff.y
	return distance

func solve1(input: String) -> Variant:
	var rowArr: PackedStringArray = input.split("\n", false)
	var xMarks: Array[bool] = []
	var yMarks: Array[bool] = []
	xMarks.resize(rowArr[0].length())
	yMarks.resize(rowArr.size())
	
	var galaxyList: Array[Vector2i] = []
	mark_galaxies(rowArr, galaxyList, xMarks, yMarks)
	print_log(xMarks)
	
	var xTranslationDict: Dictionary[int, int] = {}
	var yTranslationDict: Dictionary[int, int] = {}
	var scale: int = 2
	build_translation_dicts(xMarks, yMarks, xTranslationDict, yTranslationDict, scale)
	
	return get_translated_distances(galaxyList, xTranslationDict, yTranslationDict)

func solve2(input: String) -> Variant:
	var rowArr: PackedStringArray = input.split("\n", false)
	var xMarks: Array[bool] = []
	var yMarks: Array[bool] = []
	xMarks.resize(rowArr[0].length())
	yMarks.resize(rowArr.size())
	
	var galaxyList: Array[Vector2i] = []
	mark_galaxies(rowArr, galaxyList, xMarks, yMarks)
	print_log(xMarks)
	
	var xTranslationDict: Dictionary[int, int] = {}
	var yTranslationDict: Dictionary[int, int] = {}
	var scale: int = 1_000_000
	build_translation_dicts(xMarks, yMarks, xTranslationDict, yTranslationDict, scale)
	
	return get_translated_distances(galaxyList, xTranslationDict, yTranslationDict)
