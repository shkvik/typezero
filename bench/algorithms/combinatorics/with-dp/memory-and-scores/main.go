package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	var first, second, most, turns int
	fmt.Scan(&first, &second, &most, &turns)
	width, size := 2*most+1, 4*most*turns+1
	ways := make([]int, size)
	ways[0] = 1

	for turn := 1; turn <= 2*turns; turn++ {
		next := make([]int, size)
		sum := 0

		for place := 0; place <= turn*2*most; place++ {
			sum += ways[place]

			if place >= width {
				sum += modulo - ways[place-width]
			}

			sum %= modulo
			next[place] = sum
		}

		ways = next
	}

	least := max(0, 2*most*turns+second-first+1)
	fmt.Println(shared.Sum(ways[min(least, size):]) % modulo)
}
