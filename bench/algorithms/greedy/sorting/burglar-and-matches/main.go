package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type container struct{ boxes, matches int }

func main() {
	left, count := shared.ReadPair()
	containers := make([]container, count)

	for index := range containers {
		containers[index].boxes, containers[index].matches = shared.ReadPair()
	}

	slices.SortFunc(containers, func(a, b container) int { return b.matches - a.matches })
	sum := 0

	for _, own := range containers {
		taken := min(left, own.boxes)
		left -= taken
		sum += taken * own.matches
	}

	fmt.Println(sum)
}
