package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	friends := shared.ReadInt()
	fingers := 0

	for _, count := range shared.ReadInts() {
		fingers += count
	}

	ways := 0

	for own := 1; own <= 5; own++ {
		if (fingers+own)%(friends+1) != 1 {
			ways++
		}
	}

	fmt.Println(ways)
}
