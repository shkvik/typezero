package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	goal := shared.Abs(shared.ReadInt())
	place, jumps := 0, 0

	for place < goal || (place-goal)%2 != 0 {
		jumps++
		place += jumps
	}

	fmt.Println(jumps)
}
