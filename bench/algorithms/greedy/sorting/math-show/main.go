package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	tasks, _, minutes := shared.ReadTriple()
	times := shared.ReadInts()
	slices.Sort(times)
	whole := shared.Sum(times)
	best := 0

	for done := 0; done <= tasks && done*whole <= minutes; done++ {
		left := minutes - done*whole
		points := done * (len(times) + 1)

		for _, time := range times {
			count := min(tasks-done, left/time)
			points += count
			left -= count * time
		}

		best = max(best, points)
	}

	fmt.Println(best)
}
