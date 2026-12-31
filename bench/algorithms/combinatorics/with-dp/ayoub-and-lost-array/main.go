package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size, low, high := shared.ReadTriple()
	var counts [3]int

	for rest := range counts {
		counts[rest] = (high+3-rest)/3 - (low+2-rest)/3
	}

	ways := [3]int{1, 0, 0}

	for range size {
		var next [3]int

		for sum := range next {
			for rest, count := range counts {
				next[sum] = (next[sum] + count*ways[(sum+3-rest)%3]) % modulo
			}
		}

		ways = next
	}

	fmt.Println(ways[0])
}
