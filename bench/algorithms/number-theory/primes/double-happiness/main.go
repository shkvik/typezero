package main

import (
	"algorithms/shared"
	"fmt"
)

// The numbers of the form 4k + 1 are looked through; a place in a block is k.
const size = 1 << 18

func smallPrimes(limit int) []int {
	primes := []int{}

	for number := 3; number*number <= limit; number += 2 {
		isPrime := true

		for _, prime := range primes {
			if prime*prime > number {
				break
			}
			if number%prime == 0 {
				isPrime = false
				break
			}
		}
		if isPrime {
			primes = append(primes, number)
		}
	}

	return primes
}

func main() {
	low, high := shared.ReadPair()
	primes := smallPrimes(high)
	nexts := make([]int, len(primes))

	for index, prime := range primes {
		nexts[index] = (prime*prime - 1) / 4
	}

	from, to := max(1, (low+2)/4), (high-1)/4
	days := 0

	if low <= 2 && high >= 2 {
		days = 1
	}

	isComposite := make([]bool, size)

	for block := 0; block <= to; block += size {
		clear(isComposite)

		for index, prime := range primes {
			place := nexts[index] - block

			for ; place < size; place += prime {
				isComposite[place] = true
			}

			nexts[index] = place + block
		}

		for place := max(0, from-block); place <= min(size-1, to-block); place++ {
			if !isComposite[place] {
				days++
			}
		}
	}

	fmt.Println(days)
}
