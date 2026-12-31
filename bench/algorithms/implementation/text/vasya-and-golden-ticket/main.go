package main

import (
	"algorithms/shared"
	"fmt"
)

func isLucky(digits string, wanted int) bool {
	sum, parts := 0, 0

	for _, digit := range digits {
		sum += int(digit - '0')

		if sum == wanted {
			sum = 0
			parts++
		} else if sum > wanted {
			return false
		}
	}

	return sum == 0 && parts >= 2
}

func main() {
	shared.ReadInt()
	digits := shared.ReadText()
	isFound := false

	for wanted := 0; wanted <= 900; wanted++ {
		isFound = isFound || isLucky(digits, wanted)
	}
	if isFound {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
