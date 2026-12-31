package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	sections, left, spare, room := numbers[0], numbers[1], numbers[2], numbers[3]
	boxes := 0

	for left > 0 {
		used := min(sections-1, spare)
		spare -= used
		left -= (used + 1) * room
		boxes++
	}

	fmt.Println(boxes)
}
