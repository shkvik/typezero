package main

import (
	"algorithms/shared"
	"fmt"
)

// collect finds all the numbers up to the limit that are written with two digits.
func collect(lucky map[int]bool, limit, value int, digits [2]int) {
	if value > limit {
		return
	}
	if value != 0 {
		lucky[value] = true
	}

	for _, digit := range digits {
		if value != 0 || digit != 0 {
			collect(lucky, limit, value*10+digit, digits)
		}
	}
}

func main() {
	limit := shared.ReadInt()
	lucky := map[int]bool{}

	for first := range 10 {
		for second := first + 1; second < 10; second++ {
			collect(lucky, limit, 0, [2]int{first, second})
		}
	}

	fmt.Println(len(lucky))
}
