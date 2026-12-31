package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func couples() [][]int {
	return slices.Collect(slices.Chunk(shared.ReadInts(), 2))
}

func seen(own []int, others [][]int) map[int]bool {
	found := map[int]bool{}

	for _, other := range others {
		hasFirst := slices.Contains(other, own[0])
		hasSecond := slices.Contains(other, own[1])

		if hasFirst && !hasSecond {
			found[own[0]] = true
		}
		if hasSecond && !hasFirst {
			found[own[1]] = true
		}
	}

	return found
}

func main() {
	shared.ReadPair()
	first, second := couples(), couples()
	known := map[int]bool{}
	isClear := true

	for _, own := range first {
		found := seen(own, second)
		isClear = isClear && len(found) <= 1

		for number := range found {
			known[number] = true
		}
	}

	for _, own := range second {
		isClear = isClear && len(seen(own, first)) <= 1
	}
	if len(known) == 1 {
		for number := range known {
			fmt.Println(number)
		}
	} else if isClear {
		fmt.Println(0)
	} else {
		fmt.Println(-1)
	}
}
