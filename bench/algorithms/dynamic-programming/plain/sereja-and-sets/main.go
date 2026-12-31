package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size, chosen := shared.ReadPair()
	powers := []int{1}

	for exponent := range size * size {
		powers = append(powers, powers[exponent]*2%modulo)
	}

	ways := make([]int, size+1)
	ways[0] = 1

	for range chosen {
		next := make([]int, size+1)

		for end := range next {
			for last, count := range ways[:end] {
				own := count * (powers[end-last] - 1) % modulo
				next[end] = (next[end] + own*powers[last*(end-last)]) % modulo
			}
		}

		ways = next
	}

	total := 0

	for last, count := range ways {
		total = (total + count*powers[last*(size-last)]) % modulo
	}

	fmt.Println(total)
}
