package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const modulo = 1_000_000_007

func main() {
	most, length := shared.ReadPair()
	ways := slices.Repeat([]int{1}, most+1)

	for range length - 1 {
		next := make([]int, most+1)

		for number := 1; number <= most; number++ {
			for multiple := number; multiple <= most; multiple += number {
				next[multiple] = (next[multiple] + ways[number]) % modulo
			}
		}

		ways = next
	}

	fmt.Println(shared.Sum(ways[1:]) % modulo)
}
