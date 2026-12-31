package main

import (
	"algorithms/shared"
	"fmt"
)

func operations(start, goal int) int {
	seen := map[int]bool{start: true}
	level := []int{start}

	for steps := 0; len(level) > 0; steps++ {
		next := []int{}

		for _, number := range level {
			if number >= goal {
				return steps
			}

			mask := 0

			for rest := number; rest > 0; rest /= 10 {
				mask |= 1 << (rest % 10)
			}

			for digit := 2; digit <= 9; digit++ {
				if product := number * digit; mask>>digit&1 == 1 && !seen[product] {
					seen[product] = true
					next = append(next, product)
				}
			}
		}

		level = next
	}

	return -1
}

func main() {
	length, start := shared.ReadPair()
	goal := 1

	for range length - 1 {
		goal *= 10
	}

	fmt.Println(operations(start, goal))
}
