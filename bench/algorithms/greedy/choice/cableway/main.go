package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	last := 0

	for color, students := range shared.ReadInts() {
		if students > 0 {
			last = max(last, 3*((students-1)/2)+color)
		}
	}

	fmt.Println(last + 30)
}
