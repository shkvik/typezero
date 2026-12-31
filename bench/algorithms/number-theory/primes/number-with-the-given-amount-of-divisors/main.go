package main

import (
	"algorithms/shared"
	"fmt"
)

const limit = 1_000_000_000_000_000_000

var primes = []int{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47}

func smallest(index, value, wanted, most int) int {
	if wanted == 1 {
		return value
	}
	if index == len(primes) {
		return limit
	}

	best := limit

	for count := 1; count <= most && value <= limit/primes[index]; count++ {
		value *= primes[index]

		if wanted%(count+1) == 0 {
			best = min(best, smallest(index+1, value, wanted/(count+1), count))
		}
	}

	return best
}

func main() {
	fmt.Println(smallest(0, 1, shared.ReadInt(), 60))
}
