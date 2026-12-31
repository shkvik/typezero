package main

import (
	"algorithms/shared"
	"fmt"
)

func split(rest int) ([3]int, int) {
	var counts [3]int

	for index, factor := range []int{2, 3, 5} {
		for rest%factor == 0 {
			rest /= factor
			counts[index]++
		}
	}

	return counts, rest
}

func main() {
	first, second := shared.ReadPair()
	one, oneRest := split(first)
	other, otherRest := split(second)

	if oneRest != otherRest {
		fmt.Println(-1)

		return
	}

	fmt.Println(shared.Abs(one[0]-other[0]) + shared.Abs(one[1]-other[1]) + shared.Abs(one[2]-other[2]))
}
