package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	count := shared.ReadInt()
	grades := shared.ReadInts()
	slices.Sort(grades)
	sum, works := shared.Sum(grades), 0

	for 2*sum < 9*count {
		sum += 5 - grades[works]
		works++
	}

	fmt.Println(works)
}
