package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func cheapest(digits string) []int {
	best := slices.Repeat([]int{3}, 28)

	for number := range 1000 {
		sum, changes := 0, 0

		for index, digit := range fmt.Sprintf("%03d", number) {
			sum += int(digit - '0')

			if byte(digit) != digits[index] {
				changes++
			}
		}

		best[sum] = min(best[sum], changes)
	}

	return best
}

func main() {
	digits := shared.ReadText()
	left, right := cheapest(digits[:3]), cheapest(digits[3:])
	best := 6

	for sum := range left {
		best = min(best, left[sum]+right[sum])
	}

	fmt.Println(best)
}
