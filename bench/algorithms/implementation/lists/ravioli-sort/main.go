package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func isSorted(stacks []int) bool {
	for len(stacks) > 0 {
		for place := 1; place < len(stacks); place++ {
			if shared.Abs(stacks[place]-stacks[place-1]) >= 2 {
				return false
			}
		}

		highest := slices.Index(stacks, slices.Max(stacks))
		stacks = slices.Delete(stacks, highest, highest+1)
	}

	return true
}

func main() {
	shared.ReadInt()

	if isSorted(shared.ReadInts()) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
