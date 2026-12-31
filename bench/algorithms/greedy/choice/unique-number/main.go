package main

import (
	"algorithms/shared"
	"fmt"
)

func smallestWith(left int) int {
	number, unit := 0, 1

	for digit := 9; digit > 0; digit-- {
		taken := min(digit, left)
		number += taken * unit
		left -= taken
		unit *= 10

		if left == 0 {
			return number
		}
	}

	return -1
}

func main() {
	for range shared.ReadInt() {
		fmt.Println(smallestWith(shared.ReadInt()))
	}
}
