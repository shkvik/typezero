package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func different(list []int) []int {
	sorted := slices.Clone(list)
	slices.Sort(sorted)

	return slices.Compact(sorted)
}

func main() {
	points := map[[2]int]bool{}
	xs, ys := []int{}, []int{}

	for range 8 {
		x, y := shared.ReadPair()
		points[[2]int{x, y}] = true
		xs, ys = append(xs, x), append(ys, y)
	}

	rows, columns := different(xs), different(ys)
	isGrid := len(points) == 8 && len(rows) == 3 && len(columns) == 3

	if isGrid && !points[[2]int{rows[1], columns[1]}] {
		fmt.Println("respectable")
	} else {
		fmt.Println("ugly")
	}
}
