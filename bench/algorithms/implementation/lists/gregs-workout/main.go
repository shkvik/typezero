package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	totals := make([]int, 3)

	for index, times := range shared.ReadInts() {
		totals[index%3] += times
	}

	fmt.Println([]string{"chest", "biceps", "back"}[slices.Index(totals, slices.Max(totals))])
}
