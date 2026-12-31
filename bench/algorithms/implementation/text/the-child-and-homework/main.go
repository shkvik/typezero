package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	lengths := make([]int, 4)

	for index := range lengths {
		lengths[index] = len(shared.ReadText()) - 2
	}

	great := ""

	for index, length := range lengths {
		isShort, isLong := true, true

		for other := range lengths {
			if other != index {
				isShort = isShort && lengths[other] >= 2*length
				isLong = isLong && length >= 2*lengths[other]
			}
		}
		if isShort || isLong {
			great += "ABCD"[index : index+1]
		}
	}
	if len(great) == 1 {
		fmt.Println(great)
	} else {
		fmt.Println("C")
	}
}
