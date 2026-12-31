package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func value(people, step int) int {
	touched := people / step

	return touched * (2 + (touched-1)*step) / 2
}

func main() {
	people := shared.ReadInt()
	values := []int{}

	for step := 1; step*step <= people; step++ {
		if people%step == 0 {
			values = append(values, value(people, step), value(people, people/step))
		}
	}

	slices.Sort(values)

	for _, own := range slices.Compact(values) {
		fmt.Print(own, " ")
	}
}
