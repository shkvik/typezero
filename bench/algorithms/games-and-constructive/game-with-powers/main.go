package main

import (
	"algorithms/shared"
	"fmt"
)

// nimbers are the Grundy numbers for a line of so many powers of one base.
var nimbers = []int{0, 1, 2, 1, 4, 3, 2, 1, 5, 6, 2, 1, 8, 7, 5, 9, 8, 7, 3, 4, 7, 4, 2, 1, 10, 9, 3, 6, 11, 12}

func main() {
	size := shared.ReadInt()
	powers := map[int]bool{}
	single, nimber := size, 0

	for base := 2; base*base <= size; base++ {
		if powers[base] {
			continue
		}

		count := 0

		for value := base; value <= size; value *= base {
			if value*value <= size {
				powers[value] = true
			}

			count++
		}

		single -= count
		nimber ^= nimbers[count]
	}
	if nimber != single%2 {
		fmt.Println("Vasya")
	} else {
		fmt.Println("Petya")
	}
}
