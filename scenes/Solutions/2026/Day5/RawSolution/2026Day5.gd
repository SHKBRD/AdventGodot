extends Solution

func button_number(prevVal: int, num: int) -> int:
	if prevVal==0: return num
	return (prevVal*10) + num

func button_multiply(prevVal: int, num: int) -> int:
	return prevVal * num

func button_divide(prevVal: int, num: int) -> int:
	return prevVal / num

func button_replace(prevVal: int, num1: int, num2: int) -> int:
	var strNum: String = str(prevVal)
	var assembleString: String = ""
	for ind: int in strNum.length():
		if strNum[ind] == str(num1):
			assembleString += str(num2)
		else:
			assembleString += strNum[ind]
	return assembleString.to_int()

func button_octal(prevVal: int) -> int:
	return String.num_int64(prevVal, 8).to_int()

func button_backspace(prevVal: int) -> int:
	return prevVal/10

func test_buttons_levels_deep(possibleTimesDict: Dictionary[int, int], possibleButtons: Array[Callable], startingValue: int, levelsToGo: int) -> void:
	if (possibleTimesDict.has(startingValue) and possibleTimesDict[startingValue] > levelsToGo) or levelsToGo==0: return
	for button: Callable in possibleButtons:
		var outcome: int = button.call(startingValue)
		test_buttons_levels_deep(possibleTimesDict, possibleButtons, outcome, levelsToGo-1)
		possibleTimesDict[outcome] = levelsToGo
		

func solve1(input: String) -> Variant:
	var solution: int = 0
	
	input = input.substr(0, input.length()-1)
	var buttons: PackedStringArray = input.split(" ", false)
	
	var functionButtons: Array[Callable] = []
	for button: String in buttons:
		if button.contains("*"): 
			var endInd: int = button.find("]")
			functionButtons.append(button_multiply.bind(button.substr(2, endInd-2).to_int()))
		elif button.contains("/"):
			var endInd: int = button.find("]")
			functionButtons.append(button_divide.bind(button.substr(2, endInd-2).to_int()))
		elif button.contains("->"):
			var buttonSplit: PackedStringArray = button.split("->")
			var num1: int = buttonSplit[0].substr(1, buttonSplit[0].length()-1).to_int()
			var num2: int = buttonSplit[1].substr(0, buttonSplit[1].length()-1).to_int()
			functionButtons.append(button_replace.bind(num1, num2))
		elif button.contains("oct"):
			functionButtons.append(button_octal)
		elif button.contains("bksp"):
			functionButtons.append(button_backspace)
		else:
			var bindNumber: int = button.substr(1, button.length()-2).to_int()
			print("BoundNumber: " + str(bindNumber))
			functionButtons.append(button_number.bind(bindNumber))
	
	var possibleVals: Dictionary[int, int] = {}
	test_buttons_levels_deep(possibleVals, functionButtons, 0, 3)
	var resultingKeys: Array = possibleVals.keys()
	resultingKeys.sort()
	print(resultingKeys)
	
	for num: int in resultingKeys:
		solution += num
	
	var num: int = 101
	num = functionButtons[3].call(num)
	print(functionButtons[0].get_bound_arguments())
	print(num)
	print(functionButtons.map(func(c:Callable): return c.get_bound_arguments()))
	print(buttons)
	print(button_octal(123))
	
	return solution

func solve2(input: String) -> Variant:
	var solution: int = 0
	
	return solution
