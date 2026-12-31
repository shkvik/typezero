package main

import (
	"algorithms/shared"
	"fmt"
)

func maskOf(value int) int {
	mask, unit := 0, 1

	for rest := value; rest > 0; rest /= 10 {
		if rest%10 == 4 || rest%10 == 7 {
			mask += rest % 10 * unit
			unit *= 10
		}
	}

	return mask
}

func main() {
	start, mask := shared.ReadPair()
	number := start + 1

	for maskOf(number) != mask {
		number++
	}

	fmt.Println(number)
}
