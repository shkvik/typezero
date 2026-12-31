package main

import (
	"algorithms/shared"
	"fmt"
)

func together(last map[rune][]int, length, wanted int) []int {
	result := make([]int, length+1)

	for _, counts := range last {
		for size, count := range counts {
			result[size] = min(wanted, result[size]+count)
		}
	}

	return result
}

func main() {
	length, wanted := shared.ReadPair()
	last := map[rune][]int{}

	for _, letter := range shared.ReadText() {
		before := together(last, length, wanted)
		copy(before[1:], before)
		before[0], before[1] = 0, 1
		last[letter] = before
	}

	counts := together(last, length, wanted)
	counts[0] = 1
	left, price := wanted, 0

	for size := length; size >= 0; size-- {
		taken := min(left, counts[size])
		price += taken * (length - size)
		left -= taken
	}
	if left > 0 {
		price = -1
	}

	fmt.Println(price)
}
