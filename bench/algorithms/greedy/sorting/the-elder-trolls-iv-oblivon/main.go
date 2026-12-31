package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	numbers := shared.ReadInts()
	sides, strokes := numbers[:3], numbers[3]
	slices.Sort(sides)
	first := min(sides[0]-1, strokes/3)
	second := min(sides[1]-1, (strokes-first)/2)
	third := min(sides[2]-1, strokes-first-second)
	fmt.Println((first + 1) * (second + 1) * (third + 1))
}
