package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	trips := 0

	for floor, count := range shared.ReadInts() {
		trips += count * floor
	}

	fmt.Println(4 * trips)
}
