package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	heights := shared.ReadInts()
	first, last := 0, 0

	for index, height := range heights {
		if height > heights[first] {
			first = index
		}
		if height <= heights[last] {
			last = index
		}
	}

	seconds := first + len(heights) - 1 - last

	if first > last {
		seconds--
	}

	fmt.Println(seconds)
}
