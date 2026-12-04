extends Solution

func solve1(input: String) -> Variant:
	var solution: int = 0
	
	var barcodes: PackedStringArray = input.split("\n", false)
	
	for barcode: String in barcodes:
		print_log(barcode)
		for repeatInterval: int in range(1, barcode.length()+1):
			var intervalValid: bool = true
			var checkList: Array = []
			checkList.resize(repeatInterval)
			checkList.fill("?")
			for focusInd: int in range(0, barcode.length()):
				var focusChar: String = barcode[focusInd]
				var checkInd: int = focusInd%repeatInterval
				#print_log(checkList)
				#print_log("find:" + str(focusInd) + " checkInd:" + str(checkInd))
				if focusChar == "?": continue
				if checkList[checkInd] not in ["?", focusChar]: 
					intervalValid = false
					break
				else:
					checkList[checkInd] = focusChar
			if intervalValid:
				solution += repeatInterval
				print_log(repeatInterval)
				break
	
	return solution

func solve2(input: String) -> Variant:
	var solution: int = 0
	
	var barcode: String = input.replace("\n", "")
	
	print_log(barcode)
	for repeatInterval: int in range(1, barcode.length()+1):
		var intervalValid: bool = true
		var checkList: Array = []
		checkList.resize(repeatInterval)
		checkList.fill("?")
		for focusInd: int in range(0, barcode.length()):
			var focusChar: String = barcode[focusInd]
			var checkInd: int = focusInd%repeatInterval
			#print_log(checkList)
			#print_log("find:" + str(focusInd) + " checkInd:" + str(checkInd))
			if focusChar == "?": continue
			if checkList[checkInd] not in ["?", focusChar]: 
				intervalValid = false
				break
			else:
				checkList[checkInd] = focusChar
		if intervalValid:
			solution += repeatInterval
			print_log(repeatInterval)
			break
	
	return solution
