package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	height, seconds := shared.ReadPair()
	whole := 1 << height
	level := []int{seconds * whole}
	full := 0

	for range height {
		next := make([]int, len(level)+1)

		for index, amount := range level {
			if amount >= whole {
				rest := (amount - whole) / 2
				full++
				next[index] += rest
				next[index+1] += rest
			}
		}

		level = next
	}

	fmt.Println(full)
}
