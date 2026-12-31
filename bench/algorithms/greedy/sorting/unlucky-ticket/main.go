package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	size := shared.ReadInt()
	digits := []byte(shared.ReadText())
	first, second := digits[:size], digits[size:]
	slices.Sort(first)
	slices.Sort(second)
	isLess, isMore := true, true

	for index := range first {
		isLess = isLess && first[index] < second[index]
		isMore = isMore && first[index] > second[index]
	}
	if isLess || isMore {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
