package main

import (
	"algorithms/shared"
	"fmt"
)

func lit(walls [4]int, time int) int {
	count := 2*time*(time+1) + 1

	for index, gap := range walls {
		over := max(0, time-gap)
		corner := max(0, time-gap-walls[(index+1)%4]-1)
		count += corner*(corner+1)/2 - over*over
	}

	return count
}

func main() {
	numbers := shared.ReadInts()
	size, x, y, wanted := numbers[0], numbers[1], numbers[2], numbers[3]
	walls := [4]int{x - 1, size - y, size - x, y - 1}
	low, high := -1, 100_000

	for high-low > 1 {
		middle := (low + high) / 2

		if lit(walls, middle) >= wanted {
			high = middle
		} else {
			low = middle
		}
	}

	fmt.Println(high)
}
